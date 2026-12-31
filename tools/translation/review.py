"""Сверка листа «Ревью» с glossary.csv для ПР #15136. Выводит JSON, не изменяет таблицу."""
import argparse
from collections import defaultdict
import csv
from functools import lru_cache
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys
from urllib.parse import quote
from urllib.request import urlopen

import ru

# Идентификаторы открытой таблицы. Права на запись проверяет Google.
DOCUMENT = '15Ed9bLU-AeYFkBU5vYn2e36W8sPdTXExbBf-vhcNLcA'
SHEET = 2093558202
TABLE = '85749964'
PROTECTION = 1518602810
BASE = '90c8ac555e311e1428cfe6284c6a62b5166d02cf'
HEADERS = (
    'Оригинал', 'Перевод', 'Контекст', 'Предложение', 'Гусев', 'Аззи',
    'Источник', 'Статус', 'Происхождение', 'Другой вариант', 'Расхождения',
    'Последняя партия', 'Ветка ПР', 'ID', 'Версия', 'Родительный', 'Дательный',
    'Винительный', 'Творительный', 'Предложный', 'Примечание', 'Файл', 'Ключ',
)
# Столбцы листа в порядке полей ru.COLUMNS. Нумерация Sheets API начинается с нуля.
CSV_COLUMNS = (0, 1, 2, 22, 21, 15, 16, 17, 18, 19, 9, 20)
PROPOSAL, GUSEV, AZZI, LINK, STATUS, ORIGIN, CONFLICT, RECENT, ID, VERSION = 3, 4, 5, 6, 7, 8, 10, 11, 13, 14


def digest(term, fields):
    data = json.dumps([term[k] for k in fields], ensure_ascii=False, separators=(',', ':'))
    return hashlib.sha256(data.encode()).hexdigest()[:20]


def identity(term):
    return 'TC-' + digest(term, ru.TERM_KEY)


def version(term):
    return digest(term, ru.COLUMNS)


def read_sheet(path=None):
    """Полный CSV листа либо values из Sheets API без сортировки и фильтрации."""
    if path:
        src = path.open(encoding='utf-8-sig', newline='')
    else:
        url = f'https://docs.google.com/spreadsheets/d/{DOCUMENT}/export?format=csv&gid={SHEET}'
        with urlopen(url, timeout=30) as response:
            ru.require(response.headers.get_content_type() == 'text/csv', 'Проверьте доступ или укажите снимок')
            src = io.StringIO(response.read().decode('utf-8-sig'), newline='')
    with src:
        if path and path.suffix.lower() == '.json':
            data = json.load(src)
            rows = data.get('values', []) if isinstance(data, dict) else data
        else:
            rows = list(csv.reader(src))
    ru.require(len(rows) > 1 and tuple(rows[0]) == HEADERS, 'Нужен лист «Ревью» целиком, A:W')
    result = {}
    for i, raw in enumerate(rows[1:], 2):
        ru.require(len(raw) <= len(HEADERS), f'Строка {i}: лишние столбцы')
        row = ['' if v is None else v for v in raw] + [''] * (len(HEADERS) - len(raw))
        term = dict(zip(ru.COLUMNS, (row[j] for j in CSV_COLUMNS)))
        key = identity(term)
        ru.require(key == row[ID] and version(term) == row[VERSION].partition(':')[0],
                   f'Строка {i}: изменены защищённые поля или нарушен порядок столбцов')
        ru.require(key not in result, f'Строка {i}: повтор {key}')
        if not isinstance(row[PROPOSAL], str):
            row[PROPOSAL] = str(row[PROPOSAL])
        for j in (GUSEV, AZZI):
            # CSV содержит TRUE/FALSE, JSON из Sheets API — логические значения.
            row[j] = row[j] is True or row[j] == 'TRUE'
        result[key] = row
    return result


def vote_version(row):
    """Запоминаем, за что голосовали, без копии предложения в отдельном столбце."""
    candidate = row[PROPOSAL] or row[1]
    return hashlib.sha256(candidate.encode()).hexdigest()[:20]


def stale(row):
    saved = row[VERSION].partition(':')[2]
    return bool(saved and saved != vote_version(row))


def accepted(row):
    text = row[PROPOSAL].strip()
    return (row[GUSEV] and row[AZZI] and not stale(row) and row[STATUS] != 'Снято'
            and bool(text) and not text.startswith('=') and text != row[1])


def approved(sheet, terms):
    """Подборка на ручную проверку. Статус сам по себе согласия не даёт."""
    return [dict(id=k, **terms[k], approved=r[PROPOSAL].strip()) for k, r in sheet.items()
            if k in terms and version(terms[k]) == r[VERSION].partition(':')[0] and accepted(r)]


@lru_cache(maxsize=32)
def source_lines(path):
    lines = (ru.ROOT / path).read_text(encoding='utf-8-sig').splitlines()
    old = subprocess.run(['git', 'show', f'{BASE}:{path}'], cwd=ru.ROOT,
                         stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    return lines, old.stdout.decode('utf-8-sig').splitlines() if not old.returncode else None


def locate(term, commit):
    """Не угадывать номер строки, если текст встречается в нескольких местах."""
    path, text = term['source'], term['ru']
    url = f'https://github.com/KIBORG04/TauBORG/blob/{commit}/{quote(path)}'
    lines, old = source_lines(path)
    hits = [i for i, line in enumerate(lines, 1) if text in line and not line.lstrip().startswith('//')]
    origin = 'Сверить источник'
    if len(hits) != 1:
        return 'Файл ↗', url, origin
    n = hits[0]
    if old is not None:
        if not any(text in line for line in old):
            origin = 'В изменениях'
        elif 'cases' in lines[n - 1] and lines[n - 1] in old:
            origin = 'Было в билде'
    return 'Код ↗', f'{url}#L{n}', origin


def grid(start, end, left=0, right=len(HEADERS)):
    return dict(sheetId=SHEET, startRowIndex=start, endRowIndex=end,
                startColumnIndex=left, endColumnIndex=right)


def extend(start, count):
    """Расширить таблицу вместе с фильтрами и единственным исключением из защиты."""
    end = start + count
    return [
        {'appendDimension': dict(sheetId=SHEET, dimension='ROWS', length=count)},
        {'updateTable': {'table': dict(tableId=TABLE, range=grid(0, end)), 'fields': 'range'}},
        {'copyPaste': {'source': grid(start - 1, start), 'destination': grid(start, end),
                       'pasteType': 'PASTE_FORMAT'}},
        {'updateDimensionProperties': {
            'range': dict(sheetId=SHEET, dimension='ROWS', startIndex=start, endIndex=end),
            'properties': {'pixelSize': 54}, 'fields': 'pixelSize'}},
        {'updateProtectedRange': {
            'protectedRange': dict(protectedRangeId=PROTECTION, unprotectedRanges=[grid(1, end, PROPOSAL, AZZI + 1)]),
            'fields': 'unprotectedRanges'}},
    ]


def write_cells(i, j, values, url=None):
    cells = []
    for value in values:
        kind = 'boolValue' if isinstance(value, bool) else 'stringValue'
        cells.append({'userEnteredValue': {kind: value}} if value != '' else {})
    fields = 'userEnteredValue'
    if url:
        cells[0]['userEnteredFormat'] = {'textFormat': {'link': {'uri': url}}}
        fields += ',userEnteredFormat.textFormat.link'
    return {'updateCells': {'range': grid(i, i + 1, j, j + len(values)),
                            'rows': [{'values': cells}], 'fields': fields}}


def status_cell(i, state=None):
    """Формула H использует русскую локаль таблицы. Пользовательский текст в неё не подставляем."""
    n = i + 1
    fallback = (f'IF(OR(J{n}<>"";M{n}<>"");"Обсудить";'
                f'IF(I{n}="Было в билде";"Справочно";"На проверке"))')
    if state == 'Внесено':
        fallback = '"Внесено"'
    waiting = f'IF(AND(D{n}<>"";D{n}<>B{n});"Предложено";{fallback})'
    if state == 'Проверить снова':
        waiting = '"Проверить снова"'
    formula = (f'=IF(AND(E{n}=TRUE;F{n}=TRUE);IF(D{n}="";"Оставить";"Одобрено");'
               f'IF(OR(E{n}:F{n});"1 из 2";{waiting}))')
    return {'updateCells': {'range': grid(i, i + 1, STATUS, STATUS + 1),
                            'rows': [{'values': [{'userEnteredValue': {'formulaValue': formula}}]}],
                            'fields': 'userEnteredValue'}}


def sync(sheet, terms, commit):
    variants = defaultdict(set)
    for term in terms.values():
        variants[term['en'].strip().casefold()].add(term['ru'].strip().casefold())

    added = [k for k in terms if k not in sheet]
    changed = {k for k, t in terms.items() if k not in sheet
               or sheet[k][VERSION].partition(':')[0] != version(t) or sheet[k][STATUS] == 'Снято'}
    requests = extend(len(sheet) + 1, len(added)) if added else []
    # Существующие строки всегда остаются на месте. D и ссылки на обсуждения не трогаем.
    for i, key in enumerate([*sheet, *added], 1):
        old = sheet.get(key, [''] * len(HEADERS))
        term = terms.get(key)
        if not term:
            if old[STATUS] != 'Снято':
                requests.append(write_cells(i, STATUS, ['Снято']))
            continue
        conflict = 'Да' if len(variants[term['en'].strip().casefold()]) > 1 else ''
        recent = ('Да' if key in changed else '') if changed else old[RECENT]
        if key not in changed:
            # После изменения уже замеченного при синхронизации варианта голосуют заново.
            stamp = version(term)
            if stale(old):
                requests.append(write_cells(i, GUSEV, [False, False]))
                requests.append(status_cell(i, 'Проверить снова'))
            elif old[GUSEV] or old[AZZI]:
                stamp += ':' + vote_version(old)
            if stamp != old[VERSION]:
                requests.append(write_cells(i, VERSION, [stamp]))
            if [conflict, recent] != old[CONFLICT:RECENT + 1]:
                requests.append(write_cells(i, CONFLICT, [conflict, recent]))
            continue

        label, url, origin = locate(term, commit)
        status = None
        if key in sheet:
            applied = accepted(old) and old[PROPOSAL].strip() == term['ru']
            status = 'Внесено' if applied else 'Проверить снова'

        requests.extend([
            write_cells(i, 0, [term['en'], term['ru'], term['context']]),
            write_cells(i, GUSEV, [False, False]),
            status_cell(i, status),
            write_cells(i, LINK, [label], url),
            write_cells(i, ORIGIN, [origin, term['alternative'], conflict, recent]),
            write_cells(i, ID, [key, version(term), *(term[f] for f in ru.COLUMNS[5:10]),
                                term['note'], term['source'], term['key']]),
        ])
    return requests


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=('approved', 'sync'))
    parser.add_argument('snapshot', type=Path, nargs='?', help='Локальный снимок Ревью!A:W в JSON или CSV')
    parser.add_argument('-o', '--output', type=Path, help='Записать JSON в новый файл')
    args = parser.parse_args()
    sheet = read_sheet(args.snapshot)
    count = ru.validate_terms(set(ru.inventory()))
    terms = {identity(t): t for t in ru.read(ru.TERMS, ru.COLUMNS)}
    ru.require(count == len(terms), 'Повтор идентификатора в CSV')
    if args.action == 'approved':
        result = approved(sheet, terms)
    else:
        # Ссылка должна открывать именно ту ревизию, по которой найден номер строки.
        subprocess.run(['git', 'diff', '--quiet', 'HEAD', '--', 'tools/translation/glossary.csv',
                        'code', 'maps', 'html', 'interface', 'nano', 'static', 'tgui', 'config'],
                       cwd=ru.ROOT, check=True)
        commit = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ru.ROOT).decode().strip()
        result = dict(spreadsheet_id=DOCUMENT, requests=sync(sheet, terms, commit))
    data = json.dumps(result, ensure_ascii=False, indent=2)
    if args.output:
        with args.output.open('x', encoding='utf-8') as out:
            out.write(data + '\n')
    else:
        print(data)


if __name__ == '__main__':
    try:
        main()
    except subprocess.CalledProcessError:
        sys.exit('Проверьте состояние Git. Для sync сначала закоммитьте словарь и исходники.')
    except (OSError, ValueError, csv.Error) as exc:
        sys.exit(str(exc))
