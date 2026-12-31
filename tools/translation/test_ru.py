"""Проверки очереди перевода на маленьком временном проекте."""
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import ru


class QueueTest(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        root = Path(tmp.name)
        self.files = {'code/a.dm', 'code/b.dm'}
        (root / 'code').mkdir()
        self.source = root / 'code/a.dm'
        self.source.write_bytes(b'/obj/test\n')
        (root / 'code/b.dm').touch()
        settings = patch.multiple(ru, ROOT=root, QUEUE=root / 'queue.csv',
                                  TERMS=root / 'glossary.csv', inventory=lambda: self.files)
        settings.start()
        self.addCleanup(settings.stop)
        tasks = []
        for n, name in enumerate(sorted(self.files), 1):
            task = dict.fromkeys(ru.FIELDS, '')
            task.update(id=f'RU-{n:04}', area='core', files=name, state='todo')
            tasks.append(task)
        ru.write(ru.QUEUE, ru.FIELDS, tasks)
        self.term = dict.fromkeys(ru.COLUMNS, '')
        self.term.update(en='test', ru='пример', context='Объект', source='code/a.dm',
                         key='/obj/test', alternative='образец', note='Обсудить')
        ru.write(ru.TERMS, ru.COLUMNS, [self.term])

    def cli(self, *args):
        output = StringIO()
        with patch.object(sys, 'argv', ['ru.py', *args]), redirect_stdout(output):
            ru.main()
        return output.getvalue()

    def record(self, state):
        self.cli('record', 'RU-0001', state, '--checks', 'DM', '--note', 'Перейти к окну')

    def test_resume(self):
        self.record('partial')
        self.assertIn('Перейти к окну', self.cli('next'))
        self.record('blocked')
        self.assertIn('RU-0002', self.cli('next'))
        self.assertIn('RU-0001 blocked', self.cli('status'))
        self.record('done')
        self.assertIn('RU-0002', self.cli('next'))

    def test_changed_file(self):
        self.record('done')
        self.source.write_bytes(b'/obj/test\r\n')
        self.cli('check')
        self.source.write_bytes(b'/obj/modified\n')
        self.assertIn('RU-0001 core changed', self.cli('next'))
        with self.assertRaises(ValueError):
            self.cli('check')
        self.record('done')
        self.cli('check')

    def test_sync(self):
        self.files.add('code/0.dm')
        (ru.ROOT / 'code/0.dm').touch()
        with self.assertRaisesRegex(ValueError, 'sync'):
            self.cli('check')
        self.cli('sync')
        self.cli('sync')
        self.assertIn('code/a.dm', self.cli('show', 'RU-0001'))
        self.assertIn('code/0.dm', self.cli('show', 'RU-0003'))
        self.files.remove('code/b.dm')
        with self.assertRaisesRegex(ValueError, 'RU-0002'):
            self.cli('sync')

    def test_collect_preserves_notes(self):
        self.source.write_text('/obj/test\n\tname = "test"\n'
                               '\tcases = list("тест", "теста", "тесту", "тест", "тестом", "тесте")\n',
                               encoding='utf-8')
        self.cli('collect', 'RU-0001')
        self.cli('collect', 'RU-0001')
        term, = ru.read(ru.TERMS, ru.COLUMNS)
        self.assertEqual((term['ru'], term['gen'], term['note']), ('тест', 'теста', 'Обсудить'))

    def test_disputed(self):
        ru.write(ru.TERMS, ru.COLUMNS, [self.term, dict(self.term, source='code/b.dm')])
        result = self.cli('disputed')
        self.assertEqual(result.count('«пример»'), 1)
        for path in self.files:
            self.assertIn(path, result)

    def test_invalid_glossary(self):
        for rows in ([self.term, self.term], [dict(self.term, gen='примера')],
                     [dict(self.term, note='')], [dict(self.term, source='missing.dm')]):
            ru.write(ru.TERMS, ru.COLUMNS, rows)
            with self.assertRaises(ValueError):
                self.cli('check')


if __name__ == '__main__':
    unittest.main()
