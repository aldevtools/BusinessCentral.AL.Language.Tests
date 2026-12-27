#!/usr/bin/env python3
"""Self-test of check-file-names.py."""
import importlib.util
import unittest
from pathlib import Path

_spec = importlib.util.spec_from_file_location('check_file_names', Path(__file__).with_name('check-file-names.py'))
cfn = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cfn)


class FileNames(unittest.TestCase):
    def test_names_windows_refuses(self):
        for path in ('res/ih-eos/nul.txt', 'res/NUL', 'a/con/b.al', 'a/Com1.tar.gz', 'a/b:c.al', 'a/b?.al', 'a/b\\c.al',
                     'a/b .al ', 'a/dir./b.al'):
            self.assertIsNotNone(cfn.reason(path), path)

    def test_names_windows_accepts(self):
        for path in ('res/ih-eos/nul-byte.txt', 'a/null.txt', 'a/com10.al', 'a/console.al', 'a/.gitignore', 'a/b c.al',
                     'a/\u00e41.lrg', '.github/scripts/x.py'):
            self.assertIsNone(cfn.reason(path), path)

    def test_two_paths_that_differ_in_case_only(self):
        self.assertEqual([p for p, _ in cfn.problems(['a/B.al', 'a/b.al', 'a/c.al'])], ['a/b.al'])


if __name__ == '__main__':
    unittest.main()
