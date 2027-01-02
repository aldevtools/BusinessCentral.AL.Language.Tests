#!/usr/bin/env python3
"""Compile every file of tests/must-not-compile/cases/ with a real AL compiler and check that it is REJECTED with exactly the diagnostics
the header of the file records. See tests/must-not-compile/README.md for the header grammar.

usage: check-must-not-compile.py --al "<AL command>" --symbols DIR [--bc-major 27] [--al-major N] [--cases DIR] [--only NAME] [--keep]
                                 [--order FILE] [--require-order] [--record-order FILE]
  --al        the compiler command, called as: <al> compile /project:DIR /packagecachepath:DIR/.alpackages /out:FILE [/define:...]
  --symbols   a folder with the .app symbol packages of the BC major (Application, Base Application, System Application, ...)
  --bc-major  the BC major under test (decides @from / @until); default 27
  --al-major  the compiler's major version (decides @min-al); default: unknown, cases with @min-al are then run
  --order     the order file (default tests/must-not-compile/order.tsv): a case with a row for the BC major must also report its codes in
              the recorded ORDER (the @expect lines stay a multiset: the order is the compiler's, not the writer's)
  --require-order  a case with two or more @expect lines and no order row for the BC major fails
  --record-order   measure instead of check: write the order rows of this BC major into FILE (rows of other majors are kept)
Exit status 0 when every case behaves as recorded, 1 otherwise."""
import argparse, json, os, re, shutil, subprocess, sys, tempfile

DIAG = re.compile(r'^(?:(?P<file>.*?)(?:\((?P<line>\d+),(?P<col>\d+)\))?: )?error (?P<code>AL\d+): (?P<msg>.*?)\s*(?:\[.*\])?\s*$')

DEFAULT_APP = {
    "id": "6c1f3a52-1b6e-4d1e-9a0a-1f7e4c2b9d10",
    "name": "Must Not Compile",
    "publisher": "AL Language",
    "version": "1.0.0.0",
    "dependencies": [],
    "idRanges": [{"from": 50000, "to": 59999}],
    "platform": "27.0.0.0",
    "application": "27.0.0.0",
    "runtime": "16.0",
    "target": "Cloud",
}
# The app runtime follows the BC major: the newest runtime each server accepts at publish
# (corpus run 39110861115: 27.5 up to 16.1, 28.5 up to 17.1, 29.0 up to 18.0).
RUNTIME_BY_BC_MAJOR = {27: "16.1", 28: "17.1", 29: "18.0"}
DEPENDENCIES = {
    "Base Application": ("437dbf0e-84ff-417a-965d-ed2bb9650972", "Microsoft"),
    "System Application": ("63ca2fa4-4f03-4f2b-a480-172fef340d3f", "Microsoft"),
}
# Corpus apps a cross-app case may depend on (CONTRIBUTING.md, "Multi-app fixtures"). Their compiled .app files, and those of their own
# dependencies, must be in the --symbols folder: compile them first, in the order ci.yml lists them.
CORPUS_DEPENDENCIES = {
    "AL Internals Test Fixture": ("f1e2d3c4-b5a6-7890-fedc-ba9876543210", "AL Language", "1.0.0.0"),
    "AL Language XApp A": ("cd6a4292-f27b-4af9-89bc-15a5956f5c71", "AL Language", "1.0.0.0"),
    "AL Language XApp B": ("c87ced6d-11a6-4ad2-87c7-ac10083d0a2f", "Zulu Probe Publisher", "1.0.0.0"),
    "AL Language XApp C": ("0df0fadc-d339-4b0f-a1d5-51dc51f10900", "Bravo Probe Publisher", "1.0.0.0"),
    "AL Language XApp D": ("e92be076-de11-44ed-895e-17031341df29", "Mike Probe Publisher", "1.0.0.0"),
    "AL Language XApp N": ("01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53", "Yankee Probe Publisher", "1.0.0.0"),
    "AL Language XApp T": ("f7c3b9d2-6a41-4e85-8d0f-b3a97c5e1d26", "Aaa Probe Publisher", "1.0.0.0"),
    "AL Language XApp M": ("0b3f52e8-9d3a-4f61-b8e2-5a07c3d91f45", "Echo Probe Publisher", "1.0.0.0"),
    "AL Language XApp F": ("f2a8c113-3c17-4e9a-a5d4-e81b26f07c39", "Whiskey Probe Publisher", "1.0.0.0"),
    "AL Language XApp P": ("81d95739-d271-4364-bc3b-8aafc69f5ca7", "Papa Probe Publisher", "1.0.0.0"),
    "AL Language XApp Q": ("b3df6315-d3ae-434a-9c44-1d8e8bfb488f", "Quebec Probe Publisher", "1.0.0.0"),
    "AL Language XApp R": ("8d5bc3ff-ae9d-4b13-9f2f-ba17e5555a2b", "Romeo Probe Publisher", "1.0.0.0"),
    "AL Language XApp U": ("a208cf1e-1b90-45ac-be85-129a4f96fe00", "Uniform Probe Publisher", "1.0.0.0"),
    "AL Language XApp V": ("5b0e7c3d-91a4-4f6e-b2d8-3c7a1e9f4d26", "Vantage Probe Publisher", "1.0.0.0"),
    "AL Language XApp Xliff DeAt": ("7c1d4e2a-5b93-4f60-8a17-3e9d0c6b2f41", "Xliff Probe Publisher", "1.0.0.0"),
    "AL Language XApp Xliff DeDe": ("2b8f6a30-91d4-4c75-b3e8-6a05d7f1c924", "Xliff Probe Publisher", "1.0.0.0"),
    "AL Language XApp Xliff De": ("e4a09d57-3c26-48b1-9f7a-d15b82c0a63e", "Xliff Probe Publisher", "1.0.0.0"),
    "AL Language XApp Xliff Both": ("93f5b2c8-7e0a-4d19-a6c4-0b8e1d37f5a2", "Xliff Probe Publisher", "1.0.0.0"),
}


def dependency(name):
    """The app.json dependency entry for a name of @depends."""
    if name in CORPUS_DEPENDENCIES:
        gid, pub, ver = CORPUS_DEPENDENCIES[name]
    else:
        (gid, pub), ver = DEPENDENCIES[name], "27.0.0.0"
    return {"id": gid, "name": name, "publisher": pub, "version": ver}


def parse_header(text):
    """Return the dict of the '// @key value' lines at the top of the file."""
    h = {"expect": [], "appjson": {}}
    for line in text.splitlines():
        m = re.match(r'^//\s*@(\w[\w-]*)\s*(.*)$', line)
        if not m:
            if line.strip() == '' or line.startswith('//'):
                continue
            break
        key, val = m.group(1), m.group(2).strip()
        if key == 'expect':
            code, _, msg = val.partition('|')
            h['expect'].append((code.strip(), msg.strip()))
        elif key == 'appjson':
            h['appjson'].update(json.loads(val))
        else:
            h[key] = val
    return h


def parse_diagnostics(output):
    found = []
    for line in output.splitlines():
        m = DIAG.match(line.strip())
        if m:
            found.append((m.group('code'), m.group('msg').strip(), m.group('line')))
    return found


def applies(h, bc_major, al_major):
    if 'from' in h and bc_major < int(h['from']):
        return False
    if 'until' in h and bc_major > int(h['until']):
        return False
    if 'min-al' in h and al_major is not None and al_major < int(h['min-al']):
        return False
    if 'max-al' in h and al_major is not None and al_major > int(h['max-al']):
        return False
    return True


def build_project(root, case_path, h, symbols, runtime=None):
    app = json.loads(json.dumps(DEFAULT_APP))
    if runtime:
        app['runtime'] = runtime
    app['target'] = h.get('target', 'Cloud')
    for name in h.get('depends', 'Base Application,System Application').split(','):
        name = name.strip()
        if name:
            app['dependencies'].append(dependency(name))
    app.update(h['appjson'])
    os.makedirs(os.path.join(root, 'src'))
    os.makedirs(os.path.join(root, '.alpackages'))
    json.dump(app, open(os.path.join(root, 'app.json'), 'w'), indent=2)
    shutil.copy(case_path, os.path.join(root, 'src', 'case.al'))
    for f in os.listdir(symbols):
        if f.endswith('.app'):
            os.symlink(os.path.abspath(os.path.join(symbols, f)), os.path.join(root, '.alpackages', f))


def run_case(al, symbols, case_path, h, define, runtime=None):
    with tempfile.TemporaryDirectory(prefix='mnc-') as root:
        build_project(root, case_path, h, symbols, runtime)
        cmd = al.split() + ['compile', '/project:' + root, '/packagecachepath:' + os.path.join(root, '.alpackages'),
                            '/out:' + os.path.join(root, 'out.app')]
        if define:
            cmd.append('/define:' + define)
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL, text=True)
        built = os.path.exists(os.path.join(root, 'out.app'))
        return p.returncode, built, p.stdout


ORDER_HEADER = ('# The order in which the AL compiler reports the diagnostics of a must-not-compile case, per BC major (tests/must-not-compile/README.md,\n'
                '# "Order of the diagnostics"). Columns: case file stem, BC major, the AL major(s) of the compiler the row holds for, the codes in the\n'
                '# compiler\'s order, line:col of each. Written by check-must-not-compile.py --record-order; checked by check-must-not-compile.py\n'
                '# (--order) with a compiler, and by test-must-not-compile.py (rows and @expect lines agree) without one.')


def parse_order(text):
    """{(case stem, bc major): [(set of AL majors, [(code, 'line:col'), ...]), ...]} from the text of an order file."""
    rows = {}
    for line in text.splitlines():
        if not line.strip() or line.startswith('#'):
            continue
        stem, major, als, codes, pos = line.split('\t')
        rows.setdefault((stem, int(major)), []).append(({int(x) for x in als.split(',')}, list(zip(codes.split(), pos.split()))))
    return rows


def format_order(rows):
    out = [ORDER_HEADER]
    for key in sorted(rows):
        for als, r in sorted(rows[key], key=lambda x: sorted(x[0])):
            out.append('%s\t%d\t%s\t%s\t%s' % (key[0], key[1], ','.join(map(str, sorted(als))), ' '.join(c for c, _ in r), ' '.join(p for _, p in r)))
    return '\n'.join(out) + '\n'


def add_order_row(rows, stem, bc_major, al_major, found):
    """Record `found` ([(code, pos)]) for a compiler of `al_major`: it joins the row with the same codes, or starts a new one."""
    for als, r in rows.setdefault((stem, bc_major), []):
        if [c for c, _ in r] == [c for c, _ in found]:
            als.add(al_major)
            return
    rows[(stem, bc_major)].append(({al_major}, found))


def drop_order_rows(rows, bc_major, al_major):
    """Forget what the compiler of `al_major` was recorded to do for `bc_major`."""
    for key in [k for k in rows if k[1] == bc_major]:
        for als, _ in rows[key]:
            als.discard(al_major)
        rows[key] = [(als, r) for als, r in rows[key] if als]
        if not rows[key]:
            del rows[key]


def ordered_diagnostics(output):
    """The error diagnostics of a compiler run in the order the compiler printed them: [(code, 'line:col')]."""
    found = []
    for line in output.splitlines():
        m = DIAG.match(line.strip())
        if m:
            found.append((m.group('code'), '%s:%s' % (m.group('line') or '-', m.group('col') or '-')))
    return found


def check_order(recorded, al_major, found):
    """Problems when the codes of `found` ([(code, pos)]) are not in the order recorded for the compiler of `al_major` (any recorded
    order is accepted when the AL major is unknown). `recorded` is the list of rows of the case and BC major. Positions are not compared."""
    got = [c for c, _ in found]
    rows = [r for als, r in recorded if al_major is None or al_major in als]
    if not rows:
        return ['no order recorded for the AL %s compiler' % al_major]
    if any([c for c, _ in r] == got for r in rows):
        return []
    return ['codes in another order than recorded: %s (recorded %s)' % (' '.join(got), ' / '.join(' '.join(c for c, _ in r) for r in rows))]


def check(expected, found):
    """Return a list of problems; the codes must match as a multiset and every recorded message must be the start of (or equal to) the found one:
    the compilers differ in the explanation they append after the first sentence."""
    problems = []
    exp = list(expected)
    got = list(found)
    for code, msg in exp:
        hit = next((g for g in got if g[0] == code and (msg == '' or g[1] == msg or g[1].startswith(msg))), None)
        if hit is None:
            same = [g for g in got if g[0] == code]
            if same:
                problems.append('code %s found with another text: %r (recorded %r)' % (code, same[0][1], msg))
            else:
                problems.append('expected diagnostic %s not reported' % code)
        else:
            got.remove(hit)
    for g in got:
        problems.append('unexpected diagnostic %s: %s' % (g[0], g[1]))
    return problems


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--al', required=True)
    ap.add_argument('--symbols', required=True)
    ap.add_argument('--bc-major', type=int, default=27)
    ap.add_argument('--al-major', type=int)
    ap.add_argument('--runtime', help='app.json runtime; default follows --bc-major (RUNTIME_BY_BC_MAJOR)')
    ap.add_argument('--cases', default=os.path.join(os.path.dirname(__file__), '..', '..', 'tests', 'must-not-compile', 'cases'))
    ap.add_argument('--only')
    ap.add_argument('--order', default=os.path.join(os.path.dirname(__file__), '..', '..', 'tests', 'must-not-compile', 'order.tsv'))
    ap.add_argument('--require-order', action='store_true')
    ap.add_argument('--record-order')
    a = ap.parse_args()
    cases = sorted(f for f in os.listdir(a.cases) if f.endswith('.al'))
    if a.only:
        cases = [c for c in cases if a.only in c]
    runtime = a.runtime or RUNTIME_BY_BC_MAJOR.get(a.bc_major)
    order = parse_order(open(a.order).read()) if os.path.exists(a.order) else {}
    measured = {}
    bad = 0
    ran = 0
    for c in cases:
        path = os.path.join(a.cases, c)
        h = parse_header(open(path).read())
        if not h['expect']:
            print('FAIL %s: no @expect line' % c)
            bad += 1
            continue
        if not applies(h, a.bc_major, a.al_major):
            print('skip %s (BC %d, AL %s)' % (c, a.bc_major, a.al_major))
            continue
        rc, built, out = run_case(a.al, a.symbols, path, h, 'BC%dPLUS' % a.bc_major, runtime)
        ran += 1
        found = [(code, msg) for code, msg, _ in parse_diagnostics(out)]
        problems = check(h['expect'], found)
        stem = c[:-3]
        if a.record_order:
            if len(h['expect']) > 1 and not problems:
                measured[stem] = ordered_diagnostics(out)
        elif (stem, a.bc_major) in order:
            problems += check_order(order[(stem, a.bc_major)], a.al_major, ordered_diagnostics(out))
        elif a.require_order and len(h['expect']) > 1:
            problems.append('no order row for BC %d in %s' % (a.bc_major, a.order))
        if built or rc == 0:
            problems.append('the compiler ACCEPTED the file')
        if problems:
            bad += 1
            print('FAIL %s' % c)
            for p in problems:
                print('     ' + p)
        else:
            print('ok   %s  (%s)' % (c, ', '.join(code for code, _ in h['expect'])))
    if a.record_order:
        if a.al_major is None:
            sys.exit('--record-order needs --al-major')
        rows = parse_order(open(a.record_order).read()) if os.path.exists(a.record_order) else {}
        if not a.only:
            drop_order_rows(rows, a.bc_major, a.al_major)
        for stem, found in measured.items():
            for als, _ in rows.get((stem, a.bc_major), []):
                als.discard(a.al_major)
            rows[(stem, a.bc_major)] = [(als, r) for als, r in rows.get((stem, a.bc_major), []) if als]
            add_order_row(rows, stem, a.bc_major, a.al_major, found)
        open(a.record_order, 'w').write(format_order(rows))
        print('%d order row(s) of BC %d written to %s' % (len(measured), a.bc_major, a.record_order))
    print('%d case(s) run, %d failed' % (ran, bad))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
