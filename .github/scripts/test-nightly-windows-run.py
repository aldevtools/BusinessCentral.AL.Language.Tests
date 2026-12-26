#!/usr/bin/env python3
"""Self-test for the step "Run the corpus" of nightly-windows.yml. No network, no BC, no Windows; needs pwsh.

The step's own script is read from the workflow file and run with a fake BcContainerHelper module and a fake
codeunit-coverage.py, so the loop that is tested is the loop the nightly runs. What it holds:
  * three codeunits in a row without a result do not end the run while the test runner still works;
  * a test runner that reports nothing any more ends the run;
  * the results so far and the list of runner stops are saved also when an error ends the run;
  * the extra run of a codeunit that checks the test runner is not merged a second time.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

sys.dont_write_bytecode = True

ROOT = Path(__file__).resolve().parent.parent.parent
WORKFLOW = ROOT / ".github/workflows/nightly-windows.yml"
STEP = "Run the corpus"
FAILURES = 0

# The fake runner runs the codeunits of the range filter in id order. A stopper ends the call; a call whose first codeunit
# is a stopper writes no file. After `dead_after` calls no call writes a file. `stray` is reported by call `stray_call`
# although the filter does not name it.
FAKE_MODULE = r"""
$plan = Get-Content $env:FAKE_PLAN -Raw | ConvertFrom-Json
$script:calls = 0
function Start-Sleep { param([int]$Seconds) }
function Import-Clixml { param($Path) 'credential' }
function Run-TestsInBcContainer {
  param($containerName, $credential, $extensionId, $testCodeunitRange, $interactionTimeout, $culture, $timezone,
        $XUnitResultFileName, $AzureDevOps, $GitHubActions, [switch]$detailed, [switch]$returnTrueIfAllPassed)
  $script:calls++
  "$testCodeunitRange" | Out-File $env:FAKE_CALLS -Append -Encoding utf8
  if ($plan.dead_after -ge 0 -and $script:calls -gt $plan.dead_after) { throw 'fake: no connection' }
  $reported = @()
  foreach ($id in $plan.tests) {
    $in = $false
    foreach ($r in $testCodeunitRange -split '\|') {
      $lo, $hi = [int[]]($r -split '\.\.'); if ($null -eq $hi) { $hi = $lo }
      if ($id -ge $lo -and $id -le $hi) { $in = $true }
    }
    if (-not $in) { continue }
    if ($plan.stoppers -contains $id) { break }
    $reported += $id
  }
  if ($script:calls -eq $plan.stray_call) { $reported += $plan.stray }
  if ($reported.Count -eq 0) { return $false }
  $xml = $reported | ForEach-Object { "<assembly name=`"$_ CU $_`" total=`"1`"><collection name=`"CU $_`"/></assembly>" }
  "<assemblies>$($xml -join '')</assemblies>" | Out-File $XUnitResultFileName -Encoding utf8
  $true
}
Export-ModuleMember -Function Start-Sleep, Import-Clixml, Run-TestsInBcContainer
"""

FAKE_COVERAGE = """import json, os
plan = json.load(open(os.environ['FAKE_PLAN']))
print(json.dumps({'tests': plan['tests'], 'foreign': [999], 'no_methods': [], 'names': {}}))
"""


def check(cond, label):
    global FAILURES
    print(f"  {'ok  ' if cond else 'FAIL'} {label}")
    if not cond:
        FAILURES += 1


def step_script(text, name):
    """The `run: |` block of the step, without its indentation."""
    lines = text.splitlines()
    starts = [i for i, l in enumerate(lines) if l == f"      - name: {name}"]
    if len(starts) != 1:
        sys.exit(f"{WORKFLOW.name}: {len(starts)} steps named {name!r}, expected 1")
    i = lines.index("        run: |", starts[0]) + 1
    body = []
    while i < len(lines) and (not lines[i].strip() or lines[i].startswith(" " * 10)):
        body.append(lines[i][10:])
        i += 1
    return "\n".join(body)


def run(script, tests, stoppers=(), dead_after=-1, stray_call=0, stray=0):
    """Runs the step. Returns (exit code, log, range filter of every call, reported ids, runner stop ids, ABORTED value)."""
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        ws = tmp / "ws"
        for app in ("al-language", "al-language-onprem"):
            (ws / "tests" / app).mkdir(parents=True)
            (ws / "tests" / app / "app.json").write_text(
                json.dumps({"id": app, "publisher": "P", "name": app, "version": "1.0.0.0"}))
            (ws / ".output").mkdir(exist_ok=True)
            (ws / ".output" / f"P_{app}_1.0.0.0.app").write_text("")
        (ws / ".github/scripts").mkdir(parents=True)
        (ws / ".github/scripts/codeunit-coverage.py").write_text(FAKE_COVERAGE)
        (tmp / "modules/BcContainerHelper").mkdir(parents=True)
        (tmp / "modules/BcContainerHelper/BcContainerHelper.psm1").write_text(FAKE_MODULE)
        (tmp / "bin").mkdir()
        (tmp / "bin/python").symlink_to(sys.executable)
        (tmp / "plan.json").write_text(json.dumps({"tests": list(tests), "stoppers": list(stoppers), "dead_after": dead_after,
                                                   "stray_call": stray_call, "stray": stray}))
        # As GitHub runs a `shell: pwsh` step. The fake module goes first on the module path in the script itself: pwsh puts the
        # user's own modules before the value it inherits, and a real BcContainerHelper may be installed there.
        (tmp / "step.ps1").write_text(f"$env:PSModulePath = '{tmp / 'modules'}{os.pathsep}' + $env:PSModulePath\n"
                                      "$ErrorActionPreference = 'stop'\n" + script +
                                      "\nif ((Test-Path -LiteralPath variable:\\LASTEXITCODE)) { exit $LASTEXITCODE }\n")
        env = dict(os.environ, GITHUB_WORKSPACE=str(ws), RUNNER_TEMP=str(tmp), GITHUB_ENV=str(tmp / "env"),
                   PATH=f"{tmp / 'bin'}{os.pathsep}{os.environ['PATH']}",
                   CONTAINER_NAME="c", BCCH_VERSION="fake", CULTURE="en-US", TIMEZONE="UTC",
                   SHARD_I="2", SHARD_RANGE="1..100",  # shard 2: al-language only
                   FAKE_PLAN=str(tmp / "plan.json"), FAKE_CALLS=str(tmp / "calls"))
        p = subprocess.run(["pwsh", "-NoProfile", "-NonInteractive", "-Command", f". '{tmp / 'step.ps1'}'"],
                           env=env, cwd=ws, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
        if not (tmp / "calls").exists():
            sys.exit(f"the step never called the test runner:\n{p.stdout}{p.stderr}")
        calls = (tmp / "calls").read_text(encoding="utf-8-sig").split()
        reported, stops = [], []
        out = ws / "xunit-al-language.xml"
        for a in ET.parse(out).getroot() if out.exists() else ():
            (stops if a.find(".//test[@method='RunnerStop_NoResult']") is not None else reported).append(
                int(a.get("name").split()[0]))
        env_text = (tmp / "env").read_text(encoding="utf-8-sig") if (tmp / "env").exists() else ""
        aborted = re.findall(r"^ABORTED_al_language=(.*)$", env_text, re.M)
        # pwsh breaks an error message over several lines, with colors and a "|" in front.
        log = re.sub(r"(\x1b\[[0-9;]*m|[\s|])+", " ", p.stdout + p.stderr)
        return p.returncode, log, calls, reported, stops, aborted[-1].strip() if aborted else None


def main():
    if not shutil.which("pwsh"):
        sys.exit("pwsh is not installed: the step cannot be tested")
    script = step_script(WORKFLOW.read_text(encoding="utf-8"), STEP)

    print("no stop")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9))
    check(rc == 0, "the step is green")
    check((reported, stops, aborted) == (list(range(1, 9)), [], ""), "every codeunit once, no runner stop")
    check(calls == ["1..8"], f"one call, no check of the runner: {calls}")

    print("three stops in a row, the runner works")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3, 4, 5))
    check(rc == 0, "the step is green")
    check(reported == [1, 2, 6, 7, 8], f"the codeunits after the stops ran, and the checked one is there once: {reported}")
    check((stops, aborted) == ([3, 4, 5], "3,4,5"), f"three runner stops: {stops} {aborted}")
    check(calls.count("1") == 1, f"one check, with codeunit 1: {calls}")

    print("two stops in a row: no check")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3, 4))
    check((rc, reported, stops) == (0, [1, 2, 5, 6, 7, 8], [3, 4]), f"the run goes on: {rc} {reported} {stops}")
    check("1" not in calls, f"no check: {calls}")

    print("six stops in a row, the runner works")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 10), stoppers=(3, 4, 5, 6, 7, 8))
    check((rc, reported, stops) == (0, [1, 2, 9], [3, 4, 5, 6, 7, 8]), f"the run goes on twice: {rc} {reported} {stops}")
    check(calls.count("1") == 2, f"one check after every third stop: {calls}")

    print("the runner is dead after the first call")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3,), dead_after=1)
    check(rc != 0 and "the test runner is not working" in log, "the step is red and says why")
    check(reported == [1, 2], f"the results of the first call are saved: {reported}")
    check((stops, aborted) == ([3, 4, 5], "3,4,5"), f"the runner stops are saved: {stops} {aborted}")
    check(calls[-1] == "1", f"the last call is the check: {calls}")

    print("the runner is dead from the start")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), dead_after=0)
    check(rc != 0 and "the test runner is not working" in log, "the step is red and says why")
    check((reported, stops, aborted) == ([], [1, 2, 3], "1,2,3"), f"the runner stops are saved: {stops} {aborted}")
    check(calls[-1] == "3", f"nothing reported before, so there is no check: {calls}")

    print("the range filter was not applied")
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3,), stray_call=3, stray=2)
    check(rc != 0 and "range filter was not applied" in log, "the step is red and says why")
    check((reported, stops, aborted) == ([1, 2], [3], "3"), f"results and runner stops are saved: {reported} {stops} {aborted}")

    if FAILURES:
        sys.exit(f"{FAILURES} check(s) failed")
    print("all checks passed")


if __name__ == "__main__":
    main()
