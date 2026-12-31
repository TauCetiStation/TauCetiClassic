"""Очередь перевода Tau Ceti Classic. Python 3.10+, только стандартная библиотека."""
import argparse
import csv
import hashlib
from pathlib import Path
import re
import subprocess
import sys
from collections import Counter, defaultdict

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
QUEUE = HERE / 'queue.csv'
TERMS = HERE / 'glossary.csv'
FIELDS = ('id', 'area', 'files', 'state', 'digest', 'checks', 'note')
COLUMNS = ('en', 'ru', 'context', 'key', 'source', 'gen', 'dat', 'acc', 'ins', 'prep',
           'alternative', 'note')
TERM_KEY = ('context', 'key', 'source', 'en')
STATES = ('todo', 'partial', 'blocked', 'done')
# Order of new work. Existing IDs never depend on the current sort order.
AREAS = {
    'ui': ('tgui/packages/tgui/interfaces/', 'nano/templates/', 'interface/', 'html/prefs/'),
    'player': ('code/modules/client/', 'code/game/jobs/', 'code/game/verbs/', 'code/_onclick/',
               'code/modules/keybindings/', 'code/datums/keybinding/', 'tgui/packages/tgui-panel/'),
    'consoles': ('code/game/machinery/computer/', 'code/modules/nano/', 'code/game/machinery/camera/'),
    'trade': ('code/modules/cargo/', 'code/modules/economy/', 'code/modules/paperwork/',
              'code/modules/mining/', 'code/modules/recycling/'),
    'station': ('code/game/area/', 'code/game/machinery/', 'code/modules/power/',
                'code/modules/atmospheric/', 'code/modules/bridge/', 'code/modules/shieldgen/'),
    'medicine': ('code/modules/surgery/', 'code/modules/reagents/', 'code/modules/virus2/',
                 'code/modules/genetics/', 'code/game/dna/'),
    'science': ('code/modules/research/', 'code/modules/telesci/', 'code/game/mecha/'),
    'objects': ('code/game/objects/', 'code/game/turfs/', 'code/modules/clothing/',
                'code/modules/projectiles/', 'code/modules/assembly/'),
    'life': ('code/modules/mob/', 'code/datums/emotes/', 'code/datums/mood_events/',
             'code/datums/quirks/', 'code/modules/skills/', 'code/modules/religion/'),
    'round': ('code/game/gamemodes/', 'code/modules/events/', 'code/modules/holiday',
              'code/datums/announcements/', 'code/datums/spells/'),
    'maps': ('maps/', 'code/modules/maps/', 'code/modules/locations/', 'static/'),
    'staff': ('code/modules/admin/', 'code/modules/mentor/', 'code/modules/buildmode/', 'html/admin/'),
    'core': ('',),
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def inventory():
    files = subprocess.check_output(['git', 'ls-files', '-z'], cwd=ROOT).decode().split('\0')
    for path in files:
        if path in ('tgui/public/tgui.html', 'config/example/motd.txt', 'config/example/announcer/ban.txt'):
            yield path
            continue
        if not path.startswith(('code/', 'html/', 'maps/', 'nano/', 'interface/', 'static/',
                                'tgui/packages/tgui/', 'tgui/packages/tgui-panel/', 'tgui/packages/common/')):
            continue
        if path.startswith(('nano/js/libraries/', 'html/font-awesome/', 'html/custom-fonts/')):
            continue
        if path.endswith(('.min.js', '.test.js', '.test.ts', '.spec.ts', '.d.ts', 'README.txt')):
            continue
        if path.endswith(('.dm', '.dmf', '.dmm', '.tmpl', '.html', '.js', '.ts', '.jsx', '.tsx',
                          '.scss', '.css')) or (path.startswith(('maps/', 'static/')) and
                                               path.endswith(('.json', '.txt'))):
            yield path


def read(path, fields):
    with path.open(encoding='utf-8-sig', newline='') as src:
        rows = csv.DictReader(src)
        require(rows.fieldnames == list(fields), f'{path.name}: неверный заголовок')
        for n, row in enumerate(rows, 2):
            require(None not in row and None not in row.values(), f'{path.name}:{n}: число полей')
            yield row


def write(path, fields, rows):
    temp = path.with_suffix('.csv.tmp')
    with temp.open('w', encoding='utf-8-sig', newline='') as out:
        writer = csv.DictWriter(out, fields, lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)
    temp.replace(path)


def paths(task):
    return task['files'].split('|')


def digest(task):
    h = hashlib.sha256()
    for path in paths(task):
        data = (ROOT / path).read_bytes().replace(b'\r\n', b'\n')
        h.update(path.encode() + b'\0' + hashlib.sha256(data).digest())
    return h.hexdigest()[:20]


def state(task):
    if task['state'] == 'done' and digest(task) != task['digest']:
        return 'changed'
    return task['state']


def append_tasks(tasks, missing):
    groups = defaultdict(list)
    for path in sorted(missing):
        area = next(area for area, prefixes in AREAS.items() if path.startswith(prefixes))
        groups[area, path.rpartition('/')[0]].append(path)
    number = max((int(t['id'][3:]) for t in tasks), default=0)
    for area in AREAS:
        for (group, _), files in groups.items():
            if group != area:
                continue
            size = count = 0
            for path in files:
                lines = (ROOT / path).read_bytes().count(b'\n') + 1
                if not count or count >= 6 or size + lines > 900:
                    number += 1
                    task = dict.fromkeys(FIELDS, '')
                    task.update(id=f'RU-{number:04d}', area=area, state='todo', files=path)
                    tasks.append(task)
                    size = count = 0
                else:
                    task['files'] += '|' + path
                size += lines
                count += 1


def validate(tasks, files, sync):
    ids, covered = set(), set()
    for task in tasks:
        key = task['id']
        require(re.fullmatch(r'RU-\d{4,}', key) and key not in ids, f'Неверный или повторный ID {key}')
        ids.add(key)
        require(task['area'] in AREAS and task['state'] in STATES, f'{key}: область или статус')
        if task['state'] != 'todo':
            require(task['note'].strip() and task['checks'].strip(), f'{key}: укажите результат и проверки')
        if task['state'] == 'done':
            require(re.fullmatch('[0-9a-f]{20}', task['digest']), f'{key}: нет подписи проверенных файлов')
        for path in paths(task):
            require(path in files, f'{key}: исключён или переименован {path}, сверьте очередь')
            require(path not in covered, f'{key}: повтор файла {path}')
            covered.add(path)
    missing = files - covered
    if missing and sync:
        append_tasks(tasks, missing)
    elif missing:
        raise ValueError(f'Вне очереди {len(missing)} файлов, запустите sync. Пример: {min(missing)}')


def validate_terms(files):
    seen = set()
    for n, row in enumerate(read(TERMS, COLUMNS), 2):
        where = f'glossary.csv:{n}'
        require(all(row[k].strip() for k in ('en', 'ru', 'context')), f'{where}: пустой термин')
        require(row['source'] in files, f'{where}: проверьте источник {row["source"]}')
        key = tuple(row[k] for k in TERM_KEY)
        require(key not in seen, f'{where}: повтор {key}')
        seen.add(key)
        forms = sum(bool(row[k].strip()) for k in COLUMNS[5:10])
        require(forms in (0, 5), f'{where}: неполное склонение')
        require(not row['alternative'] or row['note'].strip(), f'{where}: поясните альтернативу')
    require(seen, 'Глоссарий пуст')
    return len(seen)


def collect(task, files):
    """Import only simple, literal name/cases pairs. Keep manually edited notes."""
    rows = list(read(TERMS, COLUMNS))
    known = {(r['source'], r['key']): r for r in rows if r['context'] == 'Объект'}
    literal = r'"([^"\[\\\n]+)"'
    header = re.compile(r'^(/[\w/]+)[ \t]*(?://.*)?$', re.M)
    for path in paths(task):
        if not path.endswith('.dm'):
            continue
        text = (ROOT / path).read_text(encoding='utf-8-sig')
        blocks = re.split(r'^(?=/\w)', text, flags=re.M)
        for block in blocks:
            obj = header.match(block)
            name = re.search(r'^\tname\s*=\s*' + literal + r'[ \t]*(?://.*)?$', block, re.M)
            cases = re.search(r'^\tcases\s*=\s*list\((.*)\)[ \t]*(?://.*)?$', block, re.M)
            if not (obj and name and cases):
                continue
            forms = re.fullmatch(r'\s*' + r'\s*,\s*'.join([literal] * 6) + r'\s*', cases[1])
            if not forms:
                print('Проверьте вручную', path, obj[1])
                continue
            key = (path, obj[1])
            if key not in known:
                known[key] = dict.fromkeys(COLUMNS, '')
                rows.append(known[key])
            known[key].update(en=name[1], ru=forms[1], context='Объект', key=obj[1], source=path)
            known[key].update(zip(COLUMNS[5:10], forms.groups()[1:]))
    rows.sort(key=lambda r: (r['en'].casefold(), r['context'], r['key']))
    write(TERMS, COLUMNS, rows)
    print(validate_terms(files), 'терминов')


def show(task):
    print(task['id'], task['area'], state(task))
    for path in paths(task):
        print(' ', path)
    if task['note']:
        print(task['note'], task['checks'], sep='\n')


def disputed():
    """Show each pending translation once, retaining the context of every occurrence."""
    variants = defaultdict(list)
    for row in read(TERMS, COLUMNS):
        if row['alternative'].strip():
            key = row['en'], row['ru'], row['alternative']
            variants[key].append(row)
    print('Вариантов на согласование —', len(variants))
    for (en, ru, alt), rows in variants.items():
        print(f'{en} — «{ru}» или «{alt}»')
        for row in rows:
            print(f'  {row["context"]} ({row["source"]}) — {row["note"]}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='action', required=True)
    for action in ('check', 'next', 'status', 'sync', 'disputed'):
        sub.add_parser(action)
    sub.add_parser('show').add_argument('id')
    sub.add_parser('collect').add_argument('id')
    record = sub.add_parser('record')
    record.add_argument('id')
    record.add_argument('state', choices=STATES[1:])
    record.add_argument('--checks', required=True)
    record.add_argument('--note', required=True)
    args = parser.parse_args()
    tasks = list(read(QUEUE, FIELDS))
    files = set(inventory())
    validate(tasks, files, args.action == 'sync')
    terms = validate_terms(files)
    if args.action == 'disputed':
        disputed()
        return
    if args.action in ('show', 'record', 'collect'):
        task = next((t for t in tasks if t['id'] == args.id), None)
        require(task, f'Нет задачи {args.id}')
        if args.action == 'collect':
            collect(task, files)
            return
        if args.action == 'record':
            task.update(state=args.state, digest=digest(task) if args.state == 'done' else '',
                        checks=args.checks.strip(), note=args.note.strip())
            validate(tasks, files, False)
            write(QUEUE, FIELDS, tasks)
        show(task)
        return
    if args.action == 'sync':
        write(QUEUE, FIELDS, tasks)
    states = {t['id']: state(t) for t in tasks}
    if args.action == 'next':
        for t in tasks:
            if states[t['id']] not in ('done', 'blocked'):
                show(t)
                return
        print('Нет открытых задач. Проверьте blocked и пройдите итоговые сценарии.')
        return
    print(f'{len(files)} файлов, {terms} терминов, {len(tasks)} задач', dict(Counter(states.values())))
    if args.action == 'status':
        for area in AREAS:
            print(area, dict(Counter(states[t['id']] for t in tasks if t['area'] == area)))
    for key, value in states.items():
        if value in ('changed', 'blocked', 'partial'):
            print(key, value)
    if args.action == 'check':
        require('changed' not in states.values(), 'Изменились ранее проверенные файлы. Проверьте их повторно.')


if __name__ == '__main__':
    try:
        main()
    except (OSError, ValueError, csv.Error) as exc:
        sys.exit(str(exc))
