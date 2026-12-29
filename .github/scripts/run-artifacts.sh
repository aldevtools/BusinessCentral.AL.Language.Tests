#!/usr/bin/env bash
# This run's artifacts of one name, downloaded and unzipped, oldest first.
#
#   run-artifacts.sh NAME DIR [MEMBER]
#
# Each artifact goes to DIR/<created_at>-<id>/, so the folders sort oldest first, and the script prints one folder name
# per line. With MEMBER, only the artifacts that hold that file are kept, and only that file is unzipped (the name
# junit-test-results-<bc version> of a merged file is shared by every test app of the version). Expired artifacts are
# left out, and so are the artifact ids in SKIP_IDS (space separated; bc-leg.yml: a slim run that does not count).
#
# EARLIER_NAME (bc-leg.yml): a second name, listed only in a later attempt of the run (GITHUB_RUN_ATTEMPT above 1). A
# leg's shards upload under a name of the leg; the file an earlier attempt merged from them has the shared name.
#
# A download that answers HTTP 404 is skipped only when the artifact itself is gone: the metadata of the artifact
# (.../actions/artifacts/<id>) also answers 404. Then the merge job of another leg deleted it after the listing
# (bc-leg.yml deletes only its own leg's artifacts). A 404 download of an artifact that still exists, a metadata answer
# of 200 or of anything else than 404, and every other download failure exit non-zero. A 5xx, a network error and a 404 of
# an existing artifact are tried five times first, with RUN_ARTIFACTS_WAITS (seconds, default "5 10 20 40") between.
#
# The listing asks the API for each name and follows its pages. A call (listing, download, metadata) that is answered with a rate
# limit (403 or 429 with retry-after, x-ratelimit-remaining: 0 or a rate limit text; any 429) waits and is made again: for
# retry-after or until x-ratelimit-reset, else 60 s doubled each time, plus up to 60 s of chance, because many jobs start
# again at the same moment. At most five such waits per call and max_wait seconds per run of the script. Any other 403
# fails at once.
#
# Needs GH_TOKEN, GITHUB_REPOSITORY and GITHUB_RUN_ID (set in every GitHub job); GITHUB_API_URL defaults to github.com.
# Self-test: test-run-artifacts.py.
set -euo pipefail
name=$1 dir=$2 member=${3:-}
api=${GITHUB_API_URL:-https://api.github.com}
mkdir -p "$dir"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

header() {  # NAME: its value in the last response's header block (-L writes one block per response)
  tr -d '\r' < "$tmp/headers" | awk -v name="$1:" '/^HTTP\//{v=""} tolower($1)==name{sub(/^[^ ]* */, ""); v=$0} END{print v}'
}

# The callers' jobs end after 15 minutes (bc-leg.yml; ci.yml's manifest): 10 minutes of waits, plus up to 1 of chance, leave room.
max_wait=600 waited=0
api_get() {  # URL FILE: the answer's body goes to FILE, its HTTP status to $code (000: no answer)
  local limits=0 wait after reset now
  while :; do
    : > "$tmp/headers"; : > "$2"
    # curl, not gh api: the HTTP status and headers are needed. -L follows a redirect; curl does not send the token there.
    code=$(curl -sS -L -D "$tmp/headers" -o "$2" -w '%{http_code}' -H "Authorization: Bearer $GH_TOKEN" \
      -H 'Accept: application/vnd.github+json' "$1") || code=000
    case $code in 403 | 429) ;; *) return 0 ;; esac
    now=$(date +%s) after=$(header retry-after) reset=$(header x-ratelimit-reset)
    if [[ $after =~ ^[0-9]+$ ]]; then wait=$after
    elif [ "$(header x-ratelimit-remaining)" = 0 ] && [[ $reset =~ ^[0-9]+$ ]]; then wait=$((reset - now))
    elif [ "$code" = 429 ] || grep -qi 'rate limit' "$2"; then wait=$((60 << limits))
    else return 0
    fi
    if [ "$wait" -lt 1 ]; then wait=1; fi
    if [ "$limits" -ge 5 ] || [ $((waited + wait)) -gt "$max_wait" ]; then
      echo "::error title=Artifacts::GitHub API rate limit (HTTP $code, $name): the limit resets at $(date -u -d "@$((now + wait))" +%FT%TZ)," \
        "in $wait s; this run of the script has waited $waited s and waits at most $max_wait s. Re-run the job after that." >&2
      exit 1
    fi
    wait=$((wait + RANDOM % 61)) limits=$((limits + 1))
    echo "GitHub API rate limit (HTTP $code): waiting $wait s, until $(date -u -d "@$((now + wait))" +%FT%TZ)" >&2
    sleep "$wait"; waited=$((waited + wait))
  done
}

names=("$name")
if [ -n "${EARLIER_NAME:-}" ] && [ "${GITHUB_RUN_ATTEMPT:-1}" -gt 1 ]; then names+=("$EARLIER_NAME"); fi
: > "$tmp/list"
for wanted in "${names[@]}"; do
  url="$api/repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/artifacts?name=$(jq -rn --arg n "$wanted" '$n|@uri')&per_page=100"
  while [ -n "$url" ]; do
    api_get "$url" "$tmp/page"
    if [ "$code" != 200 ]; then
      echo "::error title=Artifacts::listing the artifacts named $wanted answered HTTP $code: $(head -c 300 "$tmp/page")" >&2; exit 1
    fi
    jq -r --arg n "$wanted" '.artifacts[] | select(.name == $n and (.expired | not)) | "\(.created_at)-\(.id) \(.id)"' \
      "$tmp/page" >> "$tmp/list"
    url=$(header link | sed -n 's/.*<\([^>]*\)>; rel="next".*/\1/p')
  done
done
list=$(sort "$tmp/list")
while read -r folder id; do
  [ -n "$folder" ] || continue
  case " ${SKIP_IDS:-} " in *" $id "*) continue ;; esac
  d="$dir/$folder"; mkdir -p "$d"
  # Up to five tries, for a 5xx, a network error (status 000) and a 404 of an artifact that still exists.
  read -r -a waits <<< "${RUN_ARTIFACTS_WAITS:-5 10 20 40}"
  try=0 gone=
  while :; do
    api_get "$api/repos/$GITHUB_REPOSITORY/actions/artifacts/$id/zip" "$d/a.zip"
    why="download answered HTTP $code"
    case $code in
      200) break ;;
      404)
        api_get "$api/repos/$GITHUB_REPOSITORY/actions/artifacts/$id" "$tmp/meta"
        mcode=$code
        if [ "$mcode" = 404 ]; then gone=1; break; fi
        why="download answered HTTP 404, but the artifact still exists or its metadata answered HTTP ${mcode:-none} (not 404)"
        if [ "$mcode" = 403 ]; then try=${#waits[@]}; fi ;;  # refused, and not for a rate limit: no further try
      000 | 5??) ;;
      *) try=${#waits[@]} ;;  # any other status: no further try
    esac
    if [ "$try" -ge "${#waits[@]}" ]; then echo "::error title=Artifacts::artifact $id ($name): $why" >&2; exit 1; fi
    echo "artifact $id: $why; next try in ${waits[$try]} s" >&2
    sleep "${waits[$try]}"; try=$((try + 1))
  done
  if [ -n "$gone" ]; then
    echo "artifact $id: HTTP 404 and the artifact is gone, deleted after the listing by another leg; skipped" >&2
    rm -rf "$d"; continue
  fi
  rc=0
  if [ -n "$member" ]; then unzip -o -q "$d/a.zip" "$member" -d "$d" 2>/dev/null || rc=$?
  else unzip -o -q "$d/a.zip" -d "$d" || rc=$?; fi
  rm -f "$d/a.zip"
  if [ -n "$member" ] && [ "$rc" = 11 ]; then rm -rf "$d"; continue; fi  # 11: no such file in the zip, another leg's
  if [ "$rc" != 0 ]; then echo "::error title=Artifacts::artifact $id ($name): unzip exited $rc" >&2; exit 1; fi
  echo "$folder"
done <<< "$list"
