#!/usr/bin/env python3
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location('chk', Path(__file__).with_name('check-cited-runs.py'))
chk = importlib.util.module_from_spec(spec)
spec.loader.exec_module(chk)

# the forms used in the corpus
assert chk.cited_ids('(run 34573236729, BC 27.0)') == ['34573236729']
assert chk.cited_ids('corpus CI run 39418527129): each') == ['39418527129']
assert chk.cited_ids('see https://github.com/o/r/actions/runs/39418527129') == ['39418527129']
assert chk.cited_ids('runs 39418527121 and 39418527122') == ['39418527121', '39418527122']
assert chk.cited_ids('codeunit 1234567890123 no word') == []
assert chk.cited_ids('the run in https://github.com/o/r/issues/5#issuecomment-8050777093') == []  # a comment id
assert chk.cited_ids('run 12345') == []

DIFF = '''diff --git a/tests/a.al b/tests/a.al
--- a/tests/a.al
+++ b/tests/a.al
@@ -3,0 +4,2 @@
+// run 11111111111
+// plain
@@ -9 +11 @@
+// run 22222222222
diff --git a/.github/scripts/x.py b/.github/scripts/x.py
--- a/.github/scripts/x.py
+++ b/.github/scripts/x.py
@@ -1 +1 @@
+run 33333333333
diff --git a/gone.al b/gone.al
--- a/gone.al
+++ /dev/null
@@ -1 +0,0 @@
-run 44444444444
'''
assert chk.added_lines(DIFF) == [('tests/a.al', 4, '// run 11111111111'), ('tests/a.al', 5, '// plain'), ('tests/a.al', 11, '// run 22222222222')]

RUNS = {
    '1': {'status': 'completed', 'conclusion': 'success', 'head_sha': 'headsha000'},
    '2': {'status': 'completed', 'conclusion': 'cancelled', 'head_sha': 'headsha000'},
    '3': {'status': 'in_progress', 'conclusion': None, 'head_sha': 'headsha000'},
    '4': {'status': 'completed', 'conclusion': 'success', 'head_sha': 'mastersha0'},
    '5': {'status': 'completed', 'conclusion': 'success', 'head_sha': 'earlysha00'},
}


def run(cites, green='9', changed=()):
    return chk.problems(cites, RUNS.get, lambda s: s in ('headsha000', 'earlysha00'),
                        lambda sha, f: f not in changed, lambda: green)


assert run([('f.al', 1, '1'), (None, 0, '1')]) == []
m = run([('f.al', 7, '2')])
assert len(m) == 1 and m[0].startswith('f.al:7: run 2 is completed/cancelled') and 'Cite run 9' in m[0], m
assert 'in_progress/no conclusion' in run([('f.al', 1, '3')])[0]
assert 'not a commit of this pull request' in run([('f.al', 1, '4')])[0]
assert 'does not exist' in run([(None, 0, '8')])[0] and run([(None, 0, '8')])[0].startswith('PR body:')
# earlier commit: fine while the citing file is unchanged since, not after
assert run([('f.al', 1, '5')]) == []
assert 'code of f.al changed since' in run([('f.al', 1, '5')], changed=('f.al',))[0]
assert 'No green run of the PR head yet' in run([('f.al', 1, '2')], green=None)[0]

# what counts as a code change (issue 2305): comments and whitespace do not, anything else does
BASE = "codeunit 50000 X\n{\n    procedure P()\n    var s: Text;\n    begin\n        s := 'a // b';\n        Message('%1', s);\n    end;\n}\n"


def same(new, old=BASE):
    return chk.code_of(old) == chk.code_of(new)


assert same(BASE)
assert same(BASE.replace('    begin\n', '    begin\n        // CI run 11111111111\n'))  # a line comment added
assert same(BASE.replace('    begin\n', '    begin // run 11111111111\n'))  # a trailing comment added
assert same(BASE.replace('    begin\n', '    /* run 11111111111\n       over two lines */\n    begin\n'))  # a block comment added
assert same(BASE.replace('    begin\n', '    begin\n\n\n'))  # blank lines
assert same(BASE.replace('    ', '\t'))  # indentation
assert same('// header\n' + BASE)
assert not same(BASE.replace("'a // b'", "'a // c'"))  # '//' inside a string is code
assert not same(BASE.replace("'a // b'", "'a  // b'"))  # whitespace inside a string is code
assert not same(BASE.replace('Message', 'Error'))  # code change
assert not same(BASE.replace('s := ', '// s := '))  # code commented out
assert not same(BASE.replace('procedure P', 'procedureP'))  # whitespace removed between tokens
assert not same(BASE.replace("Message('%1', s);\n", "Message('%1', s);\n        Message('%1', s);\n"))
# mixed: a comment change together with a code change is a code change
assert not same(BASE.replace('    begin\n', '    begin\n        // note\n').replace('Message', 'Error'))
assert chk.code_of('a /* x */ b // y\nc') == 'a b c'
print('self-test OK')
