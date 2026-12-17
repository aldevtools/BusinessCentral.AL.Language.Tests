#!/usr/bin/env python3
"""Self-test of support-app.py on a small synthetic tree: the membership rule, the closure and the cycle report."""
import importlib.util
import json
import os
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location('support_app', os.path.join(HERE, 'support-app.py'))
sa = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sa)

MAIN_ID = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'


def put(root, rel, text):
    path = os.path.join(root, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def tree(root, main_files, side_files):
    put(root, 'tests/al-language/app.json', json.dumps({'id': MAIN_ID, 'dependencies': []}))
    put(root, 'tests/al-language-onprem/app.json', json.dumps({'id': 'x', 'dependencies': [{'id': MAIN_ID}]}))
    for rel, text in main_files.items():
        put(root, 'tests/al-language/' + rel, text)
    for rel, text in side_files.items():
        put(root, 'tests/al-language-onprem/' + rel, text)


class Members(unittest.TestCase):
    def run_tree(self, main_files, side_files, min_folders=99):
        with tempfile.TemporaryDirectory() as root:
            tree(root, main_files, side_files)
            g, deps, why, order, _sh, _sb, _ss, edges = sa.compute(root, min_folders)
            return {o.display: why[sa.key(o)] for o in order}, edges

    def test_side_seed_and_closure(self):
        members, edges = self.run_tree(
            {'a/Assert.al': 'codeunit 50000 "Assert"\n{\n var R: Record "Row";\n procedure Ok() begin end;\n}\n',
             'a/Row.al': 'table 50001 "Row"\n{\n fields { field(1; "No."; Code[20]) {} }\n}\n',
             'a/Unused.al': 'table 50002 "Unused"\n{\n fields { field(1; "No."; Code[20]) {} }\n}\n'},
            {'T.al': 'codeunit 51000 "T"\n{\n Subtype = Test;\n var A: Codeunit "Assert";\n}\n'})
        self.assertEqual(sorted(members), ['Assert', 'Row'])
        self.assertTrue(members['Assert'].startswith('side'))
        self.assertTrue(members['Row'].startswith('closure'))
        self.assertEqual(edges, [])

    def test_shared_seed_needs_two_folders(self):
        files = {'a/Helper.al': 'codeunit 50000 "Helper"\n{\n}\n',
                 'a/T1.al': 'codeunit 50010 "T1"\n{\n Subtype = Test;\n var H: Codeunit "Helper";\n}\n',
                 'b/T2.al': 'codeunit 50011 "T2"\n{\n Subtype = Test;\n var H: Codeunit "Helper";\n}\n'}
        members, _ = self.run_tree(files, {}, min_folders=2)
        self.assertEqual(sorted(members), ['Helper'])
        members, _ = self.run_tree(files, {}, min_folders=3)
        self.assertEqual(members, {})

    def test_planned_chapter_counts_for_a_file_not_moved_yet(self):
        # both tests still sit in folder a; the plan puts them in two chapters, so the helper is shared
        files = {'a/Helper.al': 'codeunit 50000 "Helper"\n{\n}\n',
                 'a/T1.al': 'codeunit 50010 "T1"\n{\n Subtype = Test;\n var H: Codeunit "Helper";\n}\n',
                 'a/T2.al': 'codeunit 50011 "T2"\n{\n Subtype = Test;\n var H: Codeunit "Helper";\n}\n'}
        members, _ = self.run_tree(files, {}, min_folders=2)
        self.assertEqual(members, {})
        with tempfile.TemporaryDirectory() as d:
            plan = os.path.join(d, 'planned.tsv')
            with open(plan, 'w') as f:
                f.write('# comment\ntests/al-language/a/T1.al\tevents\ntests/al-language/a/T2.al\tlanguage\n')
            sa.load_planned(plan)
        try:
            members, _ = self.run_tree(files, {}, min_folders=2)
        finally:
            sa.PLANNED.clear()
        self.assertEqual(sorted(members), ['Helper'])

    def test_cycle_edge_is_reported_not_followed(self):
        members, edges = self.run_tree(
            {'a/Fix.al': 'codeunit 50000 "Fix"\n{\n procedure Go() begin Codeunit.Run(Codeunit::"T1"); end;\n}\n',
             'a/T1.al': 'codeunit 50010 "T1"\n{\n Subtype = Test;\n}\n'},
            {'S.al': 'codeunit 51000 "S"\n{\n Subtype = Test;\n var F: Codeunit "Fix";\n}\n'})
        self.assertEqual(sorted(members), ['Fix'])
        self.assertEqual(len(edges), 1)
        self.assertIn('Subtype = test', edges[0]['why'])

    def test_extension_and_permission_set_stay(self):
        members, edges = self.run_tree(
            {'a/Row.al': 'table 50001 "Row"\n{\n}\n',
             'a/Ext.al': 'tableextension 50003 "RowExt" extends "Row"\n{\n}\n',
             'a/P.al': 'permissionset 50004 "PS"\n{\n Permissions = tabledata "Row" = R;\n}\n'},
            {'S.al': 'codeunit 51000 "S"\n{\n Subtype = Test;\n var R: Record "Row";\n}\n'})
        self.assertEqual(sorted(members), ['Row'])


class SplitAndCheck(unittest.TestCase):
    MIXED = ('// header\ncodeunit 50010 "T1"\n{\n Subtype = Test;\n var H: Codeunit "Helper";\n}\n\n'
             '// the helper\ncodeunit 50000 "Helper"\n{\n procedure Go() begin end;\n}\n')

    def args(self, root):
        return sa.argparse.Namespace(repo=root, min_folders=99, no_ids=False, seed_prefix=[], no_keepback=True)

    def test_split_moves_objects_by_file_and_by_object(self):
        with tempfile.TemporaryDirectory() as root:
            tree(root, {'a/Mixed.al': self.MIXED, 'a/Row.al': 'table 50001 "Row"\n{\n fields { field(1; "No."; Code[20]) {} }\n}\n'},
                 {'S.al': 'codeunit 51000 "S"\n{\n Subtype = Test;\n var H: Codeunit "Helper"; R: Record "Row";\n}\n'})
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'dependencies': []}))
            self.assertEqual(sa.cmd_split(self.args(root)), 0)
            read = lambda rel: open(os.path.join(root, rel), encoding='utf-8').read()
            # a mixed file keeps its test codeunit; the moved object takes its comment with it
            self.assertEqual(read('tests/al-language/a/Mixed.al'), self.MIXED[:self.MIXED.index('\n\n// the helper') + 1])
            self.assertEqual(read('tests/al-language-support/a/Mixed.al'),
                             '// the helper\ncodeunit 50000 "Helper"\n{\n procedure Go() begin end;\n}\n')
            # a file whose objects all move is renamed
            self.assertFalse(os.path.exists(os.path.join(root, 'tests/al-language/a/Row.al')))
            self.assertTrue(os.path.exists(os.path.join(root, 'tests/al-language-support/a/Row.al')))
            self.assertEqual(sa.cmd_check(self.args(root)), 0)

    def test_split_appends_to_a_file_already_in_the_support_app(self):
        # a later run moves more objects of a file whose first part is already in the support app: append, never overwrite
        with tempfile.TemporaryDirectory() as root:
            tree(root, {'a/Mixed.al': 'page 50002 "Card"\n{\n SourceTable = "Row";\n}\n'},
                 {'S.al': 'codeunit 51000 "S"\n{\n Subtype = Test;\n var C: Page "Card";\n}\n'})
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'dependencies': []}))
            put(root, 'tests/al-language-support/a/Mixed.al', 'table 50001 "Row"\n{\n}\n')
            self.assertEqual(sa.cmd_split(self.args(root)), 0)
            moved = open(os.path.join(root, 'tests/al-language-support/a/Mixed.al'), encoding='utf-8').read()
            self.assertIn('table 50001 "Row"', moved)
            self.assertIn('page 50002 "Card"', moved)
            self.assertFalse(os.path.exists(os.path.join(root, 'tests/al-language/a/Mixed.al')))

    def test_check_reports_an_edge_back_into_al_language(self):
        with tempfile.TemporaryDirectory() as root:
            tree(root, {'a/T1.al': 'codeunit 50010 "T1"\n{\n Subtype = Test;\n}\n'}, {})
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'dependencies': []}))
            put(root, 'tests/al-language-support/H.al',
                'codeunit 50000 "Helper"\n{\n var T: Codeunit "T1";\n procedure Go() begin end;\n}\n')
            self.assertEqual(sa.cmd_check(self.args(root)), 1)

    def test_check_reports_an_object_declared_in_both_apps(self):
        with tempfile.TemporaryDirectory() as root:
            tree(root, {'a/H.al': 'codeunit 50000 "Helper"\n{\n}\n'}, {})
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'dependencies': []}))
            put(root, 'tests/al-language-support/H.al', 'codeunit 50000 "Helper2"\n{\n}\n')
            self.assertEqual(sa.cmd_check(self.args(root)), 1)

    def test_check_reports_a_test_that_pins_an_object_to_the_app_of_the_test(self):
        # a test that asserts "same App Runtime Package ID as a table of this app" must keep the object in this app
        with tempfile.TemporaryDirectory() as root:
            tree(root, {'a/T1.al': 'codeunit 50010 "T1"\n{\n Subtype = Test;\n procedure P()\n var A: Record AllObj;\n begin\n'
                                  '  A.Get(A."Object Type"::Enum, 50000);\n  Assert(A."App Runtime Package ID" = 1);\n end;\n}\n'}, {})
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'publisher': 'S', 'dependencies': []}))
            put(root, 'tests/al-language-support/E.al', 'enum 50000 "RX Status"\n{\n value(0; A) {}\n}\n')
            self.assertEqual(sa.cmd_check(self.args(root)), 1)
            put(root, sa.IDENTITY_REVIEWED, 'tests/al-language/a/T1.al\tRX Status\treviewed\n')
            self.assertEqual(sa.cmd_check(self.args(root)), 0)

    def test_translated_object_stays(self):
        with tempfile.TemporaryDirectory() as root:
            tree(root, {'a/Status.al': 'enum 50000 "RX Status"\n{\n value(0; Draft) { Caption = \'Draft\'; }\n}\n',
                        'a/Plain.al': 'enum 50001 "RX Plain"\n{\n value(0; Draft) { Caption = \'Draft\'; }\n}\n'},
                 {'T.al': 'codeunit 51000 "T"\n{\n Subtype = Test;\n var A: Enum "RX Status"; B: Enum "RX Plain";\n}\n'})
            put(root, 'tests/al-language/Translations/X.nl-NL.xlf',
                '<note from="Xliff Generator" annotates="general" priority="3">Enum RX Status - EnumValue Draft - Property Caption</note>')
            (_g, _d, _w, order, *_rest), keep = sa.plan(root, 99)
            self.assertEqual([o.display for o in order], ['RX Plain'])
            self.assertEqual([v.split(':')[0] for v in keep.values()], ['translation'])

    def test_check_reports_a_support_app_with_the_publisher_of_al_language(self):
        with tempfile.TemporaryDirectory() as root:
            tree(root, {}, {})
            put(root, 'tests/al-language/app.json', json.dumps({'id': MAIN_ID, 'publisher': 'AL Language', 'dependencies': []}))
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'publisher': 'AL Language', 'dependencies': []}))
            self.assertEqual(sa.cmd_check(self.args(root)), 1)
            put(root, 'tests/al-language-support/app.json', json.dumps({'id': 'y', 'publisher': 'AL Language Support', 'dependencies': []}))
            self.assertEqual(sa.cmd_check(self.args(root)), 0)


if __name__ == '__main__':
    unittest.main()
