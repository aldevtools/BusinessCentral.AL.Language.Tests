#!/usr/bin/env bash
# This run's artifacts of one name, downloaded and unzipped, oldest first.
#
#   run-artifacts.sh NAME DIR [MEMBER]
#
# Each artifact goes to DIR/<created_at>-<id>/, so the folders sort oldest first, and the script prints one folder name
# per line. With MEMBER, only the artifacts that hold that file are kept, and only that file is unzipped (the name
# junit-test-results-<bc version> is shared by every test app of the version). Expired artifacts are left out, and so are
# the artifact ids in SKIP_IDS (space separated; bc-leg.yml: a slim run that does not count).
#
# A download that answers HTTP 404 is skipped only when the artifact itself is gone: the metadata of the artifact
# (gh api .../actions/artifacts/<id>) also answers 404. Then the merge job of another leg deleted it after the listing
# (bc-leg.yml deletes only its own leg's artifacts). A 404 download of an artifact that still exists, a metadata answer
# of 200 or of anything else than 404, and every other download failure exit non-zero. A 5xx, a network error and a 404 of
# an existing artifact are tried five times first, with RUN_ARTIFACTS_WAITS (seconds, default "5 10 20 40") between.
#
# Needs GH_TOKEN, GITHUB_REPOSITORY and GITHUB_RUN_ID (set in every GitHub job); GITHUB_API_URL defaults to github.com.
# Self-test: test-run-artifacts.py.
set -euo pipefail
name=$1 dir=$2 member=${3:-}
api=${GITHUB_API_URL:-https://api.github.com}
mkdir -p "$dir"
list=$(gh api --paginate "repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/artifacts?per_page=100" \
  --jq ".artifacts[] | select(.name == \"$name\" and (.expired | not)) | \"\(.created_at)-\(.id) \(.id)\"" | sort)
while read -r folder id; do
  [ -n "$folder" ] || continue
  case " ${SKIP_IDS:-} " in *" $id "*) continue ;; esac
  d="$dir/$folder"; mkdir -p "$d"
  # curl, not gh api: the HTTP status is needed. -L follows the redirect to the storage; curl does not send the token there.
  # Up to five tries, for a 5xx, a network error (status 000) and a 404 of an artifact that still exists.
  read -r -a waits <<< "${RUN_ARTIFACTS_WAITS:-5 10 20 40}"
  try=0 gone=
  while :; do
    code=$(curl -sS -L -o "$d/a.zip" -w '%{http_code}' -H "Authorization: Bearer $GH_TOKEN" \
      -H 'Accept: application/vnd.github+json' "$api/repos/$GITHUB_REPOSITORY/actions/artifacts/$id/zip") || code=000
    why="download answered HTTP $code"
    case $code in
      200) break ;;
      404)
        # gh api -i puts the status line first; it exits non-zero on 404, so read the line, not the exit code.
        meta=$(gh api -i "repos/$GITHUB_REPOSITORY/actions/artifacts/$id" 2>/dev/null || true)
        mcode=$(printf '%s' "$meta" | sed -n '1s|^HTTP/[0-9.]* \([0-9][0-9]*\).*|\1|p')
        if [ "$mcode" = 404 ]; then gone=1; break; fi
        why="download answered HTTP 404, but the artifact still exists or its metadata answered HTTP ${mcode:-none} (not 404)" ;;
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
