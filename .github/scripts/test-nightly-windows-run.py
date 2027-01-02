#!/usr/bin/env python3
"""Self-test for the steps "Run the corpus" and "Plan the corpus shards" of nightly-windows.yml. No network, no BC, no Windows;
needs pwsh.

The run step's own script is read from the workflow file and run with a fake BcContainerHelper module and a fake
codeunit-coverage.py, so the loop that is tested is the loop the nightly runs. What it holds:
  * three codeunits in a row without a result do not end the run while the test runner still works;
  * a test runner that reports nothing any more ends the run;
  * the results so far and the list of runner stops are saved also when an error ends the run;
  * the extra run of a codeunit that checks the test runner is not merged a second time;
  * the results of every finished call are on disk when the job is cut off during the next call (time limit);
  * an error in the first app does not keep the second app from running, and the step still ends red;
  * no call loads the test codeunits of the corpus app before it sets its range;
  * a call holds the codeunits of one test runner: those of the plan first, then the others under 130450, as on the Linux legs.
The step "Plan the test runners" runs with the real test-runners.py and a small classifier in the place of bc-linux's.
The plan step runs with the real scripts over a small app: shard borders that do not fit its test files fail the step. The real
.github/nightly-windows/shards.json must fit the real test files (.github/nightly-windows/check-shards.py).
"""
import contextlib
import importlib.util
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import traceback
import xml.etree.ElementTree as ET
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

sys.dont_write_bytecode = True

ROOT = Path(__file__).resolve().parent.parent.parent
WORKFLOW = ROOT / ".github/workflows/nightly-windows.yml"
STEP = "Run the corpus"
PLAN_STEP = "Plan the corpus shards"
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
        $testRunnerCodeunitId, $XUnitResultFileName, $AzureDevOps, $GitHubActions, [switch]$detailed, [switch]$returnTrueIfAllPassed)
  $script:calls++
  "$testCodeunitRange" | Out-File $env:FAKE_CALLS -Append -Encoding utf8
  "$extensionId" | Out-File "$env:FAKE_CALLS.ext" -Append -Encoding utf8
  "$testRunnerCodeunitId" | Out-File "$env:FAKE_CALLS.runner" -Append -Encoding utf8
  if ($script:calls -eq $plan.kill_call) { [Environment]::Exit(9) }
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


ONPREM = []  # what al-language-onprem reported in the last run()
RUNNERS = []  # the test runner of every call of the last run()


def check(cond, label):
    global FAILURES
    print(f"  {'ok  ' if cond else 'FAIL'} {label}")
    if not cond:
        FAILURES += 1


def step_script(text, name):
    """The `run: |` block of the step, without its indentation."""
    lines = text.splitlines()
    starts = [i for i, l in enumerate(lines) if l in (f"      - name: {name}", f"        name: {name}")]
    if len(starts) != 1:
        sys.exit(f"{WORKFLOW.name}: {len(starts)} steps named {name!r}, expected 1")
    i = lines.index("        run: |", starts[0]) + 1
    body = []
    while i < len(lines) and (not lines[i].strip() or lines[i].startswith(" " * 10)):
        body.append(lines[i][10:])
        i += 1
    return "\n".join(body)


def run(script, tests, stoppers=(), dead_after=-1, stray_call=0, stray=0, kill_call=0, shard="2", own=()):
    """Runs the step. Returns (exit code, log, range filter of every call, reported ids, runner stop ids, ABORTED value).
    `own`: the codeunits the plan gives the runner 97957."""
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        ws = tmp / "ws"
        for app in ("al-language", "al-language-onprem", "al-language-support"):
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
                                                   "stray_call": stray_call, "stray": stray, "kill_call": kill_call}))
        (tmp / "test-runners.json").write_text(json.dumps({"tests/al-language": {"runner": 97957, "codeunits": list(own)},
                                                           "tests/al-language-onprem": {"runner": 97957, "codeunits": []}}))
        # As GitHub runs a `shell: pwsh` step. The fake module goes first on the module path in the script itself: pwsh puts the
        # user's own modules before the value it inherits, and a real BcContainerHelper may be installed there.
        (tmp / "step.ps1").write_text(f"$env:PSModulePath = '{tmp / 'modules'}{os.pathsep}' + $env:PSModulePath\n"
                                      "$ErrorActionPreference = 'stop'\n" + script +
                                      "\nif ((Test-Path -LiteralPath variable:\\LASTEXITCODE)) { exit $LASTEXITCODE }\n")
        env = dict(os.environ, GITHUB_WORKSPACE=str(ws), RUNNER_TEMP=str(tmp), GITHUB_ENV=str(tmp / "env"),
                   PATH=f"{tmp / 'bin'}{os.pathsep}{os.environ['PATH']}",
                   CONTAINER_NAME="c", BCCH_VERSION="fake", CULTURE="en-US", TIMEZONE="UTC",
                   SHARD_I=shard, SHARD_RANGE="1..100",  # shard 2: al-language only
                   FAKE_PLAN=str(tmp / "plan.json"), FAKE_CALLS=str(tmp / "calls"))
        p = subprocess.run(["pwsh", "-NoProfile", "-NonInteractive", "-Command", f". '{tmp / 'step.ps1'}'"],
                           env=env, cwd=ws, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
        if not (tmp / "calls").exists():
            sys.exit(f"the step never called the test runner:\n{p.stdout}{p.stderr}")
        calls = (tmp / "calls").read_text(encoding="utf-8-sig").split()
        extensions = set((tmp / "calls.ext").read_text(encoding="utf-8-sig").split())
        check(extensions == {"al-language-support"}, f"every call names the app without test codeunits: {extensions}")
        runners = tmp / "calls.runner"
        RUNNERS[:] = runners.read_text(encoding="utf-8-sig").split() if runners.exists() else []
        onprem = ws / "xunit-al-language-onprem.xml"
        ONPREM[:] = [int(a.get("name").split()[0]) for a in ET.parse(onprem).getroot()] if onprem.exists() else []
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


def plan(script, borders, app="tests/al-language"):
    """Runs the plan step for BC 28 over an app of three files (test codeunits 50000, 50010 with 50011, 50020). Returns
    (exit code, log, ranges of the job output)."""
    test_cu = "codeunit %d \"T%d\"\n{\n    Subtype = Test;\n\n    [Test]\n    procedure P()\n    begin\n    end;\n}\n"
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        shutil.copytree(ROOT / ".github/scripts", tmp / ".github/scripts", ignore=shutil.ignore_patterns("__pycache__"))
        shutil.copytree(ROOT / ".github/nightly-windows", tmp / ".github/nightly-windows")
        (tmp / ".github/nightly-windows/shards.json").write_text(json.dumps({"apps": {app: {"28": borders}}}))
        src = tmp / "tests/al-language"
        src.mkdir(parents=True)
        (src / "One.al").write_text(test_cu % (50000, 50000))
        (src / "Two.al").write_text(test_cu % (50010, 50010) + test_cu % (50011, 50011))
        # 50015 is no test codeunit and 50030 is only named: neither may count.
        (src / "Three.al").write_text(test_cu % (50020, 50020) + "codeunit 50015 Helper\n{\n    // not codeunit 50030\n}\n")
        p = subprocess.run(["bash", "-c", script], cwd=tmp, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300,
                           env=dict(os.environ, BC_VERSION="28.4", GITHUB_OUTPUT=str(tmp / "output")))
        out = (tmp / "output").read_text() if (tmp / "output").exists() else ""
        shards = re.findall(r"^shards=(.*)$", out, re.M)
        return p.returncode, p.stdout + p.stderr, [s["range"] for s in json.loads(shards[0])] if shards else None


FAKE_CLASSIFIER = """import json, sys
args = sys.argv[1:]
assert args[1:] == ['--api-page-source', 'tests/al-language-support', '--define', DEFINE, '--format', 'json'], args
print(json.dumps({'hub': [] if 'empty' in args[0] else [50000, 50020], 'websocket': [50010], 'unmatched': []}))
"""


def runner_plan(script, version, pins=("a" * 40, "a" * 40), app="tests/al-language"):
    """Runs the steps that pin bc-linux and plan the test runners. Returns (exit code, log, commit, plan)."""
    with tempfile.TemporaryDirectory() as tmp:
        tmp = Path(tmp)
        (tmp / ".github/workflows").mkdir(parents=True)
        (tmp / ".github/workflows/bc-leg.yml").write_text("".join(f'      bc_linux_ref:           "{p}"\n' for p in pins))
        shutil.copytree(ROOT / ".github/nightly-windows", tmp / ".github/nightly-windows")
        (tmp / ".bc-linux/scripts").mkdir(parents=True)
        define = ",".join(f"BC{v}PLUS" for v in (27, 28, 29) if v <= int(version.split(".")[0]))
        (tmp / ".bc-linux/scripts/classify-handler-codeunits.py").write_text(FAKE_CLASSIFIER.replace("DEFINE", repr(define)))
        (tmp / "step.ps1").write_text(f"function python {{ & '{sys.executable}' @args }}\n$ErrorActionPreference = 'stop'\n" +
                                      "\n".join(script).replace("tests/al-language'", app + "'") + "\nexit $LASTEXITCODE\n")
        p = subprocess.run(["pwsh", "-NoProfile", "-NonInteractive", "-File", str(tmp / "step.ps1")], cwd=tmp, stdin=subprocess.DEVNULL,
                           env=dict(os.environ, BC_VERSION=version, RUNNER_TEMP=str(tmp), GITHUB_OUTPUT=str(tmp / "output")),
                           capture_output=True, text=True, timeout=300)
        out = (tmp / "output").read_text(encoding="utf-8-sig") if (tmp / "output").exists() else ""
        plan_file = tmp / "test-runners.json"
        return p.returncode, p.stdout + p.stderr, out.strip(), json.loads(plan_file.read_text()) if plan_file.exists() else None


def runner_app():
    """The small app of the nightly: no object of the corpus has its ids, and the plan names its dispatcher."""
    app = ROOT / ".github/nightly-windows/test-runners"
    objects = dict(re.findall(r'(?m)^codeunit (\d+) "([^"]+)"', "\n".join(f.read_text() for f in sorted(app.rglob("*.al")))))
    check(sorted(objects) == ["97957", "97958"], f"two codeunits: {objects}")
    p = subprocess.run(["git", "grep", "-nE", r"^\s*codeunit\s+(97957|97958)\b", "--", "tests"], cwd=ROOT, capture_output=True, text=True)
    check(not p.stdout, f"the corpus uses neither id: {p.stdout}")


SECTIONS = []  # independent of each other; main() runs them side by side and prints them in this order


def section(f):
    SECTIONS.append(f)
    return f


def corpus_step():
    return step_script(WORKFLOW.read_text(encoding="utf-8"), STEP)


@section
def no_stop():
    print("no stop")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9))
    check(rc == 0, "the step is green")
    check((reported, stops, aborted) == (list(range(1, 9)), [], ""), "every codeunit once, no runner stop")
    check(calls == ["1..8"], f"one call, no check of the runner: {calls}")


@section
def three_stops_in_a_row_the_runner_works():
    print("three stops in a row, the runner works")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3, 4, 5))
    check(rc == 0, "the step is green")
    check(reported == [1, 2, 6, 7, 8], f"the codeunits after the stops ran, and the checked one is there once: {reported}")
    check((stops, aborted) == ([3, 4, 5], "3,4,5"), f"three runner stops: {stops} {aborted}")
    check(calls.count("1") == 1, f"one check, with codeunit 1: {calls}")


@section
def two_stops_in_a_row_no_check():
    print("two stops in a row: no check")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3, 4))
    check((rc, reported, stops) == (0, [1, 2, 5, 6, 7, 8], [3, 4]), f"the run goes on: {rc} {reported} {stops}")
    check("1" not in calls, f"no check: {calls}")


@section
def six_stops_in_a_row_the_runner_works():
    print("six stops in a row, the runner works")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 10), stoppers=(3, 4, 5, 6, 7, 8))
    check((rc, reported, stops) == (0, [1, 2, 9], [3, 4, 5, 6, 7, 8]), f"the run goes on twice: {rc} {reported} {stops}")
    check(calls.count("1") == 2, f"one check after every third stop: {calls}")


@section
def the_runner_is_dead_after_the_first_call():
    print("the runner is dead after the first call")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3,), dead_after=1)
    check(rc != 0 and "the test runner is not working" in log, "the step is red and says why")
    check(reported == [1, 2], f"the results of the first call are saved: {reported}")
    check((stops, aborted) == ([3, 4, 5], "3,4,5"), f"the runner stops are saved: {stops} {aborted}")
    check(calls[-1] == "1", f"the last call is the check: {calls}")


@section
def the_runner_is_dead_from_the_start():
    print("the runner is dead from the start")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), dead_after=0)
    check(rc != 0 and "the test runner is not working" in log, "the step is red and says why")
    check((reported, stops, aborted) == ([], [1, 2, 3], "1,2,3"), f"the runner stops are saved: {stops} {aborted}")
    check(calls[-1] == "3", f"nothing reported before, so there is no check: {calls}")


@section
def the_range_filter_was_not_applied():
    print("the range filter was not applied")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3,), stray_call=3, stray=2)
    check(rc != 0 and "range filter was not applied" in log, "the step is red and says why")
    check((reported, stops, aborted) == ([1, 2], [3], "3"), f"results and runner stops are saved: {reported} {stops} {aborted}")


@section
def the_job_is_cut_off_during_a_call():
    print("the job is cut off during a call")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(3,), kill_call=2)
    check(rc != 0 and reported == [1, 2], f"the results of the call before are on disk: {rc} {reported}")


@section
def the_first_app_ends_with_an_error_in_the_shard_that_runs_both_apps():
    print("the first app ends with an error, in the shard that runs both apps")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stray_call=1, stray=50, shard="1")
    check(ONPREM == list(range(1, 9)), f"the second app ran: {ONPREM}")
    check(rc != 0 and "range filter was not applied" in log, f"the step is red and says why: {rc}")


@section
def two_test_runners():
    print("two test runners")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), own=(2, 3, 6, 77))
    check((rc, sorted(reported)) == (0, list(range(1, 9))), f"every codeunit once: {rc} {reported}")
    check(list(zip(RUNNERS, calls)) == [("97957", "2..3|6"), ("130450", "1|4..5|7..8")],
          f"the codeunits of the plan first, then the others under 130450: {list(zip(RUNNERS, calls))}")


@section
def two_test_runners_three_stops_in_a_row_across_the_change_of_the_runner():
    print("two test runners, three stops in a row across the change of the runner")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9), stoppers=(6, 1, 4), own=(2, 3, 6))
    check((rc, sorted(reported), stops) == (0, [2, 3, 5, 7, 8], [6, 1, 4]), f"the run goes on: {rc} {reported} {stops}")
    check(("97957", "2") in zip(RUNNERS, calls), f"the check uses the runner codeunit 2 reported under: {list(zip(RUNNERS, calls))}")


@section
def no_codeunit_in_the_plan():
    print("no codeunit in the plan")
    script = corpus_step()
    rc, log, calls, reported, stops, aborted = run(script, range(1, 9))
    check(RUNNERS == ["130450"], f"everything under 130450: {RUNNERS}")


@section
def the_plan_of_the_test_runners():
    print("the plan of the test runners")
    text = WORKFLOW.read_text(encoding="utf-8")
    steps = [step_script(text, "Read the bc-linux commit of the Linux legs"), step_script(text, "Plan the test runners")]
    for version, own in (("27.5", []), ("28.4", [50000, 50020]), ("29.0", [50000, 50020])):
        rc, log, commit, got = runner_plan(steps, version)
        check((rc, commit) == (0, "ref=" + "a" * 40), f"BC {version}: green, the commit of bc-leg.yml: {rc} {commit} {log.strip()[-300:]}")
        check(got == {a: {"runner": 97957, "codeunits": own} for a in ("tests/al-language", "tests/al-language-onprem")}, f"BC {version}: {got}")


@section
def the_plan_of_the_test_runners_red():
    print("the plan of the test runners: red")
    text = WORKFLOW.read_text(encoding="utf-8")
    steps = [step_script(text, "Read the bc-linux commit of the Linux legs"), step_script(text, "Plan the test runners")]
    for pins in ((), ("a" * 40, "b" * 40)):
        rc, log, commit, got = runner_plan(steps[:1], "28.4", pins)
        check(rc != 0 and not commit and "bc_linux_ref" in log, f"{len(set(pins))} commits in bc-leg.yml: red: {rc} {commit}")
    rc, log, commit, got = runner_plan(steps, "28.4", app="tests/empty")
    check(rc != 0 and got is None and "tests/empty" in log, f"no codeunit for the platform's runner: red: {rc} {got} {log.strip()[-200:]}")
    runner_app()


@section
def the_plan_of_the_shards():
    print("the plan of the shards")
    script = step_script(WORKFLOW.read_text(encoding="utf-8"), PLAN_STEP)
    rc, log, ranges = plan(script, [50000, 50010, 50020])
    check(rc == 0 and ranges == ["0..50009", "50010..50019", "50020..2147483647"], f"borders that fit: green, every id in a shard: {rc} {ranges} {log}")
    for borders, app, reason in (
            ([50000, 50011], "tests/al-language", "border 50011 splits tests/al-language/Two.al: its test codeunits 50010 and 50011"),
            ([50000, 50020, 50010], "tests/al-language", "the borders are not in ascending order"),
            ([50000, 50012, 50020], "tests/al-language", "shard 2 of 3 (50012..50019) has no test codeunit"),
            ([50000, 50010, 50030], "tests/al-language", "shard 3 of 3 (50030..2147483647) has no test codeunit"),
            ([50000, 50010], "tests/other", "names no borders for this app")):
        rc, log, ranges = plan(script, borders, app)
        check(rc != 0 and ranges is None and "::error " in log and reason in log, f"{app} {borders}: red, no shards, and it says why: {rc} {log.strip()}")


@section
def the_real_shards_of_the_nightly():
    print("the real shards of the nightly")
    spec = importlib.util.spec_from_file_location("check_shards", ROOT / ".github/nightly-windows/check-shards.py")
    cs = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(cs)
    files = cs.TestFiles(os.path.relpath(ROOT / "tests/al-language"))
    conf = json.loads((ROOT / ".github/nightly-windows/shards.json").read_text())
    for major in ("27", "28", "29"):
        spans = cs.CS.app_spans(conf, "tests/al-language", major)
        bad = cs.problems([{"n": i + 1, "range": cs.CS.fmt([s])} for i, s in enumerate(spans)], files)
        check(not bad, f"BC {major}: {len(spans)} shards fit the test files: {bad}")


@section
def container_apps():
    """The app set of the container: the Linux legs' set has no Tests-TestLibraries (ci.yml, job test-testlibraries)."""
    print("the apps of the container")
    text = (ROOT / ".github/actions/nightly-windows-container/action.yml").read_text(encoding="utf-8")
    check(re.search(r"(?m)^\s*includeTestFrameworkOnly\s*=\s*\$true", text) and
          not re.search(r"(?m)^\s*includeTestLibrariesOnly\s*=", text), "New-BcContainer installs the test framework only")
    # GetUrl prints both: 461 texts of run 51766101411 differed from the Linux legs only in these two settings.
    check(re.search(r"(?m)^\s*multitenant\s*=\s*\$false", text), "the container has one tenant")
    check(re.search(r"(?m)^\s*additionalParameters\s*=.*'--env customNavSettings=DefaultClient=Windows'", text), "DefaultClient is Windows")
    m = re.search(r"(?m)^  - name: Install the System Application Test Library\n    shell: pwsh\n    run: \|\n((?:(?:      .*)?\n)+)", text)
    check(m, "one step installs the System Application Test Library")
    if not m:
        return
    # A stand-in for a container: `apps` are installed before the step runs.
    fake = """function Invoke-ScriptInBcContainer { 'C:\\Applications\\x\\Microsoft_System Application Test Library.app' }
function Publish-BcContainerApp { param($containerName, $appFile, $scope, [switch]$skipVerification, [switch]$sync, [switch]$install)
  if ($install) { $script:apps += [IO.Path]::GetFileNameWithoutExtension(($appFile -split '\\\\')[-1]) -replace '^Microsoft_' } }
function Get-BcContainerAppInfo { param($containerName, [switch]$tenantSpecificProperties)
  $script:apps | ForEach-Object { [pscustomobject]@{ Name = $_; IsInstalled = $tenantSpecificProperties.IsPresent } } }
function Import-Module { }
"""
    for apps, ok in (("'Test Runner'", True), ("'Test Runner', 'Tests-TestLibraries'", False)):
        with tempfile.TemporaryDirectory() as d:
            step = Path(d) / "step.ps1"
            step.write_text(f"$apps = @({apps})\n{fake}" + re.sub(r"(?m)^      ", "", m.group(1)))
            p = subprocess.run(["pwsh", "-NoProfile", "-NonInteractive", "-Command", f". '{step}'"], stdin=subprocess.DEVNULL,
                               env=dict(os.environ, CONTAINER_NAME="c"), capture_output=True, text=True, timeout=300)
        log = p.stdout + p.stderr
        check((p.returncode == 0) == ok, f"installed before: {apps}: the step is {'green' if ok else 'red'}: {log.strip()[-300:]}")


def run_section(index):
    """In a worker process: what the section printed, and how many of its checks failed."""
    global FAILURES
    FAILURES = 0
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        try:
            SECTIONS[index]()
        except (Exception, SystemExit):
            check(False, f"the section ran to its end:\n{traceback.format_exc()}")
    return out.getvalue(), FAILURES


def main():
    if not shutil.which("pwsh"):
        sys.exit("pwsh is not installed: the step cannot be tested")
    failures = 0
    # A section spends its time waiting for PowerShell, and PowerShell takes most of a second to start.
    with ProcessPoolExecutor(max_workers=8) as pool:
        for output, failed in pool.map(run_section, range(len(SECTIONS))):
            print(output, end="", flush=True)
            failures += failed
    if failures:
        sys.exit(f"{failures} check(s) failed")
    print("all checks passed")


if __name__ == "__main__":
    main()
