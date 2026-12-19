#!/usr/bin/env python3
"""Self-test of check-version-change-docs.py: a documented id passes; a missing page (for a comment id and for an id
inside a sentence), a bad id, a page whose front matter id differs from its file name and a probe line without the
page's id fail."""
import importlib.util
import os
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('cvcd', os.path.join(HERE, 'check-version-change-docs.py'))
cvcd = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cvcd)


def write(root, rel, text):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def run(files):
    with tempfile.TemporaryDirectory() as root:
        for rel, text in files.items():
            write(root, rel, text)
        return cvcd.check(root)


PAGE = '---\nid: 29.1-page-part-refresh\ntitle: x\n---\nbody\n'

ids, problems = run({
    'tests/a/X.al': '#if BC29PLUS // version change: 29.1-page-part-refresh\n#endif\n',
    'docs/content/changes/29.1-page-part-refresh.md': PAGE,
    'docs/content/changes/_index.md': '---\ntitle: Changes\n---\n',
})
assert list(ids) == ['29.1-page-part-refresh'] and problems == [], problems

ids, problems = run({'tests/a/X.al': 'x\n  // Version change: 29.1-missing-page\n'})
assert len(problems) == 1 and 'X.al:2' in problems[0] and 'has no page' in problems[0], problems

ids, problems = run({'tests/a/X.al': '// version change: page-part-refresh\n'})
assert len(problems) == 1 and 'not of the form' in problems[0], problems

ids, problems = run({'docs/content/changes/29.1-a.md': '---\nid: 29.1-b\n---\n'})
assert len(problems) == 1 and 'differs from the file name' in problems[0], problems

ids, problems = run({'tests/a/X.txt': '// version change: 29.1-not-al\n'})
assert ids == {} and problems == [], problems

# An id inside a sentence counts, in both written forms; a token on a line without "version change" does not.
ids, problems = run({
    'tests/a/X.al': '// 29.1 (version changes 29.1-contoso-series, 29.1-job-queue-entry): more rows\n'
                    '    // (64 rows on 29.0, version change: 29.1-mdm-row).\n'
                    '// see 29.1-not-an-id and 27.5-28.5\n',
})
assert sorted(ids) == ['29.1-contoso-series', '29.1-job-queue-entry', '29.1-mdm-row'], ids
assert len(problems) == 3 and all('has no page' in p for p in problems), problems
assert any('X.al:1' in p and '29.1-job-queue-entry' in p for p in problems), problems
assert any('X.al:2' in p and '29.1-mdm-row ' in p for p in problems), problems

# Probe lines: each entry must name an existing line that holds the page's id.
PROBES = ('---\nid: 29.1-page-part-refresh\ntitle: x\nprobes:\n  - tests/a/X.al:2\n  - tests/a/X.al:1\n'
          '  - tests/a/Gone.al:1\n  - tests/a/X.al:9\nsummary: y\n---\nbody\n')
ids, problems = run({
    'tests/a/X.al': 'begin\n// version change: 29.1-page-part-refresh\nend\n',
    'docs/content/changes/29.1-page-part-refresh.md': PROBES,
})
assert len(problems) == 3, problems
assert any('X.al:1 does not hold the id' in p for p in problems), problems
assert any('Gone.al:1: no such file' in p for p in problems), problems
assert any('X.al:9: the file has' in p for p in problems), problems

print('check-version-change-docs.py: all self-tests passed')
