#!/usr/bin/env python3
"""Self-test of check-must-not-compile.py: the header grammar, the diagnostic parser and the comparison. No compiler is run."""
import importlib.util, os, sys, tempfile

here = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location('mnc', os.path.join(here, 'check-must-not-compile.py'))
mnc = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mnc)

failures = []


def expect(cond, what):
    if not cond:
        failures.append(what)


h = mnc.parse_header("// @expect AL0161 | 'Hidden' is inaccessible\n// @target OnPrem\n// a note\n// @min-al 18\n// @appjson {\"a\": 1}\n\ntable 1 \"T\" {}\n// @expect AL9999 | after code\n")
expect(h['expect'] == [('AL0161', "'Hidden' is inaccessible")], 'expect line: %r' % h['expect'])
expect(h['target'] == 'OnPrem' and h['min-al'] == '18' and h['appjson'] == {'a': 1}, 'keys: %r' % h)

out = ("case.al(14,9): error AL0161: 'Hidden' is inaccessible due to its protection level [/tmp/x/app.json]\n"
       "warning AL0432: not an error\n"
       "app.json(5,3): error AL0124: The property 'x' cannot be used in this context\n"
       "error AL1009: Unrecognized option: '/foo'\n")
d = mnc.parse_diagnostics(out)
expect([c for c, _, _ in d] == ['AL0161', 'AL0124', 'AL1009'], 'codes: %r' % d)
expect(d[0][1] == "'Hidden' is inaccessible due to its protection level", 'message trimmed: %r' % d[0][1])

found = [('AL0161', "'Hidden' is inaccessible due to its protection level")]
expect(mnc.check([('AL0161', "'Hidden' is inaccessible")], found) == [], 'prefix match')
expect(mnc.check([('AL0161', 'other text')], found) != [], 'other text is a problem')
expect(mnc.check([('AL0440', '')], found) != [], 'missing code is a problem')
expect(mnc.check([], found) != [], 'extra diagnostic is a problem')
expect(mnc.check([('AL0161', '')], found) == [], 'empty text matches any')

expect(mnc.applies({'from': '28'}, 27, None) is False and mnc.applies({'until': '27'}, 28, None) is False, 'bc range')
expect(mnc.applies({'min-al': '18'}, 27, 16) is False and mnc.applies({'min-al': '18'}, 27, 18) is True, 'min-al')

d = mnc.dependency('AL Language XApp B')
expect(d == {'id': 'c87ced6d-11a6-4ad2-87c7-ac10083d0a2f', 'name': 'AL Language XApp B', 'publisher': 'Zulu Probe Publisher', 'version': '1.0.0.0'}, 'corpus dependency: %r' % d)
expect(mnc.dependency('Base Application')['version'] == '27.0.0.0', 'Microsoft dependency version')
for name, (gid, pub, ver) in mnc.CORPUS_DEPENDENCIES.items():
    folder = {'AL Internals Test Fixture': 'al-language-internals-fixture',
              'AL Language XApp Xliff DeAt': 'al-language-xapp-xliff-deat',
              'AL Language XApp Xliff DeDe': 'al-language-xapp-xliff-dede',
              'AL Language XApp Xliff De': 'al-language-xapp-xliff-de',
              'AL Language XApp Xliff Both': 'al-language-xapp-xliff-both'}.get(name, 'al-language-xapp-' + name[-1].lower())
    import json
    manifest = json.load(open(os.path.join(here, '..', '..', 'tests', folder, 'app.json')))
    expect((manifest['id'], manifest['name'], manifest['publisher'], manifest['version']) == (gid, name, pub, ver), 'CORPUS_DEPENDENCIES %s matches %s/app.json' % (name, folder))

cases = os.path.join(here, '..', '..', 'tests', 'must-not-compile', 'cases')
for f in sorted(os.listdir(cases)):
    if f.endswith('.al'):
        hh = mnc.parse_header(open(os.path.join(cases, f)).read())
        expect(hh['expect'] != [], '%s has no @expect line' % f)
        expect(all(c.startswith('AL') for c, _ in hh['expect']), '%s: bad code' % f)

# The order of the diagnostics (order.tsv): the parser, the row logic and the comparison.
out = ("case.al(14,9): error AL0296: first\n"
       "case.al(9,3): warning AL0432: not an error\n"
       "case.al(4,30): error AL0850: second\n"
       "case.al(4,30): error AL0296: third [/tmp/x/app.json]\n")
od = mnc.ordered_diagnostics(out)
expect(od == [('AL0296', '14:9'), ('AL0850', '4:30'), ('AL0296', '4:30')], 'ordered diagnostics keep the printed order, errors only: %r' % od)
rows = {}
mnc.add_order_row(rows, 'c1', 27, 16, od)
mnc.add_order_row(rows, 'c1', 27, 30, od)
mnc.add_order_row(rows, 'c1', 27, 18, [('AL0850', '4:30'), ('AL0296', '14:9'), ('AL0296', '4:30')])
expect(len(rows[('c1', 27)]) == 2 and rows[('c1', 27)][0][0] == {16, 30}, 'same codes share a row: %r' % rows)
text = mnc.format_order(rows)
expect(mnc.parse_order(text) == rows, 'order file round trip')
rec = mnc.parse_order(text)[('c1', 27)]
expect(mnc.check_order(rec, 16, od) == [], 'recorded order passes')
expect(mnc.check_order(rec, 16, [od[1], od[0], od[2]]) != [], 'another order fails')
expect(mnc.check_order(rec, 18, od) != [] and mnc.check_order(rec, 18, [('AL0850', '1:1'), ('AL0296', '2:2'), ('AL0296', '3:3')]) == [], 'rows are per AL major; positions are not compared')
expect(mnc.check_order(rec, None, od) == [], 'unknown AL major accepts any recorded order')
expect(mnc.check_order(rec, 17, od) != [], 'no row for an AL major is a problem')
mnc.drop_order_rows(rows, 27, 30)
expect(rows[('c1', 27)][0][0] == {16} and len(rows[('c1', 27)]) == 2, 'drop forgets one AL major')
mnc.drop_order_rows(rows, 27, 16)
mnc.drop_order_rows(rows, 27, 18)
expect(rows == {}, 'rows without an AL major disappear')

# order.tsv against the cases: no compiler. Every row belongs to a case that applies to its BC major, holds exactly the @expect codes, and has
# a position for each code. Every case with two or more @expect lines has a row for each BC major (27, 28, 29) it applies to.
order_file = os.path.join(here, '..', '..', 'tests', 'must-not-compile', 'order.tsv')
recorded = mnc.parse_order(open(order_file).read())
heads = {f[:-3]: mnc.parse_header(open(os.path.join(cases, f)).read()) for f in os.listdir(cases) if f.endswith('.al')}
for (stem, major), rs in recorded.items():
    if stem not in heads:
        expect(False, 'order.tsv: no case %s' % stem)
        continue
    expect(mnc.applies(heads[stem], major, None), 'order.tsv: %s does not apply to BC %d' % (stem, major))
    for als, r in rs:
        expect(als <= {16, 17, 18, 30}, 'order.tsv: %s BC %d: AL majors %r' % (stem, major, als))
        expect(sorted(c for c, _ in r) == sorted(c for c, _ in heads[stem]['expect']), 'order.tsv: %s BC %d: codes differ from the @expect lines' % (stem, major))
        expect(all(p != '' and ':' in p for _, p in r), 'order.tsv: %s BC %d: bad position' % (stem, major))
for stem, hh in heads.items():
    if len(hh['expect']) > 1:
        for major in (27, 28, 29):
            expect(not mnc.applies(hh, major, None) or (stem, major) in recorded, 'order.tsv: no row for %s on BC %d' % (stem, major))

if failures:
    print('FAIL:\n  ' + '\n  '.join(failures))
    sys.exit(1)
print('ok')
