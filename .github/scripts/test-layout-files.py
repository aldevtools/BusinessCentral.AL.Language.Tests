#!/usr/bin/env python3
"""Self-test of check-layout-files.py. Run: python3 .github/scripts/test-layout-files.py"""
import importlib.util
import os
import tempfile

spec = importlib.util.spec_from_file_location('check', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'check-layout-files.py'))
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)


def tree(files):
    """[(app, path, number of layouts), ...] that the check flags in a repository holding `files`."""
    with tempfile.TemporaryDirectory() as repo:
        for name, text in files.items():
            path = os.path.join(repo, 'tests', name)
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, 'w', encoding='utf-8-sig') as f:
                f.write(text)
        return [(app, path, len(where)) for app, path, where in check.shared(repo)]


def app(*sources):
    files = {'a/app.json': '{}'}
    files.update({'a/%d.al' % i: s for i, s in enumerate(sources)})
    return tree(files)


ONE = "LayoutFile = './l/x.docx';"
for prop in ('LayoutFile', 'RDLCLayout', 'WordLayout', 'ExcelLayout', 'wordlayout'):
    assert app(ONE, "%s = './l/x.docx';" % prop) == [('a', './l/x.docx', 2)], prop
assert app(ONE + '\n' + ONE) == [('a', './l/x.docx', 2)], 'two renderings of one file of one report'
assert app("RDLCLayout = 'x.rdl';", "RDLCLayout = './X.rdl';", "RDLCLayout = '.\\x.rdl';") == [('a', 'x.rdl', 3)], 'one file, three spellings'
assert app("Caption = 'http://a'; " + ONE, ONE) == [('a', './l/x.docx', 2)], 'a string with // before the property'
assert app("WordLayout = 'l/it''s.docx';", "WordLayout = \"a'b\"; WordLayout = 'l/it''s.docx';") == [('a', "l/it's.docx", 2)]

assert app(ONE, "LayoutFile = './l/y.docx';") == []
assert app(ONE, "LayoutFile = './m/x.docx';") == [], 'another folder'
assert app(ONE, '// ' + ONE, '/* ' + ONE + '\n' + ONE + ' */', "Caption = 'WordLayout = ''./l/x.docx''';") == [], 'comments and strings'
assert tree({'a/app.json': '{}', 'a/r.al': ONE, 'b/app.json': '{}', 'b/r.al': ONE}) == [], 'two apps may share a file'
print('check-layout-files self-test: ok')
