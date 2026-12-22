#!/usr/bin/env python3
"""Merge the part artifacts of one nightly-windows.yml run into the files of the one result artifact.

    merge-nightly-results.py --parts DIR --out DIR

DIR/<part artifact name>/ (nightly-windows-part-corpus-shardN-bc<ver>-<run>, nightly-windows-part-isolation-bc<ver>-<run>) holds what one job of the run uploaded: a corpus shard job uploads
xunit-al-language-shardN.xml (and, shard 1 only, xunit-al-language-onprem-shardN.xml), environment.json and
license-information.txt; the isolation probe job uploads its xunit-*.xml and test-results/**.

The output keeps the file names the tools read (xunit-al-language.xml, xunit-al-language-onprem.xml,
xunit-isolation-function.xml, xunit-isolation-codeunit.xml, environment.json, test-results/): the XUnit <assembly>
elements of all shards of one suite go into one <assemblies> file, in shard order. environment.json and
license-information.txt come from the first shard.
"""
import argparse
import glob
import os
import re
import shutil
import sys
import xml.etree.ElementTree as ET

SUITES = ('al-language', 'al-language-onprem')


def shard_no(path):
    return int(re.search(r'-shard(\d+)\.xml$', path).group(1))


def merge_suite(parts, out, suite):
    files = sorted(glob.glob(os.path.join(parts, '*', 'xunit-%s-shard*.xml' % suite)), key=shard_no)
    if not files:
        return 0
    root = ET.parse(files[0]).getroot()
    for f in files[1:]:
        root.extend(list(ET.parse(f).getroot()))
    ET.ElementTree(root).write(os.path.join(out, 'xunit-%s.xml' % suite), encoding='utf-8', xml_declaration=True)
    return len(files)


def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument('--parts', required=True)
    ap.add_argument('--out', required=True)
    a = ap.parse_args(argv)
    os.makedirs(a.out, exist_ok=True)
    for suite in SUITES:
        print('%s: %d shard file(s) merged' % (suite, merge_suite(a.parts, a.out, suite)))
    # everything that is not a shard file keeps its name (isolation probe job, environment.json, license)
    first_shard = glob.glob(os.path.join(a.parts, '*-corpus-shard1-*'))
    for part in sorted(glob.glob(os.path.join(a.parts, '*'))):
        for src in glob.glob(os.path.join(part, '**', '*'), recursive=True):
            rel = os.path.relpath(src, part)
            if os.path.isdir(src) or re.search(r'-shard\d+\.xml$', rel):
                continue
            if os.path.basename(rel) in ('environment.json', 'license-information.txt') and part not in first_shard:
                continue
            dst = os.path.join(a.out, rel)
            if os.path.exists(dst):
                print('::error::%s of %s is already there from another part' % (rel, os.path.basename(part)))
                return 1
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(src, dst)
    return 0


if __name__ == '__main__':
    sys.exit(main())
