#!/usr/bin/env python3
"""Fail when the corpus shards of the Windows nightly no longer fit the test files.

    check-shards.py --app tests/al-language --shards JSON

JSON is what `ci-shards.py ranges` prints for .github/nightly-windows/shards.json: the ranges the shard jobs get. The gate job
of nightly-windows.yml runs this before any Windows job starts, and test-nightly-windows-run.py runs it on every pull request.
Exit 1, with one ::error:: line per problem, when

  * the file names no borders for the app (the whole corpus would run in one job);
  * an id is in no shard or in two (borders that are not in ascending order);
  * a shard has no test codeunit;
  * a border lies between two neighbour test codeunits of one file, which may depend on each other (ci-shards.py, joined()).

Only the files next to a border are parsed: ci-shards.py test_files() reads every object of tests/ and needs over a minute.
"""
import argparse
import importlib.util
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SHARDS_FILE = '.github/nightly-windows/shards.json'
CODEUNIT = re.compile(r'\bcodeunit\s+(\d+)\b', re.I)


def _ci_shards():
    spec = importlib.util.spec_from_file_location('ci_shards', os.path.join(HERE, '..', 'scripts', 'ci-shards.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


CS = _ci_shards()
PARSE = CS._select_tests().parse_al


class TestFiles:
    """The test codeunits of an app. `ids` holds every id that follows the word codeunit in a file, also in a comment or a
    variable; file_of() parses the files that name the id and says which one declares it as a test codeunit, if any."""

    def __init__(self, app):
        self.naming, self.parsed = {}, {}
        for folder, _, names in os.walk(app):
            for name in sorted(names):
                if name.endswith('.al'):
                    path = os.path.join(folder, name)
                    for i in {int(x) for x in CODEUNIT.findall(self.text(path))}:
                        self.naming.setdefault(i, []).append(path)
        self.ids = sorted(self.naming)

    @staticmethod
    def text(path):
        with open(path, encoding='utf-8-sig', errors='replace') as f:
            return f.read()

    def file_of(self, i):
        for path in self.naming[i]:
            if path not in self.parsed:
                self.parsed[path] = {int(o.id) for o in PARSE(path, self.text(path))
                                     if o.kind == 'codeunit' and o.id and getattr(o, 'subtype', None) == 'test'}
            if i in self.parsed[path]:
                return path
        return None

    def first(self, ids):
        """{id: file} of the first test codeunit of ids, or {}."""
        return next(({i: self.file_of(i)} for i in ids if self.file_of(i)), {})


def problems(shards, files):
    """What is wrong with the shards ([{"i", "n", "range": "a..b"}]), as a list of sentences."""
    spans = [CS.spans(s['range'])[0] for s in shards]
    if len(spans) < 2:
        return ['it names no borders for this app, so the whole corpus would run in one job']
    # Every id in one shard: the ranges follow each other from 0 to the last id, and none of them runs backwards.
    starts, ends = [lo for lo, _ in spans], [hi for _, hi in spans]
    if starts != [0] + [hi + 1 for hi in ends[:-1]] or ends[-1] != CS.TOP or any(lo > hi for lo, hi in spans):
        return ['the borders are not in ascending order, so an id is in no shard or in two: ' + ', '.join(s['range'] for s in shards)]
    out = []
    for s, (lo, hi) in zip(shards, spans):
        above = files.first(i for i in files.ids if lo <= i <= hi)
        if not above:
            out.append(f'shard {s["n"]} ({s["range"]}) has no test codeunit')
            continue
        near = {**files.first(i for i in reversed(files.ids) if i < lo), **above}
        if not CS.boundary_ok(lo, near):
            out.append(f'border {lo} splits {near[max(near)]}: its test codeunits {min(near)} and {max(near)} are neighbours and '
                       'belong in one shard. Move the border to the first test codeunit of a file')
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--app', required=True)
    ap.add_argument('--shards', required=True, help='the output of ci-shards.py ranges')
    a = ap.parse_args()
    found = problems(json.loads(a.shards), TestFiles(a.app))
    for p in found:
        print(f'::error file={SHARDS_FILE}::{SHARDS_FILE} does not fit the test files of {a.app}: {p}.')
    return 1 if found else 0


if __name__ == '__main__':
    sys.exit(main())
