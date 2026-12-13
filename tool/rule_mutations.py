"""R36: break each named rule once, run the whole test suite, record which
tests turn red, then restore the file. The working tree must be unchanged
at the end (checked with `git diff --quiet`).

Run: python -I tool/rule_mutations.py          (whole suite, writes docs/rule-tests.md)
     python -I tool/rule_mutations.py --exam   (exam suite, writes docs/rule-tests-exam.md)
"""
import datetime
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = 'lib/features/library/'
CAT = 'lib/features/catalogue/'

# (rule, file, correct code, broken code)
MUTATIONS = [
    ('Current page is at most the total pages', LIB + 'progress_rules.dart',
     "    if (total != null && current > total) return 'At most $total pages';\n", ''),
    ('Current page cannot be negative', LIB + 'progress_rules.dart',
     "    if (current < 0) return 'Cannot be negative';\n", ''),
    ('A finished book has all pages read (validation)', LIB + 'progress_rules.dart',
     "    if (status == ReadingStatus.finished && total != null && current < total) {\n"
     "      return 'A finished book has all $total pages read';\n    }\n", ''),
    ('Total pages from 1 to 20000', LIB + 'progress_rules.dart',
     'if (total < 1 || total > maxPages)', 'if (total < 0)'),
    ('Rating from 1 to 5 stars', LIB + 'progress_rules.dart',
     'if (rating < 1 || rating > 5)', 'if (rating < 0)'),
    ('A rating needs a started book', LIB + 'progress_rules.dart',
     "    if (status == ReadingStatus.want) return 'Rate a book after you start it';\n", ''),
    ('Notes at most 500 characters', LIB + 'progress_rules.dart',
     '.length > maxNotes ?', '.length > maxNotes * 2 ?'),
    ('Start date is kept once set', LIB + 'progress_rules.dart',
     'startedAt: started ? entry.startedAt ?? day : null,', 'startedAt: started ? day : null,'),
    ('Unknown status from the server falls back to Want', LIB + 'library_entry.dart',
     'orElse: () => ReadingStatus.want,', 'orElse: () => ReadingStatus.reading,'),
    ('One save at a time', LIB + 'library_model.dart',
     '    if (_saving) return busy;\n', ''),
    ('A failed delete keeps the entry', LIB + 'library_model.dart',
     '    await _repository.delete(id);\n    _entries = [\n      for (final e in _entries)\n        if (e.id != id) e,\n    ];\n',
     '    _entries = [\n      for (final e in _entries)\n        if (e.id != id) e,\n    ];\n    await _repository.delete(id);\n'),
    ('A stale search answer is dropped', CAT + 'search_model.dart',
     '      if (generation != _generation) return; // a newer query won (R12)\n', ''),
    ('An answer after dispose() is dropped', CAT + 'book_details_model.dart',
     'if (!_disposed) notifyListeners();', 'notifyListeners();'),
    ('Offline: saved catalogue page; other errors are not hidden', CAT + 'caching_book_repository.dart',
     '    } on NoConnectionException {\n      final cached = await _cache.read(key);',
     '    } on ApiException {\n      final cached = await _cache.read(key);'),
    ('A 401 sends the user to login', 'lib/core/api/api_client.dart',
     '      onUnauthorized?.call();\n', ''),
    ('Wrong JSON types become BadResponseException', 'lib/core/api/parse.dart',
     '  } on TypeError catch (error) {', '  } on UnsupportedError catch (error) {'),
    ('Release manifest declares INTERNET', 'android/app/src/main/AndroidManifest.xml',
     '    <uses-permission android:name="android.permission.INTERNET" />\n', ''),
]


EXAM = '--exam' in sys.argv
COMMAND = ('flutter test --no-pub --tags exam test/exam_suite.dart' if EXAM
           else 'flutter test --no-pub')


def run_tests():
    out = subprocess.run(COMMAND, shell=True, cwd=ROOT,
                         capture_output=True, text=True, encoding='utf-8',
                         errors='replace').stdout
    failed = sorted({m.group(1).strip() for m in
                     re.finditer(r'^\d\d:\d\d \+\d+(?: ~\d+)? -\d+: (?:.*?\.dart: )?(.*) \[E\]$', out, re.M)})
    summary = out.strip().splitlines()[-1] if out.strip() else ''
    return failed, summary


def main():
    if subprocess.run('git diff --quiet', shell=True, cwd=ROOT).returncode:
        sys.exit('working tree has changes; commit or stash first')
    _, base = run_tests()
    if 'All tests passed' not in base:
        sys.exit('baseline is not green: ' + base)
    rows = []
    for rule, rel, good, bad in MUTATIONS:
        path = ROOT / rel
        original = path.read_bytes()
        text = original.decode('utf-8')
        if '\r\n' in text:  # git may check files out with CRLF on Windows
            good, bad = good.replace('\n', '\r\n'), bad.replace('\n', '\r\n')
        if text.count(good) != 1:
            sys.exit(f'{rule}: code not found exactly once in {rel}')
        try:
            path.write_bytes(text.replace(good, bad).encode('utf-8'))
            failed, summary = run_tests()
        finally:
            path.write_bytes(original)
        rows.append((rule, rel, failed, summary))
        print(('RED  ' if failed else 'MISS ') + rule, failed, flush=True)
    clean = subprocess.run('git diff --quiet', shell=True, cwd=ROOT).returncode == 0
    _, after = run_tests()
    write_doc(rows, base, after, clean)
    print('restored:', clean, '| after:', after)


def write_doc(rows, base, after, clean):
    today = datetime.date.today().isoformat()
    caught = sum(1 for r in rows if r[2])
    lines = [
        '# Rule tests turn red when the rule is broken (R36'
        + (', exam suite only)' if EXAM else ')'), '',
        f'Run {today} with `python -I tool/rule_mutations.py{" --exam" if EXAM else ""}`: '
        'each rule below was broken '
        f'on its own in the working copy, `{COMMAND}` ran, the failing '
        'tests were recorded, and the file was restored byte for byte. Nothing broken was committed.', '',
        f'- Baseline before: `{base}`',
        f'- After restoring: `{after}`; working tree unchanged: **{"yes" if clean else "NO"}**',
        f'- Rules caught: **{caught} of {len(rows)}**', '',
        '| # | Rule | Broken in | Tests that turned red |', '|---|---|---|---|',
    ]
    for i, (rule, rel, failed, _) in enumerate(rows, 1):
        names = '<br>'.join(f'`{n}`' for n in failed) if failed else '**none — not caught**'
        lines.append(f'| {i} | {rule} | `{rel}` | {names} |')
    lines += ['', 'Not mutated here: rules enforced only by layout or platform behaviour '
              '(adaptive breakpoints, permission dialogs) and the layer rules, which '
              '`tool/check_layers.sh` checks.', '']
    out = 'docs/rule-tests-exam.md' if EXAM else 'docs/rule-tests.md'
    (ROOT / out).write_text('\n'.join(lines), encoding='utf-8', newline='\n')


if __name__ == '__main__':
    main()
