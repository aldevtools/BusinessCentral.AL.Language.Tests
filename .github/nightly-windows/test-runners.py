#!/usr/bin/env python3
"""The test runner of every test codeunit in the Windows nightly: the one the Linux legs use for it.

    test-runners.py pin                          prints ref=<the bc-linux commit bc-leg.yml pins>
    test-runners.py plan --major N --classifier FILE --out JSON APP...

On BC 28 and later the Linux legs split the test codeunits (bc-linux, run-tests-hybrid.py): first those that the platform runs itself,
with the isolation of their RequiredTestIsolation property, then all others under Microsoft's "Test Runner - Isol. Codeunit"
(130450), where that property changes nothing. bc-linux's own classifier decides which codeunit goes where; it is run here from the
commit the Linux legs use, so there is no second copy of its rules. On BC 27 the platform has no runner of its own: all under 130450.

BcContainerHelper cannot let the platform run them. "LT Nightly Platform Runner" (97934, .github/nightly-windows/test-runners) stands
in for it: it reads the property and starts the test runner with that isolation.

JSON is {APP: {"runner": 97934, "codeunits": [ids]}}. A codeunit that is not in it runs under 130450, as on Linux.
"""
import argparse
import json
import re
import subprocess
import sys

PLATFORM_RUNNER = 97934
BC_LEG = '.github/workflows/bc-leg.yml'
# The app under test of the Linux legs, which they scan for API pages: a codeunit that opens one as a TestPage runs under 130450.
APP_UNDER_TEST = 'tests/al-language-support'


def pin():
    with open(BC_LEG, encoding='utf-8') as f:
        refs = set(re.findall(r'(?m)^\s*bc_linux_ref:\s*"([0-9a-f]{40})"', f.read()))
    if len(refs) != 1:
        sys.exit(f'::error file={BC_LEG}::{len(refs)} different commits in bc_linux_ref, expected 1: {sorted(refs)}')
    return refs.pop()


def platform_codeunits(app, major, classifier):
    if major < 28:
        return []
    symbols = ','.join(f'BC{v}PLUS' for v in range(27, major + 1))  # as ci.yml defines them per leg
    out = subprocess.run([sys.executable, classifier, app, '--api-page-source', APP_UNDER_TEST, '--define', symbols, '--format', 'json'],
                         check=True, stdout=subprocess.PIPE, text=True).stdout
    ids = json.loads(out)['hub']
    if not ids:
        sys.exit(f'::error ::{app}: bc-linux gives the platform no test codeunit on BC {major}. The classifier or its output changed.')
    return ids


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest='command', required=True)
    sub.add_parser('pin')
    p = sub.add_parser('plan')
    p.add_argument('--major', type=int, required=True)
    p.add_argument('--classifier', required=True)
    p.add_argument('--out', required=True)
    p.add_argument('apps', nargs='+')
    a = ap.parse_args()
    if a.command == 'pin':
        print(f'ref={pin()}')
        return
    plan = {app: {'runner': PLATFORM_RUNNER, 'codeunits': platform_codeunits(app, a.major, a.classifier)} for app in a.apps}
    with open(a.out, 'w', encoding='utf-8') as f:
        json.dump(plan, f)
    for app, p in plan.items():
        print(f'{app}: {len(p["codeunits"])} test codeunits under {p["runner"]}, all others under 130450')


if __name__ == '__main__':
    main()
