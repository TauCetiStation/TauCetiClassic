"""Синхронизация глоссария без доступа к Google или рабочему CSV."""
import csv
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import review as rev
import ru


def term(**values):
    t = dict.fromkeys(ru.COLUMNS, '')
    t.update(en='Station', ru='Станция', context='Объект', source='code/test.dm', key='/test')
    t.update(values)
    return t


def record(t, suggestion='', gusev=False, azzi=False):
    row = [''] * len(rev.HEADERS)
    for field, column in zip(ru.COLUMNS, rev.CSV_COLUMNS):
        row[column] = t[field]
    row[rev.ID], row[rev.VERSION] = rev.identity(t), rev.version(t)
    row[rev.PROPOSAL:rev.AZZI + 1] = [suggestion, gusev, azzi]
    return row


def index(*terms):
    return {rev.identity(t): t for t in terms}


def apply(sheet, requests):
    """Воспроизвести отправленные значения в физическом порядке строк Sheets."""
    rows = [[]] + [r.copy() for r in sheet.values()]
    for request in requests:
        if 'appendDimension' in request:
            rows.extend([''] * len(rev.HEADERS) for _ in range(request['appendDimension']['length']))
        if 'updateCells' not in request:
            continue
        data = request['updateCells']
        target = data['range']
        first, stop = target['startColumnIndex'], target['endColumnIndex']
        assert rev.PROPOSAL not in range(first, stop)
        assert len(data['rows']) == target['endRowIndex'] - target['startRowIndex']
        for i, line in enumerate(data['rows'], target['startRowIndex']):
            assert len(line['values']) == stop - first
            for j, cell in enumerate(line['values'], first):
                rows[i][j] = next(iter(cell.get('userEnteredValue', {}).values()), '')
    return {r[rev.ID]: r for r in rows[1:]}


class ReviewTest(unittest.TestCase):
    def setUp(self):
        self.a = term()
        self.b = term(key='/other', context='Камера')
        self.key = rev.identity(self.a)
        self.row = record(self.a, 'Станция «Тао»', True, True)
        self.sheet = {self.key: self.row}
        locate = patch.object(rev, 'locate', return_value=('Код ↗', 'https://example.org/', 'В изменениях'))
        locate.start()
        self.addCleanup(locate.stop)

    def test_both_votes_for_a_replacement(self):
        for a, b in [(True, False), (False, True), (False, False), (True, True)]:
            self.row[rev.GUSEV], self.row[rev.AZZI] = a, b
            self.row[rev.STATUS] = 'Одобрено'
            got = rev.approved(self.sheet, index(self.a))
            self.assertEqual(len(got), int(a and b))
        self.assertEqual(got[0]['approved'], 'Станция «Тао»')
        for proposal in ['', self.a['ru'], '=D3', '   ']:
            self.row[rev.PROPOSAL] = proposal
            self.assertFalse(rev.approved(self.sheet, index(self.a)))

    def test_sort_and_edit_proposal(self):
        terms = index(self.a, self.b)
        self.row[rev.RECENT] = 'Да'
        backwards = {rev.identity(self.b): record(self.b), **self.sheet}
        synced = apply(backwards, rev.sync(backwards, terms, 'abc'))
        self.assertEqual(list(synced), list(backwards))
        self.assertEqual(rev.sync(synced, terms, 'abc'), [])
        self.assertEqual(synced[self.key][rev.RECENT], 'Да')
        synced[self.key][rev.PROPOSAL] = 'Новый текст'
        self.assertEqual(rev.approved(synced, terms), [])
        reset = apply(synced, rev.sync(synced, terms, 'abc'))
        self.assertEqual(reset[self.key][3:6], ['Новый текст', False, False])

    def test_csv_changed_or_applied(self):
        for changed, state in [(term(note='Проверить форму'), 'Проверить снова'),
                               (term(ru=self.row[rev.PROPOSAL]), 'Внесено')]:
            terms = index(changed)
            self.assertFalse(rev.approved(self.sheet, terms))
            synced = apply(self.sheet, rev.sync(self.sheet, terms, 'abc'))
            self.assertEqual(synced[self.key][3:6], [self.row[3], False, False])
            self.assertIn(state, synced[self.key][rev.STATUS])
            self.assertEqual(rev.sync(synced, terms, 'abc'), [])

    def test_append_conflict_retire_and_restore(self):
        self.b['ru'] = 'Станция связи'
        terms = index(self.b, self.a)
        batch = rev.sync(self.sheet, terms, 'abc')
        protection = next(r['updateProtectedRange'] for r in batch if 'updateProtectedRange' in r)
        self.assertEqual(protection['protectedRange']['unprotectedRanges'], [rev.grid(1, 3, 3, 6)])
        merged = apply(self.sheet, batch)
        self.assertEqual(list(merged), [self.key, rev.identity(self.b)])
        self.assertEqual([r[rev.CONFLICT] for r in merged.values()], ['Да', 'Да'])
        self.assertEqual(merged[self.key][3:6], self.row[3:6])
        self.assertEqual(rev.sync(merged, terms, 'abc'), [])
        retired = apply(merged, rev.sync(merged, index(self.b), 'abc'))
        self.assertEqual(retired[self.key][rev.STATUS], 'Снято')
        self.assertFalse(retired[rev.identity(self.b)][rev.CONFLICT])
        self.assertFalse(rev.approved(retired, terms))
        restored = apply(retired, rev.sync(retired, terms, 'abc'))
        self.assertEqual(restored[self.key][3:6], [self.row[3], False, False])

    def test_snapshot_formats_and_bad_ids(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / 'sheet.json'
            path.write_text(json.dumps({'values': [rev.HEADERS, self.row]}), encoding='utf-8')
            self.assertEqual(rev.read_sheet(path), self.sheet)
            path = path.with_suffix('.csv')
            self.row[rev.GUSEV:rev.AZZI + 1] = ['FALSE', 'TRUE']
            with path.open('w', encoding='utf-8-sig', newline='') as out:
                csv.writer(out).writerows([rev.HEADERS, self.row])
            self.assertEqual(rev.read_sheet(path)[self.key][4:6], [False, True])
            for other in [self.row, [*self.row[:1], 'Подмена', *self.row[2:]]]:
                with path.open('w', encoding='utf-8', newline='') as out:
                    csv.writer(out).writerows([rev.HEADERS, self.row, other])
                with self.assertRaises(ValueError):
                    rev.read_sheet(path)


if __name__ == '__main__':
    unittest.main()
