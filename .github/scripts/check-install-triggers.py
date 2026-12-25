#!/usr/bin/env python3
"""Fail the build when a codeunit with Subtype = Install or Upgrade, or a subscriber of an install or upgrade event, is added to the
corpus apps.

Why: an install or upgrade trigger runs when the app is published. One that raises (a per-company table written from OnInstallAppPerDatabase: "You must choose a
company before you can access the ... table.") makes the publish fail, and then the app does not install on ANY BC version: the whole matrix is red before a single test
runs. A probe must never live in an install trigger; read the effect from a test instead. The codeunits below are the install and upgrade codeunits that exist; a new one
needs a conscious change of this list, after the batch was published to a local container that starts from an empty database.

Keys: "<app folder> codeunit <id>". The app folder is the nearest folder above the file that holds an app.json. A key names the object, not the file, so moving or
renaming a file inside its app does not change it. A new install codeunit in a file that already holds an allowed one still needs its own line. Subscribers are keyed the same way,
in ALLOWED_SUBSCRIBERS.
"""
import re
import sys
from pathlib import Path

ALLOWED = {
    # Neutral installed-task lifecycle: valid target, only not-ready or 2099-dated tasks; guarded observation insert.
    'tests/al-language-onprem-dotnet codeunit 99468',
    # Read-only install probes; failures captured in TryFunction, only guarded Insert(false) outside.
    'tests/al-language-onprem-dotnet codeunit 99465',
    # corpus issue 1614: makes six number sequences only when NumberSequence.Exists says they are missing; no table
    # writes. (SeqNextHubFunction.al) Named exception, approved by the owner on 2026-11-29: a sequence that exists before
    # the test runner's Function isolation starts can only come from install code; made in OnRun, a test rollback on
    # BC 28.5 sometimes removed it. Any further install codeunit needs its own owner decision. It also sets four isolated
    # storage keys with IsolatedStorage.Set (al-runner issue 9815, IsolatedStorageHubChain30.al). It writes to no corpus
    # table, but BC keeps isolated storage in a table of its own, so these four calls are database writes. The four
    # isolated storage writes are a named exception too, approved by Stefan on 2026-12-04, for this codeunit only. Every
    # other install code still needs his decision.
    'tests/al-language codeunit 73339',  # "LT SQH Install"
    # Issue 8954: local DotNet builders only in a write-free TryFunction; observation uses Get/Insert/Modify(false).
    'tests/al-language-onprem-dotnet codeunit 99452',
    # Workbook pipeline in a TryFunction: temporary Excel rows only, no persistent writes inside it;
    # both source-file paths are cleaned by SaveToStream(true); errors become observation rows.
    # First empty-database publish is the disposable native BC CI batch, not a customer environment.
    'tests/al-language-onprem-dotnet codeunit 99462',
    # al-runner issue 8071: filter group 1 across install sessions; each install code logs what it sees and writes only `if Insert() then;` into
    # DataPerCompany = false tables (rows and log), and one DataPerCompany = true table (98485) from OnInstallAppPerCompany, where a company is set;
    # FilterGroup, SetFilter, SetRange and Count do not raise. (G1sXaInstall.al, G1sXbInstall.al,
    # G1sInstallSessionTests.al)
    'tests/al-language-xapp-a codeunit 98472',  # "LT G1S XA Install"
    'tests/al-language-xapp-b codeunit 98475',  # "LT G1S XB Install"
    # al-runner issue 9817: "LT G1S Main Install" also calls "LT NRS Facts".StoreAll('company') (NavAppResourceListJson.al): NavApp resource
    # reads in TryFunctions that write nothing, the only write is `if Insert() then;` into the DataPerCompany = false table 78030.
    'tests/al-language codeunit 98482',  # "LT G1S Main Install"
    # ADR-046 amendment 10 (al-runner): a group 1 filter set again in the second company of an install session; install code writes only
    # `if Insert() then;` into DataPerCompany = false log and item tables; FilterGroup, SetFilter, GetFilters and Count do not raise.
    # (G1sSecondSetInstall.al)
    'tests/al-language codeunit 72654',  # "LT G2 Install"
    # al-runner issue 7348: writes inside TryFunctions whose result is used, in install code, with DisableWriteInsideTryFunctions=false. Only the
    # CI job "BC TryWrites" publishes this app. Every write outside the TryFunctions is `if Insert() then;` or `if Modify() then;` into DataPerCompany =
    # false tables, and each TryFunction call is used by `Log(..)`, so nothing the install code does can fail the publish. (TryWriteInstall.al)
    'tests/al-language-trywrite-allowed codeunit 81703',  # "LT TW Install"
    # de-DE leg (CI job "BC de-DE"): sets Language ID and Locale ID of the User Personalization rows to 1031 (DataPerCompany = false) with ModifyAll, and
    # `if Insert() then;` for the publishing user; only that job publishes the app, so a failure cannot reach another leg. (DeDeInstall.al)
    'tests/al-language-de-de codeunit 62900',  # "LT DE Install"
    # corpus issue 661 (writer BF): writes only `if Insert() then;` into a DataPerCompany = false log; reads that can fail run in a TryFunction.
    # (BfInstallFixtures.al)
    'tests/al-language codeunit 81254',  # "LT BF Install Late"
    'tests/al-language codeunit 90432',  # "LT UM b Install"
    # corpus issue 812: install code writes only `if Insert() then;` into DataPerCompany = false logs; the tag calls write nothing else.
    # (QzXaUpgradeTagProbe.al)
    'tests/al-language-xapp-a codeunit 61174',  # "LT UT Install"
    # corpus writer Y3: install order and subscribers; install code writes only `if Insert() then;` into DataPerCompany = false tables.
    # (Y3XaInstallEvents.al, Y3XbInstallEvents.al)
    'tests/al-language-xapp-a codeunit 61179',  # "LT Y3 XA Install"
    'tests/al-language-xapp-b codeunit 61149',  # "LT Y3 XB Install"
    # al-runner issue 6367 (writer X3): first-install DataVersion seen by the app's own code and by a dependency; writes only `if Insert() then;`
    # into a DataPerCompany = false log, and the dependency helper it calls neither writes nor raises. (X3XbFirstInstall.al)
    'tests/al-language-xapp-b codeunit 61141',  # "LT X3 XB Install"
    # al-runtime-rs install-order probes (writer Y8): each install code logs what it sees and writes one row, only `if Insert(..) then;` into
    # DataPerCompany = false tables; the only trigger on those inserts (fixture B's table extension) appends text.
    # (Y8XaInstallOrder.al, Y8XdInstallOrder.al, Y8XbInstallOrder.al)
    'tests/al-language-xapp-a codeunit 61183',  # "LT Y8 XA Install"
    'tests/al-language-xapp-a codeunit 61376',  # "LT Y79 XA Install"
    'tests/al-language-xapp-a codeunit 94449',  # "LT Y85 Pkg Install"
    'tests/al-language-xapp-a codeunit 94682',  # "LT Y88 Pkg Install"
    # al-runner issue 6649: LoadPackageData in the install part that does not match the table's DataPerCompany; each load can run only once,
    # the log is written only with `if Insert() then;` into a DataPerCompany = false table. (PkgDataPartsFixture.al)
    'tests/al-language-xapp-a codeunit 97998',  # "LT PkgParts Install Co"
    # al-runner issue 7169: reads "Published As" in TryFunctions, writes only `if Insert() then;` into a DataPerCompany = false log. (R7169XaInstallPublishedAs.al)
    'tests/al-language-xapp-a codeunit 96081',  # "LT R7169 XA Install"
    # al-runner issue 9123: CanCreateTask in install code, then CreateTask (in a TryFunction that writes nothing) or Codeunit.Run of a codeunit that
    # writes only `if Insert() then;`; the log is written only with `if Insert() then;` into a DataPerCompany = false table. (IcXaInstallCanCreateTask.al)
    'tests/al-language-xapp-a codeunit 98497',  # "LT IC XA Install"
    'tests/al-language-xapp-d codeunit 61190',  # "LT Y8 XD Install"
    'tests/al-language-xapp-d codeunit 61365',  # "LT Y64 XD Install"
    'tests/al-language-xapp-d codeunit 61394',  # "LT Y79 XD Install"
    'tests/al-language-xapp-b codeunit 61186',  # "LT Y8 XB Install"
    'tests/al-language-xapp-b codeunit 61356',  # "LT Y64 XB Install"
    'tests/al-language-xapp-b codeunit 61384',  # "LT Y79 XB Install"
    # al-runner issue 6924: CodeUnit Metadata and Feature Key read during an install; every read runs in a TryFunction that writes
    # nothing, the only write is `if Insert() then;` into the DataPerCompany = false log 96291. (CmFkInstallXa.al, CmFkInstallXb.al, CmFkInstallXd.al)
    'tests/al-language-xapp-a codeunit 96293',  # "LT CMFK XA Install"
    'tests/al-language-xapp-b codeunit 96298',  # "LT CMFK XB Install"
    'tests/al-language-xapp-d codeunit 96307',  # "LT CMFK XD Install"
    # al-runner issues 8954 and 6924: what AllObj shows during another app's install; reads run in TryFunctions, the only write is
    # `if Insert() then;` into a DataPerCompany = false log. (AllObjInstallXa.al, AllObjInstallXb.al, AllObjInstallXd.al)
    'tests/al-language-xapp-a codeunit 94694',  # "INS AllObj Inst XA Install"
    'tests/al-language-xapp-b codeunit 61385',  # "INS AllObj Inst XB Install"
    'tests/al-language-xapp-d codeunit 61395',  # "INS AllObj Inst XD Install"
    # (ALTInstallProbe.al)
    'tests/al-language codeunit 60838',  # "ALT Install Probe"
    'tests/al-language codeunit 50302',  # "LT UR Install Low"
    # (TestInstallSeeder.al)
    'tests/al-language codeunit 60618',  # "Install Seeder"
    'tests/al-language codeunit 90431',  # "LT UM Mu Install"
    # (TestBlankEnumInitInstaller.Codeunit.al)
    'tests/al-language codeunit 60894',  # "BEI Installer"
    'tests/al-language codeunit 90515',  # "LT UR Install High"
    # (TestInstallStartSessionProbe.al)
    'tests/al-language codeunit 60445',  # "Install StartSession Probe"
    'tests/al-language codeunit 90435',  # "LT UM Zz Install"
    # (PUpgradeTriggers.al)
    'tests/al-language codeunit 67281',  # "LT P Upgrade Full"
    'tests/al-language codeunit 67282',  # "LT P Upgrade Empty"
    # (BbNavHelpersInstall.al)
    'tests/al-language-onprem-dotnet codeunit 99223',  # "LT BB Install NavHelper Probe"
    # (AsDtInstaller.al)
    'tests/al-language codeunit 79938',  # "LT AS DT Installer"
    'tests/al-language codeunit 90433',  # "LT UM Cu Install"
    # al-runner issue 6586 (writer Y47): DataTransfer in OnInstallAppPerCompany, same pattern as AsDtInstaller.al: every copy in a TryFunction,
    # every write `if Insert() then;` behind a Get, a 'DONE' row stops a second run. Published on BC 29 SaaS, Windows 27.5 and 28.5 from empty tables.
    # (Y47DtInstall.al)
    'tests/al-language codeunit 92912',  # "LT Y47 DT Installer"
    # (CmInstallObjects.al)
    'tests/al-language codeunit 84838',  # "LT CM Install"
    'tests/al-language codeunit 90434',  # "LT UM Ay Install"
    'tests/al-language codeunit 93329',  # "LT Y64 Install"
    # al-runner issue 6638 (writer Y56): install code creates the number sequences SeqCarry.al restarts and deletes; only NumberSequence
    # calls behind an Exists check of the same name, no table writes. (SeqCarryInstall.al)
    'tests/al-language codeunit 93600',  # "LT Y56 Seq Install"
    # al-runner issue 7582: reads Table Synch. Setup and calls Data Upgrade Mgt.SetTableSyncSetup at install, each inside a TryFunction;
    # writes only `if Insert() then;` into a DataPerCompany = false log. Not published on a local container before the pull request:
    # the staging batch run is its first publish. (TableSynchSetupRows.al)
    'tests/al-language-onprem codeunit 98207',  # "MD TableSync Install"
    # al-runner 9028 (partner login caches): a test app whose install code writes the table a dependency app's login subscriber writes.
    # OnInstallAppPerCompany writes one row with `if Insert() then;` into a DataPerCompany = false table of XApp A (through the corpus
    # app's reader 75901); nothing else, nothing that can raise. Published on fresh local BC 27.5, 28.5 and 29.0 stacks before the
    # pull request. (LmLoginAskCacheInstallTests.al)
    'tests/al-language-onprem codeunit 98560',  # "LT LA OP Install"
    # al-runner issues 6924 and 9793: install code runs a test runner codeunit. Named exception, approved by the owner on 2026-11-30.
    # Only the cells C5, C6, C6B and C7 run in TryFunctions that write nothing; the other runs have no guard and were measured not to
    # raise. Writes are `if Insert() then;` into DataPerCompany = false tables. OnInstallAppPerCompany calls Commit() three times (C0, C6B, C7W).
    # Published from an empty database on BC 27.5, 28.5 and 29.0. (TriInstallFixtures.al)
    'tests/al-language codeunit 96890',  # "LT TRI Install"
    # al-runner issue 9977 (probe B): Page Metadata, AllObj and a Validate into a field related to AllObj, read during an install;
    # every read and the Validate run in TryFunctions that write nothing, the only write is `if Insert() then;` into the
    # DataPerCompany = false log 54503. Published on fresh local BC 27.5, 28.5 and 29.0 stacks as a standalone app set before the
    # pull request. (PmInstallXa.al, PmInstallXb.al, PmInstallXd.al)
    'tests/al-language-xapp-a codeunit 54508',  # "LT PMI XA Install"
    'tests/al-language-xapp-b codeunit 54519',  # "LT PMI XB Install"
    'tests/al-language-xapp-d codeunit 54522',  # "LT PMI XD Install"
    # al-runner PR 10804 (ListResources filter matrix): install code reads NavApp.ListResources inside a TryFunction and writes only
    # `if Insert() then;` rows into a per-company log of the app; published on fresh local BC 27.5, 28.5 and 29.0 stacks first.
    # (NavAppResourceMatrix.al)
    'tests/al-language codeunit 93749',  # "ListRes Matrix Install"
    # Not a corpus app: the helper app that nightly-windows.yml publishes to create the tenant encryption key (#282), and
    # unpublishes again. ci.yml never compiles it. Its install trigger cannot raise (TryFunction); measured on Windows
    # BC 27.5 onprem, 29.0 onprem and 29.0 sandbox (runs 39223208230, 39223203793, 39223200014). (EncryptionKeySetup.al)
    '.github/nightly-windows/encryption-key codeunit 81846',  # "LT BK Encryption Key Install"
    # al-runner issue 9470: install sessions of cross-app fixtures B (both parts) and T (per-database part only). Each part writes one row
    # with `if Insert() then;` into XApp A's DataPerCompany = false log (T through a RecordRef, after AllObj.Get finds the table); nothing else.
    # (IeXbInstall.al, IeXtInstall.al, IeInstallSessionTests.al)
    'tests/al-language-xapp-b codeunit 50282',  # "LT IE XB Install"
    'tests/al-language-xapp-t codeunit 50283',  # "LT IE XT Install"
    # al-runner issue 10646: filter group 1 across the install sessions. Named exception under the owner's decision: the install code
    # (both triggers, and the helpers they call) reads and writes only its own eight "REC FG1 IN ..." tables, with `if Insert() then;`:
    # no number sequence, no Commit, no other table, no IsolatedStorage. (RECFG1InstallSessionCode2.Codeunit.al)
    # The owner decision covered those eight tables. The cells for al-runner pull request 11262 add four more of the same kind, which only
    # this code writes: "REC FG1 IN TT Rows", "REC FG1 IN FR Rows", "REC FG1 IN TRY Rows" (also read through a RecordRef, or left by a
    # try function that stops) and "REC FG1 IN Trig" (its insert runs the table trigger). (RECFG1InstallSessionCode3.Codeunit.al)
    'tests/al-language codeunit 63190',  # "REC FG1 IN Install"
}
# Subscribers of the install and upgrade events of codeunit "Extension Triggers" run at publish like a trigger does, so they need
# the same conscious change of this list.
ALLOWED_SUBSCRIBERS = {
    # The subscribers that existed when the check started to look at them (all published by CI before). Not reviewed one by one.
    'tests/al-language codeunit 50300',  # "LT UR M Sub Zeta" (UrBlockOrderFixtures.al)
    'tests/al-language codeunit 50301',  # "LT UR M Sub Alpha" (UrBlockOrderFixtures.al)
    'tests/al-language codeunit 69851',  # "LT V Subs" (PeVFixtures.al)
    'tests/al-language codeunit 75992',  # "LT IC Subs" (IcInstallCanCreateTask.al)
    'tests/al-language codeunit 76269',  # "LT SBI Install Subs" (SbiFixtures.al)
    'tests/al-language codeunit 76432',  # "LT UL9 Subs" (UlInstallUserLogin.al)
    'tests/al-language codeunit 81253',  # "LT BF Z Subs" (BfInstallFixtures.al)
    'tests/al-language codeunit 81255',  # "LT BF A Subs" (BfInstallFixtures.al)
    'tests/al-language codeunit 83960',  # "LT BW M Subs" (BwOrderB.al)
    'tests/al-language codeunit 83961',  # "LT BW b Subs" (BwOrderA1.al)
    'tests/al-language codeunit 83962',  # "LT BW C Subs" (BwOrderB.al)
    'tests/al-language codeunit 83963',  # "LT BW A Subs" (BwOrderA2.al)
    'tests/al-language codeunit 83964',  # "LT BW Y Subs" (BwOrderC.al)
    'tests/al-language codeunit 88202',  # "LT RL Install Ui Subs" (RlInstallUi.al)
    'tests/al-language codeunit 90243',  # "LT UA Install" (UaOrderFixtures.al)
    'tests/al-language codeunit 90365',  # "LT UG Install Subs" (UgInstallFixtures.al)
    'tests/al-language codeunit 90511',  # "LT UR M Sub Mid" (UrBlockOrderFixtures.al)
    'tests/al-language codeunit 90512',  # "LT UR M Sub Beta" (UrBlockOrderFixtures.al)
    'tests/al-language codeunit 96002',  # "LT WLI Subs" (WlInstallWindowsLanguage.al)
    'tests/al-language-install-session codeunit 75432',  # "LT IS9 Subs" (IsInstallSession.al)
    'tests/al-language-install-session codeunit 75435',  # "LT ULO Subs" (UlOtherCompany.al)
    'tests/al-language-internals-fixture codeunit 61053',  # "LT BF Fixture Install Subs" (LTBFInstallSubs.al)
    'tests/al-language-xapp-a codeunit 61105',  # "LT BW XA A Subs" (BwXaOrder.al)
    'tests/al-language-xapp-a codeunit 61135',  # "LT BW XA Z Subs" (BwXaOrder.al)
    # al-runner issue 10646: same exception and same limits as "REC FG1 IN Install" above. (RECFG1InstallSessionCode2.Codeunit.al)
    'tests/al-language codeunit 63192',  # "REC FG1 IN Subs"
    # al-runner pull request 11291 (when SystemCreatedAt is set; order of install routines). Approved by Stefan on 2026-12-24.
    # Own "LT ISC ..." tables only. Plain inserts, which are what the test measures, sit behind a Get that stops a second run.
    # It calls Commit() once. (IsInstallClock.al)
    'tests/al-language-install-session codeunit 79272',  # "LT ISC Subs"
    # Same approval: writes only `if Insert() then;` into its own log. (IsInstallOrderNames.al)
    'tests/al-language-install-session codeunit 79274',  # "LT ISC Names"
    # Same approval, for these eight subscribers of "LT Y79 XA Install": Zebra, OnInstallAppPerCompanz, onAlower,
    # OnInstallAppPerCompanx, Aaron, OnInstallAppPerDatabasf, OnInstallAppPerDatabasd, ona. Each writes only
    # `if Insert() then;` into the app's own log. (Y8XaInstallOrder.al)
    'tests/al-language-xapp-a codeunit 61376',  # "LT Y79 XA Install"
    # Decided 2026-12-24 by the supervisor session under Stefan's rule for the three subscribers of the same day; see pull request 2655.
    # al-runner issue 11009 (stamps of rows written by several install routines of one app). Own "LT ISO ..." tables only: plain
    # inserts, `if Insert() then;`, Modify and DataTransfer.CopyRows, which are what the tests measure. (IsoInstallStamps.al)
    'tests/al-language-install-session codeunit 79276',  # "LT ISO Install First"
    'tests/al-language-install-session codeunit 79277',  # "LT ISO Install Second"
    'tests/al-language-install-session codeunit 79278',  # "LT ISO Install Third"
    # Per-database install code reading a named company that holds rows: inserts its own rows with the result used, and
    # `if Insert() then;` into its own log; reads Microsoft tables 50 and 308, never writes them. (NciNamedCompany.al)
    'tests/al-language-install-session codeunit 75438',  # "LT NCI Subs"
    # Same probe: writes only `if Insert() then;` into the table of XApp A that the reads look at. (NciXaRows.al)
    'tests/al-language-xapp-a codeunit 88571',  # "LT NCI XA Seed"
    # reads Microsoft tables 50, 308, 3901 and 8888, never writes them. (NciFlowField.al)
    'tests/al-language-install-session codeunit 79282',  # "LT NCF Subs"
}
SUBSCRIBER = re.compile(r'\bEventSubscriber\s*\(\s*ObjectType::Codeunit\s*,\s*(?:Codeunit::\s*(?:System\.Environment\.Configuration\.|System\.)?"Extension Triggers"|2000000008)'
                        r'\s*,\s*\'?On(?:Install|Upgrade)', re.I)
# Install and upgrade codeunits without a trigger: publishing runs none of their code. The check fails when one of them gets a trigger other than OnRun
# (find_triggers) or subscribes to an install or upgrade event (find_subscribers), so such a change needs its own decision and a line in ALLOWED.
ALLOWED_WITHOUT_TRIGGERS = {
    # al-runner issue 11351, asked for in the review of al-runner pull request 11783: ErrorInfo.AddAction on an Install and an Upgrade codeunit that
    # declare a procedure Run(ErrorInfo). (LTAddActionOwnHandlers.Codeunit.al of corpus pull request 2788)
    'tests/al-language codeunit 88875',  # "ERR AddAct Own Install"
    'tests/al-language codeunit 88876',  # "ERR AddAct Own Upgrade"
}
PATTERN = re.compile(r'^\s*Subtype\s*=\s*(Install|Upgrade)\s*;', re.M | re.I)
# The object a Subtype line belongs to is the last object header above it.
HEADER = re.compile(r'^\s*(codeunit|table|tableextension|page|pageextension|pagecustomization|report|reportextension|query|xmlport|enum|enumextension|'
                    r'interface|permissionset|permissionsetextension|profile|controladdin|entitlement|dotnet)\b(?:\s+(\d+))?', re.M | re.I)

# The start of an object, at the start of a line. A statement such as `Page.Run(..)` is no start, so it cannot cut an object short.
OBJECT_START = re.compile(r'^(codeunit|table|tableextension|page|pageextension|pagecustomization|report|reportextension|query|xmlport|enum|enumextension|'
                          r'interface|permissionset|permissionsetextension|profile|controladdin|entitlement|dotnet)\s+(?:(\d+)|["\w])', re.M | re.I)
TRIGGER = re.compile(r'\btrigger\s+(?!OnRun\b)On\w+', re.I)


def app_folder(root: Path, al: Path) -> str:
    d = al.parent
    while d != root and not (d / 'app.json').exists():
        d = d.parent
    return d.relative_to(root).as_posix() if d != root else '.'


def find(root: Path, allowed):
    """Every install or upgrade codeunit under root that is not in allowed, as (file, key). key is None when the Subtype line has no codeunit header above it."""
    bad = []
    for al in sorted(root.rglob('*.al')):
        if '.git' in al.parts:
            continue
        src = al.read_text(encoding='utf-8-sig', errors='replace')
        headers = list(HEADER.finditer(src))
        for m in PATTERN.finditer(src):
            above = [h for h in headers if h.start() < m.start()]
            h = above[-1] if above else None
            key = '%s codeunit %s' % (app_folder(root, al), h.group(2)) if h and h.group(1).lower() == 'codeunit' and h.group(2) else None
            if key not in allowed:
                bad.append((al.relative_to(root).as_posix(), key))
    return bad


def find_triggers(root: Path, without_triggers):
    """Every codeunit of without_triggers that has a trigger other than OnRun, as (file, key)."""
    bad = []
    for al in sorted(root.rglob('*.al')):
        if '.git' in al.parts:
            continue
        src = al.read_text(encoding='utf-8-sig', errors='replace')
        starts = list(OBJECT_START.finditer(src))
        for i, h in enumerate(starts):
            key = '%s codeunit %s' % (app_folder(root, al), h.group(2))
            body = src[h.end():starts[i + 1].start() if i + 1 < len(starts) else len(src)]
            if h.group(1).lower() == 'codeunit' and key in without_triggers and TRIGGER.search(body):
                bad.append((al.relative_to(root).as_posix(), key))
    return bad


def find_subscribers(root: Path, allowed):
    """Every codeunit under root that subscribes to an install or upgrade event and is not in allowed, as (file, key)."""
    bad = []
    for al in sorted(root.rglob('*.al')):
        if '.git' in al.parts:
            continue
        src = al.read_text(encoding='utf-8-sig', errors='replace')
        headers = list(HEADER.finditer(src))
        seen = set()
        for m in SUBSCRIBER.finditer(src):
            if src[src.rfind('\n', 0, m.start()) + 1:m.start()].lstrip().startswith('//'):
                continue
            above = [h for h in headers if h.start() < m.start()]
            h = above[-1] if above else None
            key = '%s codeunit %s' % (app_folder(root, al), h.group(2)) if h and h.group(1).lower() == 'codeunit' and h.group(2) else None
            if key not in allowed and key not in seen:
                seen.add(key)
                bad.append((al.relative_to(root).as_posix(), key))
    return bad


def main():
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('.')
    bad = find(root.resolve(), ALLOWED | ALLOWED_WITHOUT_TRIGGERS)
    for rel, key in bad:
        print('::error file=%s::codeunit with Subtype = Install/Upgrade (%s): it runs at publish and one failure breaks the app on every BC version. See .github/scripts/check-install-triggers.py'
              % (rel, key or 'no codeunit header found above the Subtype line'))
    subscribers = find_subscribers(root.resolve(), ALLOWED_SUBSCRIBERS)
    for rel, key in subscribers:
        print('::error file=%s::subscriber of an install or upgrade event (%s): it runs at publish and one failure breaks the app on every BC version. See .github/scripts/check-install-triggers.py'
              % (rel, key or 'no codeunit header found above the subscriber'))
    triggers = find_triggers(root.resolve(), ALLOWED_WITHOUT_TRIGGERS)
    for rel, key in triggers:
        print('::error file=%s::%s is allowed only without a trigger. With a trigger it runs at publish and needs its own decision. See .github/scripts/check-install-triggers.py'
              % (rel, key))
    twice = sorted(ALLOWED_WITHOUT_TRIGGERS & (ALLOWED | ALLOWED_SUBSCRIBERS))
    for key in twice:
        print('::error::%s is in ALLOWED_WITHOUT_TRIGGERS and in a second list of .github/scripts/check-install-triggers.py; keep one' % key)
    if bad or subscribers or triggers or twice:
        return 1
    print('OK: no new install or upgrade codeunit or subscriber')
    return 0


if __name__ == '__main__':
    sys.exit(main())
