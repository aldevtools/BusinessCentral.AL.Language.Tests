#!/usr/bin/env bash
# Runs the test codeunits of the web-service test apps in a web-service session, on one fresh BC-on-Linux stack.
#
# Why not bc-leg.yml: bc-linux's test runners run every test in a session with a client (TestRunnerHub, or page 130455
# over a websocket), and a test cannot start a web-service session. Here the tests run inside the ODataV4 unbound action
# LTWSTestRunner_RunTests of tests/al-language-webservice-runner, which runs them through Microsoft's test runner
# (codeunit 130450, then 130454): the session of that call has no client (CurrentClientType is ODataV4).
#
# Steps: BC artifacts and images, a fresh stack (keep set from the apps' app.json), AL compiler, symbols, runtime patch,
# compile (the runner app first), publish, one RunTests call per line of WS_TEST_APPS, JUnit out. The same bc-linux scripts as
# bc-test-from-source.yml do each step.
#
# Environment (required): BCL (bc-linux checkout at the commit bc-leg.yml pins), BC_VERSION, BC_ARTIFACT_URL,
#   RUNTIME_VERSION, PREPROCESSOR_SYMBOLS, AL_TOOL_VERSION, WS_TEST_APPS (one line per test app: "<dir> <codeunit filter>",
#   then optionally the id of the test runner codeunit, 130450 when left out,
#   for example "tests/al-language-webservice-probe 97880..97899"; RunTests keeps the codeunits with Subtype = Test.
#   An app may have several lines: it is published once, and each line is a RunTests call of its own, so a call without a
#   result does not cost the readings of the other lines),
#   JUNIT_OUT (file to write).
# Optional: WORK (scratch folder, default ./ws-work), BC_ARTIFACTS_DIR (artifact cache, default $WORK/artifacts),
#   BC_RUNNER_IMAGE, BC_SQL_IMAGE, COMPOSE_PROJECT_NAME, the port variables of bc-linux's docker-compose.yml
#   (BC_ODATA_PORT, BC_DEV_PORT, ...), AL_HOME (HOME for the compiler install), WS_KEEP_UP=1 (leave the stack running).
# The account is bc-linux's default for its throwaway container (BC_SERVER_USERNAME / BC_SERVER_PASSWORD override it).
# A test whose method name ends in _FailsOnPurpose holds a cell that BC fails and that no AL statement can catch (for example
#   a TestPage open, WsSessionTestPages.al): its failure is BC's answer. The JUnit keeps it as a failure; the exit code does not
#   count it. A reader test after it in the same codeunit asserts what the test runner recorded for it, so a cell that stops
#   failing turns the reader red.
# A test whose method name ends in _LeftOut does not run: RunTests switches its suite line off (SqLeftOutFunction.al). The JUnit has no case for it.
# Exit: 0 when every test passed (or failed on purpose), 1 when a test failed or did not report, 2 and up when a step failed
#   (it says which).
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="${WORK:-$PWD/ws-work}"
RUNNER_APP="tests/al-language-webservice-runner"
mkdir -p "$WORK/build" "$WORK/symbols"
BC_ARTIFACTS_DIR="${BC_ARTIFACTS_DIR:-$WORK/artifacts}"
export BC_ARTIFACTS_DIR BC_VERSION BC_COUNTRY=w1 BC_TYPE=sandbox
[ -n "${BC_RUNNER_IMAGE:-}" ] && export BC_RUNNER_IMAGE || unset BC_RUNNER_IMAGE
[ -n "${BC_SQL_IMAGE:-}" ] && export BC_SQL_IMAGE || unset BC_SQL_IMAGE
unset BC_LICENSE_HOST_PATH BC_LICENSE_FILE
T0=$(date +%s)
step() { echo "WS-STEP $1 $2 $(( $(date +%s) - T0 ))s"; }
fail() { step "$1" "$2"; exit "$2"; }

# A listed test app that this commit does not have is left out (the list in ci.yml may name an app of an open pull request).
APPS=""
DIRS=("$RUNNER_APP")
while read -r d f; do
  [ -n "$d" ] || continue
  if [ ! -f "$ROOT/$d/app.json" ]; then echo "skip: $d is not in this commit"; continue; fi
  APPS+="$d $f"$'\n'
  case " ${DIRS[*]} " in *" $d "*) ;; *) DIRS+=("$d") ;; esac
done <<< "$WS_TEST_APPS"

# 1. artifacts (cached; a partial download starts over) and images
if [ ! -f "$BC_ARTIFACTS_DIR/.complete" ]; then
  rm -rf "$BC_ARTIFACTS_DIR"; mkdir -p "$BC_ARTIFACTS_DIR"
  bash "$BCL/scripts/download-artifacts.sh" "$BC_ARTIFACT_URL" "$BC_ARTIFACTS_DIR" > "$WORK/download.log" 2>&1 \
    || { tail -20 "$WORK/download.log"; fail artifacts 2; }
  touch "$BC_ARTIFACTS_DIR/.complete"
fi
( cd "$BCL" && bash scripts/compose-pull.sh ) > "$WORK/pull.log" 2>&1 || { tail -20 "$WORK/pull.log"; fail pull 2; }
step artifacts 0

# 2. keep set, then a fresh stack; it goes down on every exit from here on
KEEP=(--app-json "$BCL/extensions/TestRunnerExtension/app.json")
for d in "${DIRS[@]}"; do KEEP+=(--app-json "$ROOT/$d/app.json"); done
export BC_CLEAR_ALL_APPS=selective
BC_KEEP_APP_IDS=$(python3 "$BCL/scripts/resolve-keep-app-ids.py" "${KEEP[@]}" --artifact-dir "$BC_ARTIFACTS_DIR") || fail keep 3
export BC_KEEP_APP_IDS
down() { [ "${WS_KEEP_UP:-0}" = 1 ] || ( cd "$BCL" && docker compose down -v --remove-orphans > /dev/null 2>&1 ); }
trap down EXIT
( cd "$BCL" && docker compose down -v --remove-orphans > /dev/null 2>&1; docker compose up -d ) > "$WORK/boot.log" 2>&1 \
  || { tail -20 "$WORK/boot.log"; fail boot 3; }
step boot-started 0

# 3. compiler
INSTALL_OUT=$(HOME="${AL_HOME:-$HOME}" bash "$BCL/scripts/install-al-compiler.sh" "$BC_VERSION" "$AL_TOOL_VERSION" 2> "$WORK/al-install.log") \
  || { tail -20 "$WORK/al-install.log"; fail al-install 4; }
eval "$INSTALL_OUT"; export PATH="$AL_BIN_DIR:$PATH"
step al-install 0

# 4. symbols, runtime, compile (in a copy of each app folder, so the checkout stays clean)
SA=(); for d in "${DIRS[@]}"; do SA+=(--app-json "$ROOT/$d/app.json"); done
python3 "$BCL/scripts/stage-symbols.py" "${SA[@]}" --artifact-dir "$BC_ARTIFACTS_DIR" --out-dir "$WORK/symbols" > "$WORK/symbols.log" 2>&1 \
  || { tail -20 "$WORK/symbols.log"; fail symbols 5; }
PP=(); [ -n "$PREPROCESSOR_SYMBOLS" ] && PP=("/define:$PREPROCESSOR_SYMBOLS")
: > "$WORK/compile.log"
for d in "${DIRS[@]}"; do
  src="$WORK/src/$(basename "$d")"; rm -rf "$src"; mkdir -p "$src"; cp -r "$ROOT/$d/." "$src/"
  python3 - "$src/app.json" "$RUNTIME_VERSION" <<'PYEOF'
import sys, json, pathlib
p = pathlib.Path(sys.argv[1]); d = json.loads(p.read_text(encoding="utf-8-sig"))
d["runtime"] = sys.argv[2]; p.write_text(json.dumps(d, indent=2) + "\n")
PYEOF
  mkdir -p "$src/.alpackages"; cp "$WORK"/symbols/*.app "$src/.alpackages/" 2> /dev/null; cp "$WORK"/build/*.app "$src/.alpackages/" 2> /dev/null
  echo ">>> Compiling $d" >> "$WORK/compile.log"
  AL compile "/project:$src" "/packagecachepath:$src/.alpackages" "/out:$WORK/build/$(basename "$d").app" "${PP[@]}" >> "$WORK/compile.log" 2>&1 \
    || { grep -E 'error AL' "$WORK/compile.log" | head -30; fail compile 6; }
done
step compile 0

# 5. healthy, publish (the runner app first)
( cd "$BCL" && ./scripts/wait-for-bc-healthy.sh 30 ) > "$WORK/health.log" 2>&1 || { tail -30 "$WORK/health.log"; fail healthy 7; }
. "$BCL/scripts/publish-app.sh"
DEV="http://localhost:${BC_DEV_PORT:-7049}/BC/dev"
for d in "${DIRS[@]}"; do
  bc_publish_app "$WORK/build/$(basename "$d").app" "$DEV" > "$WORK/publish-$(basename "$d").log" 2>&1 \
    || { head -60 "$WORK/publish-$(basename "$d").log"; fail publish 8; }
done
step publish 0

# 6. one RunTests call per line of WS_TEST_APPS (an ODataV4 unbound action: a web-service session), in the demo company
ODATA="http://localhost:${BC_ODATA_PORT:-7048}/BC/ODataV4"
AUTH="${BC_SERVER_USERNAME:-BCRUNNER}:${BC_SERVER_PASSWORD:-Admin123!}"
curl -s -u "$AUTH" "$ODATA/Company" > "$WORK/companies.json"
CMPQ=$(python3 - "$WORK/companies.json" <<'PYEOF'
import json, sys, urllib.parse
rows = json.load(open(sys.argv[1]))['value']
row = next((r for r in rows if r.get('Evaluation_Company')), rows[0])
print(urllib.parse.quote(row['Name']))
PYEOF
) || { head -c 600 "$WORK/companies.json"; fail company 9; }
n=0
while read -r d filter runner; do
  [ -n "$d" ] || continue
  n=$((n + 1)); out="$WORK/runtests-$n.json"
  body=$(python3 -c 'import json,sys; print(json.dumps({"codeunitFilter": sys.argv[1], "testRunnerId": int(sys.argv[2])}))' "$filter" "${runner:-130450}")
  for i in 1 2 3 4 5 6; do
    curl -s -u "$AUTH" -X POST -H 'Content-Type: application/json' -d "$body" "$ODATA/LTWSTestRunner_RunTests?company=$CMPQ" > "$out"
    grep -q '"value"' "$out" && break
    echo "RunTests for $d $filter, attempt $i: $(head -c 400 "$out")"; sleep 20
  done
  echo "$d $out $filter" >> "$WORK/runtests.list"
done <<< "$APPS"
step runtests 0

# 7. JUnit (classname "Codeunit <id>", as bc-linux writes it) and the result
python3 - "$WORK/runtests.list" "$JUNIT_OUT" <<'PYEOF'
import json, sys, xml.etree.ElementTree as ET
root = ET.Element('testsuites'); failed = 0; on_purpose = 0; total = 0; broken = []
for line in open(sys.argv[1]):
    app, path, codeunits = line.split()
    try:
        tests = json.loads(json.load(open(path))['value'])
    except Exception:
        broken.append(app + ' ' + codeunits); continue
    if not tests:
        broken.append(app + ' ' + codeunits)
    suites = {}
    for t in tests:
        cu = 'Codeunit %s' % t['codeunit']
        s = suites.get(cu)
        if s is None:
            s = suites[cu] = ET.SubElement(root, 'testsuite', name=cu, app=app)
        c = ET.SubElement(s, 'testcase', classname=cu, name=t['method'])
        total += 1
        if t['result'] != 'Success':
            f = ET.SubElement(c, 'failure', message=t['error'][:2000])
            f.set('type', t['result']); f.text = t['error']
            if t['method'].endswith('_FailsOnPurpose'):
                on_purpose += 1
                print('FAILS ON PURPOSE %s %s: %s' % (cu, t['method'], t['error'][:300]))
            else:
                failed += 1
                print('FAIL %s %s %s: %s' % (cu, t['method'], t['result'], t['error'][:300]))
    for s in suites.values():
        cases = s.findall('testcase')
        s.set('tests', str(len(cases))); s.set('failures', str(sum(1 for c in cases if c.find('failure') is not None)))
root.set('tests', str(total)); root.set('failures', str(failed + on_purpose))
ET.ElementTree(root).write(sys.argv[2], encoding='utf-8', xml_declaration=True)
for app in broken:
    print('NO RESULT for %s (see the RunTests answer in the work folder)' % app)
print('web-service tests: %d, failed %d, failed on purpose %d, calls without a result %d' % (total, failed, on_purpose, len(broken)))
sys.exit(1 if failed or broken else 0)
PYEOF
rc=$?
step done "$rc"
exit "$rc"
