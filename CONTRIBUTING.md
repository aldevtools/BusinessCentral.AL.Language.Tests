# Contributing to BusinessCentral.AL.Language.Tests

Thank you for contributing! This repo is an executable specification proving AL language features work in BC Cloud — every PR should add or strengthen a behavioral contract.

## Table of Contents

- [What to contribute](#what-to-contribute)
- [Writing a test](#writing-a-test)
- [Naming conventions](#naming-conventions)
- [Fixture library](#fixture-library)
- [Multi-app fixtures](#multi-app-fixtures)
- [Support app](#support-app)
- [Coverage gaps](#coverage-gaps)
- [Version-gated tests (preprocessor directives)](#version-gated-tests-preprocessor-directives)
- [Out-of-scope features](#out-of-scope-features)
- [Local development](#local-development)
- [Running CI locally](#running-ci-locally)
- [Test selection in CI](#test-selection-in-ci)
- [Push that changes only comments](#push-that-changes-only-comments)
- [Slim app in pull requests](#slim-app-in-pull-requests)
- [Pull request checklist](#pull-request-checklist)

---

## What to contribute

**Positive tests** — prove an AL language feature works correctly in BC Cloud. This is the primary contribution type. See the in-scope list in [CLAUDE.md](CLAUDE.md#in-scope-and-out-of-scope) for what belongs here.

**Negative tests (out-of-scope)** — prove that Cloud-restricted features throw the expected error. One test per surface area, placed in the area of the feature (see [Standing rules for new tests](#standing-rules-for-new-tests)). Do not add more than one per feature.

If you are unsure whether something is in scope, open an issue first and describe what you want to test.

---

## Writing a test

### The two-rule contract

Every `[Test]` procedure must satisfy:

1. **It fails if the behavior is broken.** Would the test pass if the method always returned a default value (`0`, `''`, `false`)? If yes, strengthen the assertion.
2. **It proves, not just executes.** Assert a specific, non-default value that can only appear if the feature worked correctly.

### File structure

One codeunit per file. One claim per test procedure, and many test procedures per codeunit of a topic:

```al
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-insert-boolean-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000)
// BC versions: 27.5+

codeunit 60XXX "Record Insert Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Rec: Record "ALT Universal";
        Assert: Codeunit "Library Assert";

    [Test]
    procedure Record_Insert_AssignsSystemId()
    // CLAIM: Insert() assigns a non-empty SystemId to the record.
    begin
        Initialize();

        Rec.Init();
        Rec."No." := 1;
        Rec.Insert(false);

        Assert.AreNotEqual('', Format(Rec.SystemId), 'SystemId must be assigned after Insert');
    end;

    local procedure Initialize()
    begin
        Rec.DeleteAll();
    end;
}
```

### Rules

- **`Initialize()` first** — every `[Test]` procedure must call `Initialize()` as its first line. `Initialize()` must call `DeleteAll()` on every table used by the codeunit.
- **Shared fixtures first** — use the objects in `_fixtures/`; a local object needs a `// local object: <reason>` line (standing rule 2).
- **One claim per test procedure** — the test name states the claim; a codeunit holds many tests of one topic.
- **Doc-link comment** — the top-of-file comment block must link to the relevant BC documentation page.

### Standing rules for new tests

The owner accepted these rules on 2026-11-03 for the corpus restructure. They replace the older habit of one folder per writer or
batch, and the old rules "one claim per codeunit" and "never define an object in a test file".

1. **Placement.** Every test file lives in `tests/<app>/<area>/<topic>/`. The areas are:
   `_fixtures`, `language`, `types`, `format-evaluate`, `text`, `collections`, `json`, `xml`, `http`, `streams`, `record`,
   `recordref-fieldref`, `table-objects`, `codeunits`, `events`, `errors`, `pages`, `testpage`, `ui-handlers`, `reports`,
   `xmlports`, `queries`, `session-system`, `metadata`, `permissions`, `install-upgrade`, `localization`, `profiles`,
   `controladdins`, `test-framework`. The OnPrem, OnPrem DotNet and TestLibraries apps use the same area names (DotNet tests go to
   `dotnet/<topic>`). A test that proves a call throws goes into the area of the feature; there is no separate out-of-scope folder.
   A new topic needs a one-line entry in the area README in the same pull request. A folder name never carries a writer id, an
   issue number or a batch name (`lt-y66-...`, `lt-wb-6291`, `ms-refusals-131`, `probes-needed-N`, `odd-leads`, `triage`).
   The move pull request of the restructure creates the area folders and their READMEs.
2. **Fixture first.** Use a shared object from `_fixtures/` unless one of these is true:
   - the object's own definition is what the test checks (a property, a trigger or the shape of a field);
   - the test asserts the object's name, id, caption or field names;
   - the test must commit, run in another session or install;
   - the test enumerates fields or keys.

   A file that defines its own object for one of these reasons says so in one line: `// local object: <reason>`.
3. **Object budget.** A new test codeunit may add at most 3 objects that are not tests (tables, pages, reports, xmlports and so on)
   without the `// local object:` line. Enforced by an object budget check in CI (added in a later restructure pull request).
   A merged shared fixture may change in place. Every change to a file that is already under `tests/*/_fixtures/` (an edit, a
   deletion, or a move out of the folder) makes CI run every test codeunit for that pull request (see "When everything runs").
   A new fixture file, with an id in 50000..50999, is selected as usual.
4. **Look for a duplicate before writing.** Run `find-similar.py <draft>`: it lists existing tests with the same calls and asserted
   values (enforced by `find-similar.py`, added in a later restructure pull request; until then, search the corpus by hand). When it
   finds one, cite the existing test and write nothing.
5. **Extend the existing codeunit, at its end.** Add `[Test]` procedures to the existing codeunit of the topic (writers claim the
   topic first, as today), always at the end of the codeunit. A line-sensitive file (the area README lists them) has tests that
   assert line numbers or call stacks that BC reports: never add or remove lines above existing code there, because that changes
   what BC reports. Elsewhere, lines may move: other projects cite a test by its codeunit and test name, not by a line number.
6. **Keys change only with a rename-map line.** The key of a result is the codeunit id and the test name (`<codeunit id>/<test
   name>`), or the case file name of a must-not-compile case. The app folder is not part of the key. Moving a file, also to another
   app, needs no line. Renaming a `[Test]` procedure or a must-not-compile case, renumbering a codeunit, and removing or merging a
   test each need a line `old_key<TAB>new_key` in `tests/rename-map.tsv` in the same pull request (a renumbered codeunit: one line
   per test). A key in that file is written `<app folder>/<codeunit id>/<test name>` or `mnc/<case file stem>`. Other projects cite
   a codeunit by its name, so a changed codeunit name (any codeunit; AL compares names without case) needs a line
   `codeunit-name/<id>/<old name><TAB>codeunit-name/<id>/<new name>` too. The required `Coverage facts must not shrink` check
   (`.github/scripts/facts.py`) fails when an old key or a changed codeunit name has no line, when an old key's facts are not held
   by its new keys, and when a map line is edited, removed or not in that format. When real BC does something else than a test asserted and the test is corrected,
   the old asserted fact is gone too: add a line to `tests/facts-changes.tsv` (test key, old fact, new fact, reason; the check's
   report prints the start of the line). Both files are append-only, and the owner reviews their new lines in each pull request.
   Git merges `tests/rename-map.tsv` as the union of both sides (`.gitattributes`), so parallel pull requests do not conflict on it.
7. **Names.** A new object is named `<area code> <topic> <role>` (for example `REC SetFilter Row`), and the name is unique.
   An existing codeunit name changes only with a rename-map line (standing rule 6). Id blocks stay per writer: they are only a way to hand out ids.
8. **README.** A pull request that adds a topic, a shared fixture or a must-not-compile case updates the area README. A new
   must-not-compile case also adds its line `<file stem><TAB><area>` to `tests/must-not-compile/areas.tsv`.
9. **No build outputs.** Do not commit build outputs or generated layouts (`.app` files, `bc-full-results.json`). Microsoft's symbol packages are not committed either; `.alpackages/` folders are git-ignored.
   One claim per test procedure; many test procedures per codeunit of a topic.
10. **Name the objects you assert on.** A test must not assert over an object id range that other files can add to. CI runs a
    test again only when it names a changed object, and results of tests that did not run are reused. So a test that counts
    the rows of `AllObj`, `Table Metadata`, `CodeUnit Metadata` or a similar table over an id range keeps an old result when
    another pull request adds an object in that range. Filter single ids, or add a filter on the name field with a fixed list
    of names (`SetFilter("Object Name", '%1|%2', ...)`). Keep, for every object type the test asserts on, at least one listed
    object of that type below the low bound and one above the high bound, so the range still has to exclude a listed row of
    each type on each side. For `AllObj` and `AllObjWithCaption` the types are the literal `Object Type` filter in force
    at the range (`SetRange` with one value, or `SetFilter` of `%n` joined by `|` with literal values); without one, or
    with `TableData`, the range is flagged. The name list must be in force when the range is read: not cleared, replaced or
    reset in between, and not set after the read. A range is fine when an object of the table's kind already exists at
    every id in it, or when it lies outside every app's `idRanges`. `.github/scripts/check-id-ranges.py` checks this in the
    `Object IDs must be unique and in range` job. It does not check yet: filters on app package ids, and ranges set through
    `RecordRef.Field(n).SetRange`.
11. **A restructure keeps every result.** A pull request that moves, renames, renumbers, splits or merges existing tests
    (a restructure pull request) changes no outcome. For every BC version, each test key of the touched codeunits in
    master's newest full run has a key in the pull request's run with the same outcome: the same key, or the keys
    `tests/rename-map.tsv` maps it to. A removed key needs its rename-map line and a green facts check, as rule 6 says.
    CI compares every touched key; put `restructure` in the title so reviewers know what to expect.
    A restructure pull request adds no new test and changes no asserted value: do those in their own pull request.
    The required `Restructure keeps every result` check (`.github/scripts/restructure-check.py`) runs on every pull request.
    It compares only on a structural change: a test file deleted, moved or renamed, or a codeunit id, codeunit name or
    `[Test]` procedure name changed in an existing one. A content edit of an existing test does not trigger it. It prints the
    comparison in the job summary.

---

## Naming conventions

### Files

`Test<TypeName><Aspect>.al` — placed in `<area>/<topic>/` of its app (standing rule 1):

```
tests/al-language/
  record/crud/            TestRecordInsert.al, TestRecordFindFirst.al
  json/json/              TestJsonObjectGet.al, TestJsonArrayAdd.al
  queries/read-lifecycle/ TestQueryOpen.al
  xml/xml/                TestXmlDocumentLoad.al
  text/textbuilder-bigtext/ TestTextBuilderAppend.al
```

### Procedures

`<Type>_<Method>_<Scenario>_<Outcome>` — the full claim must be readable from the name alone:

| Good | Bad |
|------|-----|
| `Record_Insert_DuplicateKey_Throws` | `TestInsert` |
| `Record_FindFirst_EmptyTable_ReturnsFalse` | `FindFirstOnEmptyTable` |
| `JsonObject_Get_MissingKey_ReturnsFalse` | `TestGetMissing` |
| `Record_Insert_AssignsSystemId` | `InsertSetsId` |

When there is no special condition, omit it: `Record_Insert_AssignsSystemId`.

### Codeunit IDs

The Cloud app (`tests/al-language`) declares two ID ranges: `60000–60999` and `67000–69999`. The first range is nearly full, so **allocate new objects from `67000–69999`**. Check existing files and open pull requests to avoid conflicts — `check-object-ids.py` and `check-cross-pr-object-ids.py` catch duplicates and out-of-range ids.

Do not edit `.github/workflows/ci.yml` for a new id block or a new range in `app.json`. The `codeunit_range` of every test job already covers `50000..99999`, every id a test app can use. The runner only runs the `Subtype = Test` codeunits of the job's own test app, so the ids of the other apps in that span cost nothing. The one gap is `75020..75024`, which is left out of the main app's range: those are `Subtype = Test` codeunits without a `[Test]` procedure, read only as metadata. A codeunit like that reports no result and fails the leg, so do not add another one in the range.

---

## Fixture library

All tests share a single fixture library in `_fixtures/`. Define a local object only for a reason of standing rule 2, and say so in a `// local object: <reason>` line.

| Object | ID | When to use |
|--------|-----|-------------|
| ALT Universal | 60000 | Primitive field types: Integer, Text, Boolean, Decimal, Date, etc. |
| ALT Composite | 60001 | Multi-field primary keys, composite filters, Rename |
| ALT Triggered | 60002 | Verifying OnInsert / OnModify / OnDelete / OnRename triggers |
| ALT Trigger Log | 60003 | Asserting which triggers fired |
| ALT Parent / ALT Child | 60004/60005 | FlowFields: Sum, Count, Lookup |
| ALT Keyed | 60006 | SetCurrentKey, secondary key ordering |
| ALT Blob | 60008 | InStream / OutStream, Blob.HasValue |
| IALTCompute / ALTDouble / ALTSquare | — / 60011 / 60012 | Interface injection, codeunit-as-variable |
| ALT Event Publisher | 60014 | Published events, bind / unbind |
| ALT Shape 00 .. ALT Shape 29 | 50000-50029 | A plain table of one exact field shape (list in `tests/al-language/_fixtures/README.md`, "Shape tables") |

---

## Multi-app fixtures

Some behavior only shows when code is spread over several apps: an extension of a table that another app extends too, a subscriber in another app, the order of subscribers of different apps. Besides the main test app (`tests/al-language`) and the AL Internals Test Fixture (`tests/al-language-internals-fixture`), CI publishes six small apps for these cases. They hold no tests; the tests stay in the main test app, which depends on A, B and C. D depends on A only, and only C depends on D (so D is visited before C; writer UI).

| Folder | App id | Name | Publisher | Object ids | Depends on | What it is for |
|---|---|---|---|---|---|---|
| `tests/al-language-xapp-a` | `cd6a4292-f27b-4af9-89bc-15a5956f5c71` | AL Language XApp A | AL Language | 61100-61109, 61130-61139, 61170-61179, 99660-99664 | System Application, Base Application (for the upgrade tag probe) | the base app: an event other apps subscribe to, tables other apps extend, a local event, a Company Triggers counter, the install codeunit and subscribers of the upgrade tag and company initialization probe (in A, not in the main app, so the main app keeps its install rows and its dependency count) |
| `tests/al-language-xapp-b` | `c87ced6d-11a6-4ad2-87c7-ac10083d0a2f` | AL Language XApp B | Zulu Probe Publisher | 61110-61119, 61140-61149, 99680-99684 | fixture, A | table extensions of A's tables, a page with a protected variable whose type is a fixture table |
| `tests/al-language-xapp-c` | `0df0fadc-d339-4b0f-a1d5-51dc51f10900` | AL Language XApp C | Bravo Probe Publisher | 61120-61129, 61150-61159, 99725-99729 | B, A (in this order on purpose), D (not the fixture) | a page extension of B's page; a translated Label with MaxLength and its da-DK, de-DE and nl-NL translation files (`LOC LabelGen Lang`, read by `LOCLabelGenProcs.Codeunit.al`), so the main test app ships no de-DE file |
| `tests/al-language-xapp-d` | `e92be076-de11-44ed-895e-17031341df29` | AL Language XApp D | Mike Probe Publisher | 61160-61169 | A | a subscriber of an event of A, in an app that C and (since the long list probe) the main test app depend on and that depends on none of B, C and the main test app (subscriber order of apps that do not depend on each other) |
| `tests/al-language-xapp-n` | `01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53` | AL Language XApp N | Yankee Probe Publisher | 97810-97814 | nothing | a subscriber app with no dependencies and the lowest app id of all, that only T depends on (two-top subscriber order probe, `LTTTSubscriberOrderTests.Codeunit.al`); its manifest links are read by codeunit 77523 (Blank_251) |
| `tests/al-language-xapp-t` | `f7c3b9d2-6a41-4e85-8d0f-b3a97c5e1d26` | AL Language XApp T | Aaa Probe Publisher | 97815-97819 | N | a second top-level app (no app depends on it, next to the main test app) with the highest app id of all and a publisher that sorts first (two-top subscriber order probe); its manifest links are read by codeunit 77523 (NonAscii_250) |
| `tests/al-language-twin-alpha` | `7a3c0000-0000-0000-0000-000000000001` | AL Language Twin Alpha | Alpha Twin Publisher | 86101 | nothing | the first twin: table "LT TW Twin" in namespace TW.Alpha (`tests/al-language/language/namespaces/general/TwTable*Tests.al`) |
| `tests/al-language-twin-beta` | `7a3c0000-0000-0000-0000-000000000002` | AL Language Twin Beta | Beta Twin Publisher | 86102 | nothing | the second twin, namespace TW.Beta (`tests/al-language/language/namespaces/general/TwTable*Tests.al`) |
| `tests/al-language-twin-gamma` | `7a3c0000-0000-0000-0000-000000000003` | AL Language Twin Gamma | Gamma Twin Publisher | 86103 | nothing | the third twin, namespace TW.Gamma (`tests/al-language/language/namespaces/general/TwTable*Tests.al`) |
| `tests/al-language-twin-delta` | `7a3c0000-0000-0000-0000-000000000004` | AL Language Twin Delta | Delta Twin Publisher | 86104 | nothing | the fourth twin, namespace TW.Delta, Access = Internal and internalsVisibleTo the main test app (`tests/al-language/language/namespaces/general/TwTable*Tests.al`) |
| `tests/al-language-twin-ext` | `7a3c0000-0000-0000-0000-000000000005` | AL Language Twin Ext | Ext Twin Publisher | 86111-86112 | Twin Alpha, Twin Gamma | table extensions of the Alpha and Gamma twins that raise their own events (`tests/al-language/language/namespaces/general/TwTable*Tests.al`) |
| `tests/al-language-xapp-e` | `b4f0ccbc-b970-4e2c-8d83-94481f40e804` | AL Language XApp E | Echo Probe Publisher | 98030-98034 | nothing | an app with an 8 x 8 JPEG logo and an `OnRegisterAssistedSetup` subscriber, published after T, before M and F, so it changes no subscriber order; read by `tests/al-language-onprem/app-lifecycle/app-json/LTUSAppLogoJpeg.Codeunit.al` |
| `tests/al-language-xapp-g` | `58c27790-73f6-4cdc-a683-e2cc5dce44d3` | AL Language XApp G | Golf Probe Publisher | 98080 | nothing | an app with a 535 x 534 baseline JPEG logo and an `OnRegisterAssistedSetup` subscriber, published after E, before M and F, and only in the `test-onprem` job (and the nightly Windows run); read by `tests/al-language-onprem/app-lifecycle/app-json/LTUSAppLogoJpegSizes.Codeunit.al` |
| `tests/al-language-xapp-h` | `f985f602-d5a4-4fe8-acd8-6b725247f273` | AL Language XApp H | Hotel Probe Publisher | 98081 | nothing | an app with a 16 x 8 baseline JPEG logo and an `OnRegisterAssistedSetup` subscriber, published after E, before M and F, and only in the `test-onprem` job (and the nightly Windows run); read by `tests/al-language-onprem/app-lifecycle/app-json/LTUSAppLogoJpegSizes.Codeunit.al` |
| `tests/al-language-xapp-j` | `9b24c778-d90f-4ea0-b941-baeda98e3ef4` | AL Language XApp J | Juliett Probe Publisher | 98082 | nothing | an app with a 400 x 300 baseline JPEG logo and an `OnRegisterAssistedSetup` subscriber, published after E, before M and F, and only in the `test-onprem` job (and the nightly Windows run); read by `tests/al-language-onprem/app-lifecycle/app-json/LTUSAppLogoJpegSizes.Codeunit.al` |
| `tests/al-language-xapp-k` | `d6d4ac8f-10f6-42aa-9f09-139650c9ec53` | AL Language XApp K | Kilo Probe Publisher | 98083 | nothing | an app with a 535 x 534 progressive JPEG logo and an `OnRegisterAssistedSetup` subscriber, published after E, before M and F, and only in the `test-onprem` job (and the nightly Windows run); read by `tests/al-language-onprem/app-lifecycle/app-json/LTUSAppLogoJpegSizes.Codeunit.al` |
| `tests/al-language-xapp-logo-r01` to `-r08`, `-h1` to `-h3`, `-e1` to `-e4`, `-s1`, `-s2`, `-p1` to `-p3`, `-f1`, `-f2`, `-x1` to `-x3`, `-n1` (26 folders) | one id per app, derived from a fixed namespace (read it in each `app.json`) | AL Language XApp Logo R01 and so on | Logo Probe Publisher | 98801-98826, no object | nothing (platform and application only) | one app per app-logo shape: the picture declared as `logo` in `app.json` differs in format, header segments, encoding, size or file name (the last app declares no logo). Published after K, before P, only in the `test-onprem` job (and the nightly Windows run). Read by `tests/al-language-onprem/app-lifecycle/app-json/LTUSAppLogoMatrixRead`, `...Export` and `...Import.Codeunit.al` (al-runner issue 8061) |
| `tests/al-language-xapp-p` | `81d95739-d271-4364-bc3b-8aafc69f5ca7` | AL Language XApp P | Papa Probe Publisher | 54440-54449 | nothing (platform and application only, no dependencies list, on purpose) | layout P of the xRec layout probe (`tests/al-language/datatypes/record/data-type/XRecLayoutTests.al`): chain objects, a log and a bridge codeunit the tests run by number (the main app does not depend on P); no app depends on it |
| `tests/al-language-xapp-q` | `b3df6315-d3ae-434a-9c44-1d8e8bfb488f` | AL Language XApp Q | Quebec Probe Publisher | 54460-54469 | A, plus `application` (on purpose) | layout Q of the xRec layout probe: chain objects in an app with `application` and one non-Microsoft dependency; no app depends on it; its manifest links are read by codeunit 77523 (NonAscii_251) |
| `tests/al-language-xapp-r` | `8d5bc3ff-ae9d-4b13-9f2f-ba17e5555a2b` | AL Language XApp R | Romeo Probe Publisher | 54480-54484 | A | the subscriber of layout AOtherSub of the xRec layout probe: a subscriber in another app than the Customer table extension of A it calls; no app depends on it; its manifest links are read by codeunit 77523 (Tab) |
| `tests/al-language-xapp-l` | `9a582000-0000-4000-8000-000000010582` | AL Language XApp L | Lima Probe Publisher | 66886-66889 | A, R | report extensions of A's reports: the second chain of dependent apps (L on R) in the probe of data items that report extensions of other apps add (al-runner issue 10582) |
| `tests/al-language-xapp-z` | `0a582000-0000-4000-8000-000000010582` | AL Language XApp Z | Zulu Two Probe Publisher | 66894-66897 | A, C, L, V (V propagates B) | the same probe: the app with the lowest app id, which depends on the end of both chains |
| `tests/al-language-xapp-rx-k3` | `14000000-0000-4000-8000-000000010582` | AL Language XApp RX K3 | Romeo Probe Publisher | 98306 | A, Q | the same probe, chain order cells: an app of the chain K1 > K2 > K3 > Q that extends no report; no objects |
| `tests/al-language-xapp-rx-k2` | `a0000000-0000-4000-8000-000000010582` | AL Language XApp RX K2 | Romeo Probe Publisher | 98268-98273 | A, RX K3 | the same probe: report extensions of the second app of the chain |
| `tests/al-language-xapp-rx-k1` | `c0000000-0000-4000-8000-000000010582` | AL Language XApp RX K1 | Romeo Probe Publisher | 98263-98267 | A, RX K2 | the same probe: report extensions of the top app of the chain |
| `tests/al-language-xapp-u` | `a208cf1e-1b90-45ac-be85-129a4f96fe00` | AL Language XApp U | Uniform Probe Publisher | 95845 | A | the Moved stub of A's table 95845 in an app that sets `propagateDependencies`: an app on U alone also sees A (must-not-compile cases 4140 to 4143); no app depends on it; its manifest links are read by codeunit 77523 (SupplementaryCharacter) |
| `tests/al-language-xapp-v` | `5b0e7c3d-91a4-4f6e-b2d8-3c7a1e9f4d26` | AL Language XApp V | Vantage Probe Publisher | 95860-95864 | B | an app on B only that sets `propagateDependencies`: an app on V sees B's Moved stubs and not A (must-not-compile 4144, 4145); its codeunits 95860 to 95862 write and read A's table 95846 through B's stub by the namespace-qualified name (95862 assigns a field only the stub declares, a run-time error), run by id from `MvMovedStubShapes.al` (al-runner PR 10276) |
| `tests/al-language-xapp-xliff-deat` | `7c1d4e2a-5b93-4f60-8a17-3e9d0c6b2f41` | AL Language XApp Xliff DeAt | Xliff Probe Publisher | 65178-65181 | System Application, Base Application | a label, a temporary table and a report with only a de-AT translation file; read by `tests/al-language/localization/app-xliff/XliffSiblingCulture.al` (al-runner issue 7361); no app depends on it except the main test app |
| `tests/al-language-xapp-xliff-dede` | `2b8f6a30-91d4-4c75-b3e8-6a05d7f1c924` | AL Language XApp Xliff DeDe | Xliff Probe Publisher | 65182-65185 | System Application, Base Application | a label, a temporary table and a report with only a de-DE translation file; read by `tests/al-language/localization/app-xliff/XliffSiblingCulture.al` (al-runner issue 7361); no app depends on it except the main test app |
| `tests/al-language-xapp-xliff-de` | `e4a09d57-3c26-48b1-9f7a-d15b82c0a63e` | AL Language XApp Xliff De | Xliff Probe Publisher | 65186-65189 | System Application, Base Application | a label, a temporary table and a report with only a plain de translation file; read by `tests/al-language/localization/app-xliff/XliffSiblingCulture.al` (al-runner issue 7361); no app depends on it except the main test app |
| `tests/al-language-xapp-xliff-both` | `93f5b2c8-7e0a-4d19-a6c4-0b8e1d37f5a2` | AL Language XApp Xliff Both | Xliff Probe Publisher | 65190-65193 | System Application, Base Application | a label, a temporary table and a report with a de-DE and a de-AT translation file; read by `tests/al-language/localization/app-xliff/XliffSiblingCulture.al` (al-runner issue 7361); no app depends on it except the main test app |
| `tests/al-language-xapp-m` | `0b3f52e8-9d3a-4f61-b8e2-5a07c3d91f45` | AL Language XApp M | Echo Probe Publisher | 61195-61197 | A | a report extension of A's report 97996, in an app that no app depends on (order rule of report extensions from apps with no dependency path, `IndependentAppsOrderRule.al`) |
| `tests/al-language-xapp-f` | `f2a8c113-3c17-4e9a-a5d4-e81b26f07c39` | AL Language XApp F | Whiskey Probe Publisher | 61198-61199 | A | the same as M, with an app id, name, publisher and publish place that make every candidate rule predict another order (see `tests/al-language-xapp-a/R7358XaOrderRule.al`) |
| `tests/al-language-xapp-o` | `a7e4b2d1-5c3f-4a68-9d10-3b6f8e2c7a90` | Probe Order Log | Log Probe Publisher | 50291-50292 | nothing | the log table and writer of the install-session order-rule probe (`IeOrderRuleTests.al`); no subscribers; its manifest links are read by codeunit 77523 (HttpUpper_251) |
| `tests/al-language-xapp-s` | `3a2b3c30-4e5f-4d10-9a1b-000000000001` | Probe Order Bravo | Apple Probe Publisher | 50290 | O | one Company Triggers subscriber of the order-rule probe; its manifest links are read by codeunit 77523 (Https_1001) |
| `tests/al-language-xapp-x` | `1a2b3c10-4e5f-4d10-9a1b-000000000003` | Probe Order Delta | Date Probe Publisher | 50289 | O | the same, with another app id, name, publisher, codeunit id and codeunit name, so every candidate order rule predicts another order; its manifest links are read by codeunit 77523 (Https_2048) |
| `tests/al-language-xapp-w` | `4a2b3c20-4e5f-4d10-9a1b-000000000004` | Probe Order Charlie | Banana Probe Publisher | 50287 | O | the same as S; its manifest links are read by codeunit 77523 (UpperNonAsciiBlank_2048) |
| `tests/al-language-xapp-y` | `2a2b3c40-4e5f-4d10-9a1b-000000000002` | Probe Order Alpha | Cherry Probe Publisher | 50288 | O, S (so a walk with dependencies first differs from the plain order) | the same as S; its manifest links are read by codeunit 77523 (Blank_250) |
| `tests/al-language-tx-t` | `b0000000-0000-4000-8000-000000000001` | AL Language TX T | Probe Publisher | 65003-65037, 65135-65141, 65199, 65223, 65253-65254, 65256-65257, 65259-65261, 65263-65267, 92300-92310 | nothing else than the platform apps | the tables of the cross-app table extension order probe (Log, Set, Val, bulk tables) and the log codeunit; the test app depends on T only (`tests/al-language/table-objects/extensions/cross-app-order/`); tables C0 to C6 and the log codeunit for the count cells; tables and extensions of the names-against-ids cells (`TxNameTests.al`) |
| `tests/al-language-tx-s1` | `c1000000-0000-4000-8000-000000000002` | AL Language TX S1 | Probe Publisher | 65049-65058, 65111, 65113, 65116, 65119, 65122, 65125, 65128, 65130, 65132, 65143, 65146-65148, 65150-65151, 65153-65155, 65157, 65159, 65163, 65165, 65167, 65169, 65171, 65268-65269, 65271-65273, 92311-92314, 92316, 92318-92320, 92322-92323, 92325-92327 | T | table extensions of T's tables with all triggers and an ascending-id peer of S2 (`tests/al-language/table-objects/extensions/cross-app-order/`); three or fewer extensions per count-cell table and a subscriber codeunit; tables and extensions of the names-against-ids cells (`TxNameTests.al`); its manifest links are read by codeunit 77523 (Https_249) |
| `tests/al-language-tx-s2` | `d2000000-0000-4000-8000-000000000003` | AL Language TX S2 | Probe Publisher | 65059-65068, 65112, 65114, 65117, 65120, 65123, 65127, 65129, 65131, 65133, 65144, 65149, 65152, 65156, 65158, 65160-65162, 65164, 65166, 65168, 65170, 65172, 65252, 65255, 65258, 65262, 65270, 92315, 92317, 92321, 92324 | T | table extensions of T's tables, the second app of the base order and the app Z depends on (`tests/al-language/table-objects/extensions/cross-app-order/`); three or fewer extensions per count-cell table and a subscriber codeunit; tables and extensions of the names-against-ids cells (`TxNameTests.al`); its manifest links are read by codeunit 77523 (Https_250) |
| `tests/al-language-tx-e` | `c3000000-0000-4000-8000-000000000004` | AL Language TX E | Probe Publisher | 65091-65094 | T | extensions of the bulk tables of T (delete and modify all) (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (Https_251) |
| `tests/al-language-tx-sub` | `c5000000-0000-4000-8000-000000000006` | AL Language TX SUB | Probe Publisher | 65099-65108, 65145 | T | subscribers of the table events of T's bulk tables (`tests/al-language/table-objects/extensions/cross-app-order/`); subscribers of the count-cell tables; its manifest links are read by codeunit 77523 (HttpsUpper_249) |
| `tests/al-language-tx-r` | `c7000000-0000-4000-8000-00000000000a` | AL Language TX R | Probe Publisher | 65069-65070 | T | an extension of two of T's tables; Q depends on it (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (HttpsUpper_250) |
| `tests/al-language-tx-q` | `a2000000-0000-4000-8000-00000000000b` | AL Language TX Q | Probe Publisher | 65074-65075 | T, R | an extension of two of T's tables, depends on R and has the lower app id of the two (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (HttpsUpper_251) |
| `tests/al-language-tx-w` | `e5000000-0000-4000-8000-00000000000c` | AL Language TX W | Probe Publisher | 65084-65085 | T | an extension of two of T's tables, the highest id of the layout (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (Http_249) |
| `tests/al-language-tx-v` | `0d000000-0000-4000-8000-00000000000d` | AL Language TX V | Probe Publisher | 65079-65080 | T | an extension of two of T's tables, the lowest id of the layout (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (Http_250) |
| `tests/al-language-tx-z` | `a0000000-0000-4000-8000-000000000008` | AL Language TX Z | Probe Publisher | 65089 | S2 | depends on S2 alone, has the lowest app id of S2's dependents and extends nothing (does it move S2) (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (Http_251) |
| `tests/al-language-tx-zx` | `b3000000-0000-4000-8000-00000000000e` | AL Language TX ZX | Probe Publisher | 65110, 65115, 65118, 65121, 65124, 65134 | S2, T | table extensions of tables K0 to K8 of T: what makes an app a root of the extension order (extends this table with a field only, declares only some triggers, extends another table only); app id below S1, depends on S2 (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (HttpUpper_249) |
| `tests/al-language-tx-ms` | `c9000000-0000-4000-8000-00000000000f` | AL Language TX MS | Microsoft | 65126 | T | an extension of table K6 of T in an app with publisher Microsoft and an app id between S1 and S2 (does the publisher move it) (`tests/al-language/table-objects/extensions/cross-app-order/`); its manifest links are read by codeunit 77523 (HttpUpper_250) |

CI publishes the fixture, O, S, X, W, Y (the order-rule apps, before A, on purpose: their subscribers write only into O's table), A, D, B, C, N, T, E (the `test-onprem` job then G, H, J and K), P, Q, R, U, V, Xliff DeAt, DeDe, De, Both, M, F and then the main test app (D right after A, before B, on purpose; N, T, E, P, Q, R, U, V and the four Xliff apps after C, before the main test app; M and F last of the fixtures, on purpose) (`app_dirs` of every job in `ci.yml` that compiles `al-language`, and `$apps` in `nightly-windows.yml`). A change to one of these apps is a change to a dependency app, so the pull request gets a full run.

**The ids, names and publishers are fixed on purpose.** The cross-app subscriber order probe (`tests/al-language/events/subscriber-order/`) needs every candidate rule to predict another order of the four apps A, B, C and the main app (M):

| Rule | Order of the apps |
|---|---|
| dependency and publish order | A B C M |
| app id as text | C M B A |
| app id as the bytes of `Guid.ToByteArray` | B A M C |
| app id as a SQL Server `uniqueidentifier` | A C B M |
| app name | M A B C |
| publisher, then name | M A C B |

Each reversed order differs from all of these too. Each app has two object id blocks that interleave with the other apps' blocks, so an order by object id alone (ignoring the app) is also told apart. Do not change an app id, name or publisher, and do not move an object to another block, without redoing that table.

**Adding a cross-app case.**

1. Put the objects the other apps need into the app that fits the dependencies (A for a base object, B for an extension of A, C for an extension of B without the fixture). Use the free ids of that app's blocks; a new block needs a range outside every other app's `idRanges` (free today: none in 61170-61199 and 61350-61399; take a new range outside every app).
2. Put the test into the main test app, as for any other test. It can name objects of A, B and C.
3. A cross-app case that must not compile goes into `tests/must-not-compile/cases/` with `// @depends AL Language XApp A,AL Language XApp B` (the names of the corpus apps the case app depends on; see `tests/must-not-compile/README.md`). To check it locally, compile the fixture, A, B and C first and put their `.app` files into the `--symbols` folder.
4. A new app is a bigger change: give it an id range outside every other app, add it to `app_dirs` of every job in `ci.yml` that compiles `al-language` (before `tests/al-language`), to `$apps` in `nightly-windows.yml`, to `CORPUS_DEPENDENCIES` in `.github/scripts/check-must-not-compile.py`, and to the tables above. Tell al-runtime-rs: its corpus runner loads the corpus apps by folder.

---

## Support app

`tests/al-language-support` ("AL Language Coverage Tests Support", app id `3f6a9c52-8d1e-4b7a-9c40-5e2b7d1a6f38`) holds fixtures that more than one test app uses: tables, codeunits, pages, reports and layout files that tests only call. It has no test codeunit, no install or upgrade codeunit, no permission set and no event subscriber. It depends on System Application, Base Application, XApp A and XApp C. `tests/al-language` depends on it, and so does every other test app that names one of its objects (AL needs a direct dependency; the compiler reports AL0185 otherwise).

- **Ids, names and file paths below the folder are unchanged** by the move. A mixed file was split by object.
- **Its publisher is "AL Language Support", not "AL Language".** Tests count the installed apps of the publisher "AL Language" (R7169 reads `NAV App Installed App`); a second app with that publisher would change the counts. `support-app.py check` fails when the two publishers are equal.
- **It compiles alone.** CI runs `python3 .github/scripts/support-app.py check --repo .`: no object of the support app may name an object of `tests/al-language`. When it does, move that object too, or keep both in `tests/al-language`.
- **A test that reads an app identity keeps its objects in its own app.** A test that asserts an object has the same `App Runtime Package ID` (or module id) as a table of `tests/al-language` fails when the object moves to the support app. `support-app.py check` lists every test that reads such an identity (`App Package ID`, `App Runtime Package ID`, `GetCurrentModuleInfo`) and names an object of the support app ("app identity pin"). Keep that object in `tests/al-language`. If you read the test and it does not compare the object's app with another app, add the pair to `.github/restructure/identity-reviewed.tsv` with the reason.
- **What stays in `tests/al-language`** (`python3 .github/scripts/support-app.py members --repo .` prints every object with the reason): test codeunits, install, upgrade and test runner codeunits, permission sets and entitlements, extension objects, and any object a test could see differently once it lives in another app (a test that asserts the app name, a call stack frame or its line number, the install or subscriber order, or the app's own dependency list), and any object a translation file has a unit for (BC resolves the translation through the app that owns the object).
- **Which objects live there.** An object moves into the support app when test files of at least two chapters (top folders of `tests/al-language`) name it, or when a dependent test app names it. A subject that only one chapter uses stays beside its tests. Everything a moved object names moves with it, so the support app compiles alone. The shared objects keep the folder they had below `tests/al-language` (for example `codeunits/`, `errors/`, `_fixtures/`). A support file may hold only the moved objects of a file that was split by object.
- **Keep-back rules.** An object that qualifies still stays in `tests/al-language` when a test could see a different result after the move. `support-app.py members` prints the reason for every kept-back object. The rule names are:
  - `subscribers`: the object has an automatic event subscriber (its place in the subscriber order would change).
  - `translation`: a translation file of the app has a unit for it.
  - `app-name`: a test file names the object in a literal that also names an app, or names an app and uses the object.
  - `call-stack`: a test file has a call stack frame text that names the object.
  - `lines`: a test file that stays keeps code that asserts a frame with a line number.
  - `order`: a test file tests an order (install or subscriber order) and names the object in a literal.
  - `dependency-list`: a dependent app that reads its own dependency list would gain a dependency.
  - `names a kept-back object`: the object names another kept-back object, so it stays too.
- **Adding a shared object.** Put the new file in `tests/al-language-support`, in the same folder it would have in `tests/al-language`. Give it an id that is unique for its object type and inside an `idRanges` entry of the support app's `app.json` (`check-object-ids.py` fails otherwise). Do not move a test codeunit, an install, upgrade or test runner codeunit, a permission set, an entitlement, a profile or an extension object. Then run `python3 .github/scripts/support-app.py check --repo .` (no object of the support app may name an object of `tests/al-language`) and `python3 .github/scripts/support-app.py members --repo .`. If `members` lists your object as kept back, or lists an object that your new object names, keep both in `tests/al-language`. If a test app other than `al-language` names the object, add the support app to its dependencies.
- **Which apps depend on it.** Try Writes depends on the support app instead of `al-language`, so its CI job no longer publishes `al-language`. OnPrem, OnPrem DotNet, Test Libraries, Install Session and Login Session still depend on `al-language` and also list the support app, because AL needs a direct dependency for every app whose objects a test names. Implied Application names no moved object: it keeps its own copy of the observer (`IA Observer`, codeunit 62821) because it asserts its own dependency list, so it cannot declare one more dependency. OnPrem DotNet cannot drop `al-language`: a test there asserts the declaring app id of ALT Universal.
- **The main app lists the support app as a dependency.** The test of the main app's own module info asserts its dependency list (10 entries since the support app).
- **CI order:** the support app is published after XApp F and right before `tests/al-language` in every job that compiles `al-language`, and in `$apps` of `nightly-windows.yml`.
- **The shared trace.** Codeunit 53001 `SH Trace` (with table 53001 `SH Trace Entry`, written only after `WriteTable(true)`) is the one log for tests that need to see the order of calls: `Reset()`, `Add(line)`, `Joined()` (`a;b;`), `Take()` (joined, then emptied), `SetSeparator(sep, between)` (another format until the next `Reset()`), the log member names `Get()`, `Dump()`, `Text()` (joined, kept), `Clear()`, `Wipe()` (lines only), `Count()`, and `SetAnswer`/`Answer` for a trigger that returns what the test says. It keeps lines in memory, so they survive `asserterror`. A test that needs a log uses it and calls `Reset()` first; it does not add a private log codeunit or log table (object consolidation track, corpus issue). An object a test can see by identity (its name in an error text or literal, its id, subscriber order, a call stack, line numbers, a translation) keeps its own log. A test file with a second log uses codeunit 53002 `SH Trace 2` for it: the same lines, format and member names, plus a mode that a subscriber or handler reads (`SetMode(n)`, `Mode()`, `GetMode()`). AL has no overloads, so its `Reset` takes the mode: `Reset(n)` empties the lines and sets the mode, `Reset(0)` is a trace with no mode. A third log in one file uses codeunit 53003 `SH Trace 3`, which is `SH Trace 2` again (same members, `Reset` takes the mode). A fourth log in one file keeps its own codeunit.
- **Test selection:** a change to an object of the support app selects the test codeunits that name it (`SUPPORT_APPS` in `select-tests.py`); a change to `app.json` of the support app is a full run. Every other dependency app stays a full run.

---

## Version-gated tests (preprocessor directives)

Tests that rely on APIs only available from a specific BC version must be wrapped in a preprocessor guard:

```al
#if BC28PLUS // XYZ overload added in BC 28
[Test]
procedure Record_NewBC28Feature_Works()
begin
    Initialize();
    // ...
end;
#endif
```

The CI matrix defines these symbols per version:

| Symbol | Meaning |
|--------|---------|
| `BC27PLUS` | Available from BC 27.0 onwards (always defined) |
| `BC28PLUS` | Available from BC 28.0 onwards |
| `BC29PLUS` | Available from BC 29.0 onwards |
| `LT_HELD_BCLINUX_HTTP_PROMPT` | The tier asks the outbound HttpClient approval prompt (every sandbox leg); the test binds an Allow Once handler |

The guard comment must explain **why** the guard exists — which API or behavior changed.

If you are writing a test for a feature available in all supported BC versions (27.5+), **no guard is needed**.

---

## Out-of-scope features

Features that are not available in BC Cloud each get **exactly one** negative test:

```al
[Test]
procedure File_Open_CloudSandbox_Throws()
// CLAIM: File.Open throws in a BC Cloud tenant.
begin
    Initialize();

    asserterror SomeFile.Open('test.txt');
    Assert.ExpectedError('');
end;
```

- Place in `tests/al-language/out-of-scope/`
- Name: `<Type>_<Method>_CloudSandbox_Throws`
- Do not add more than one test per out-of-scope surface area

Out-of-scope features: `File.*`, `HttpClient`, `File.Upload` / `File.Download`, SMTP, OData/SOAP calls from AL, background job scheduling, report rendering to PDF/Word/Excel, printing, `DotNet` interop.

---

## Coverage gaps

The working backlog for expanding language coverage lives in [docs/al-language-coverage-gaps.md](docs/al-language-coverage-gaps.md).

Use that document to pick the next AL surface to add before writing tests.

---

## Local development

You need a running BC on Linux container. See [StefanMaron/MsDyn365Bc.On.Linux](https://github.com/StefanMaron/MsDyn365Bc.On.Linux) for setup.

```bash
# Start BC (from bc-linux repo)
cd ~/Documents/Repos/bc-linux
docker compose up -d --wait

# Compile, publish, and run all tests
cd tests/al-language
al-compile && bc-publish && python3 run-bc-tests.py

# Run a single codeunit by ID
python3 run-bc-tests.py --ids 60100

# Run only tests in a specific ID range
python3 run-bc-tests.py --ids "60100..60199"
```

Default local credentials: `BCRUNNER` / `Admin123!`

To compile with `alc` directly and trust the result, run it through `scripts/check-alc-output.sh`
(for example `scripts/check-alc-output.sh alc /project:. /packagecachepath:pkgs /out:out.app`).
`alc | grep ': error'` can call a broken build clean: errors can print at column 0, and an empty
package cache can fail with no diagnostics. The script requires the start and end lines, exit
code 0, and no `error ALnnnn` line in either shape.

---

## Running CI locally

Open a pull request and GitHub Actions runs every BC leg, no self-hosted runner required. A pull request runs only the test codeunits its change can affect (see [Test selection in CI](#test-selection-in-ci)). Master runs all of them on a schedule (nominally four times a day, often later), not on every merge (see [Scheduled full runs](#scheduled-full-runs)). Check the [Actions tab](https://github.com/StefanMaron/BusinessCentral.AL.Language.Tests/actions) for results.

You can also trigger a single-version run manually via **Actions → AL Language Test Suite → Run workflow** and entering a specific BC version.

---

## Test selection in CI

The "Run AL tests" step of a full `al-language` leg takes 70 to 100 minutes of tests per BC version (spread over several shards, see "Shards in CI"). So a pull request runs only the test codeunits that its change can affect. Every app is still compiled and published in every shard that runs, and the required check names stay the same.

### What runs on a pull request

`.github/scripts/select-tests.py` compares the pull request with its base branch. For each test job in `ci.yml` it selects:

- every test codeunit declared in a changed file;
- every test codeunit that uses an object the change touches, directly or through other objects. A codeunit uses an object when its source code names the object by name or by id (an object's own id and name in its header do not count). Every number in the code counts as an id, except the id in the declaration of a field or an enum value and a number that is compared with a character of a text (`Code := Value[i]; if Code = 65534 then`). A changed extension object (`tableextension`, `pageextension`, `enumextension`, `reportextension`) also counts as a change to the object it extends;
- for a changed file that is not AL code (a report layout, an add-in script), the objects that name the file, and the test codeunits that use those objects.

An object the change touches is one whose code changed. An object in a changed file whose code is the same before and after (comments and line breaks do not count) is not one, unless the file's `namespace`, `using` or `#define` lines changed. If only comments changed in a file, the test codeunits that use its objects run.

#### Event subscribers

A subscriber runs when its publisher raises the event. So a test codeunit that uses the publisher also uses the subscriber, and the selection follows that path too:

- An automatic subscriber (the default `EventSubscriberInstance`) to an object of the test apps selects the test codeunits that use that publisher object, directly or through other objects. For example, a subscriber to the `OnAfterModifyEvent` of a table the same change adds selects the tests that use that table. The second argument of the attribute is only a number: `ObjectType::Codeunit, Report::"X"` means the codeunit with the id of report X. The selection then takes the tests that use report X and the tests that use that codeunit. When the test apps hold no codeunit with that id, the subscriber can run in any test.
- A manual subscriber (`EventSubscriberInstance = Manual`) runs only after `BindSubscription` on an instance of its codeunit. It selects the test codeunits that use the subscriber codeunit, whatever its publisher. A manual subscriber that is also `SingleInstance = true` stays bound into later test codeunits, so it is treated like an automatic one.
- A subscriber that the change does not touch still counts when the change touches an object it uses: the test codeunits that use its publisher run.

Each leg also runs one small test codeunit that every BC version builds (the summary calls it the sentinel): its declaration and at least one `[Test]` procedure are outside every `#if`; an `#if` inside a procedure does not matter. An app without such a codeunit runs all its test codeunits; the other apps are not affected. The test workflow fails a leg that ran no test at all, and a selected codeunit can be compiled out on an older BC version. A codeunit outside the job's `codeunit_range` is never selected, and neither is a `Subtype = Test` codeunit without a `[Test]` procedure.

The summary of the `prepare` job lists every selected codeunit and the reason it was selected, or the reason for a full run.

### When everything runs

Every test codeunit runs when one of these is true:

- The run is a scheduled run of master (see "Scheduled full runs"), or a manual run without `select_base` and without `select_codeunits`.
- The pull request comes from `al-runtime-rs-staging` (a corpus bump).
- The pull request has the label `full-run`.
- The change touches one of these:
  - a file under `.github/` (workflows and the scripts CI runs), except the Windows nightly's own files ("No BC leg reads the files" below). Three exceptions. First, a script that only checks or reports (the one list `CHECK_ONLY_SCRIPTS` in `select-tests.py`: the `test-*.py` self-tests, the checks of the job `object-ids`, `facts.py`, `compare-results.py` and the nightly's result scripts). A pull request that changes only such scripts (and files that no leg reads, nothing under `tests/`) runs the sentinels only, and the checks and self-tests run in their own jobs. A script that is not on the list, one a leg calls (`slim-app.py`, `ci-shards.py`, `provenance.py`, `run-artifacts.sh`) and `select-tests.py` itself stay a full run. `test-select-tests.py` fails when a listed script is read by `bc-leg.yml` or by a test or prepare job of `ci.yml`, or loaded by an unlisted script. Second, a change to `ci.yml` that edits only the values of `codeunit_range` lines (a "CI range edit") is selected as usual, plus every test codeunit the edit brings into its job's range. Third, a change to `ci.yml` that adds, removes or edits only lines of the form `tests/al-language-isolation-probe <ranges> [runner id]` in the `WS_TEST_APPS` list of the job `test-webservice`: that job runs one `RunTests` call per line and the step `webservice` of the job `prepare` runs it for every change to `ci.yml`; no other job reads the isolation probe app. Together with an edit of `codeunit_range` values it is the same: selected as usual. A list line of another app, a comment, another key or a line of that form in another job next to it means a full run. Any other line changed in `ci.yml`, a comment included, means a full run;
  - an `app.json`, the symbols in an app's `.alpackages/` folder, or an app's resource folder (`NavApp.ListResources` sees every resource);
  - a dependency app, except for the additions below: an app in `app_dirs` of a job and in no job's `test_app_dirs` (the fixture app `tests/al-language-internals-fixture` and the cross-app fixtures `tests/al-language-xapp-a`, `-b`, `-c`, `-d`, `-n`, `-t`, `-e`, `-m` and `-f`; the other apps depend on the fixture and on A, B and C);
  - an event subscriber that can run during any test, when the change touches it, removes it, or touches an object it uses. That is an automatic subscriber whose publisher is:
    - not an object of the test apps (a platform, System Application or Base Application object, for example `Global Triggers`, `Company Triggers`, `Caption Class`, or a table event of `Customer`);
    - an install or upgrade event (the event name contains `Install` or `Upgrade`);
    - an object of the test apps that more than 40 test codeunits use. Shared fixture publishers such as `ALT Triggered` or `ALT Event Publisher` are used by more than 250; a subscriber there changes the behavior of many unrelated tests;
    - named the same as a Microsoft object in the symbol packages, so the scan cannot tell which one is meant. The prepare job has no symbol packages, so it reads the names of the Microsoft objects from the platform zip of each BC build of the matrix (`ms-object-names.py fetch`: range requests for the eight Microsoft apps the corpus depends on, about 150 MB per build, names only), cached by `actions/cache` under the builds, so a run hits the cache until Microsoft ships a new build. When the names cannot be read (the download failed, an app is missing from the artifact) and the tree has no packages, every such subscriber runs in any test;
    - written in a way the scan cannot read;
  - an `Install` or `Upgrade` codeunit that uses an object the change touches;
  - a codeunit with `Subtype = Install`, `Upgrade` or `TestRunner`;
  - a permission set, permission set extension or entitlement;
  - a shared fixture file that the base branch already has: an edit, a deletion or a move (standing rule 3);
  - more than 50 files in the test apps;
  - a file outside the test apps that CI may read. These paths are known to be unused by CI and do not count: `docs/`, `scripts/`, `.claude/`, `tests/must-not-compile/`, Markdown files, `tests/al-surface*.json`, `v2-classification.json`, `.gitignore`, and apps under `tests/` that no job with a test selection builds (the isolation probe, which only the job `BC WebService` builds).
- The selection is uncertain: a changed object that no test codeunit uses (a test can still reach it through metadata, for example `AllObj` filtered on an id range), an AL file with no object the script can read, or a changed non-AL file that no object names.
- Nothing is selected, for example when a pull request changes only documentation.
- The selection script fails. It never fails the build.

To force a full run on a pull request, add the label `full-run` and then push a commit or use **Re-run all jobs**. **Re-run failed jobs** reuses the earlier selection.

### Changes that need no test, and what a dependency app may add

Two kinds of change are no full run although nothing is selected or the scan cannot follow the file:

- **No BC leg reads the files.** A pull request that changes only `tests/must-not-compile/` (read by the coverage-facts job and the self-tests, never by a leg; the slim app leaves the folder out), Markdown files, and files of an app under `tests/` that no job with a selection builds (the web-service apps and the isolation probe, whose job runs by the step `webservice` of the job `prepare`), and the Windows nightly's own files, runs the sentinels only. So do the `ci.yml` isolation probe line edits above, and the check-only scripts. Every leg still runs and reports success without starting BC, so the required check names stay green. The nightly's own files are the list `NIGHTLY_ONLY` in `select-tests.py`: `.github/nightly-windows/`, `.github/actions/nightly-windows*/`, `.github/workflows/nightly-windows.yml` and `.github/expected-failures/`. `test-select-tests.py` fails when `ci.yml`'s test or prepare jobs, `bc-leg.yml`, a script they reach or another workflow or action names one of them. An app that only the nightly publishes (a helper app or a test runner app) belongs in a folder of its own under `.github/nightly-windows/`, as `encryption-key` does; the object ID checks read it there too. A change of Markdown or `docs/` alone is still "nothing to select" (a full run). A `.py`, `.dev` or `al-surface` file under `tests/` next to them is not on this list and stays a full run.
- **A dependency app that only adds plain objects.** An added file of a dependency app is selected by reference, as for the support app, when every object in it is a codeunit (no `Subtype`), table, page, report, query, xmlport, enum or interface, and none has an `[EventSubscriber]`. A new non-AL file (a report layout) is selected through the objects that name it. The `app.json` of a dependency app may change in `idRanges` only, and only by adding ranges: the compiler and the object-id checks read them, no test does. Everything else in a dependency app stays a full run: an edited or deleted file, an install, upgrade, test or test runner codeunit, an extension object, a permission set, a subscriber, a new file in `.alpackages/` or a resource folder, a Markdown file, and any other key of `app.json` (dependencies, runtime, id, name, publisher, version). A new object that no test codeunit uses is a full run too ("the selection is uncertain").

### What a subset run can miss

- A test that depends on data an earlier codeunit left in the database. A full run executes all codeunits one after the other on one database; a subset run skips most of them.
- A reference the scan cannot see, for example an object id computed at run time.

The full run on master after the merge covers both, and so does the nightly full run.

### Running a selection by hand

A manual run (**Actions → AL Language Test Suite → Run workflow**) takes `select_base`, a commit or a branch. The run then selects the tests affected by what the branch changed since it left `select_base`: the diff from the merge base of the two to the branch (three dots, `select_base...branch`). Later commits on `select_base` do not count, so a branch cut from master stays a subset run after master and staging move on. To see a selection without running CI:

```bash
python3 .github/scripts/select-tests.py --base origin/master --head HEAD
python3 .github/scripts/select-tests.py --base origin/al-runtime-rs-staging --head my-branch
```

A manual run can also take `select_codeunits`: the test codeunits to run, as a JSON object with one entry per test app, for example `{"tests/al-language":"50010,50012..50015","tests/al-language-onprem":"60011"}`. The run then uses this list as it is and reads no diff; `select_base` is ignored. Ids are separated by `,` or `|`, and `lo..hi` is a range. The `prepare` job keeps only the runnable test codeunits of the job's `codeunit_range` (a range never adds a `Subtype = Test` codeunit without a `[Test]` procedure), lists the ids it dropped, and adds each app's sentinel. An app the input leaves out has nothing selected: its leg starts no BC container and reports success. An input that cannot be read, or that names an app no test job reads, means a full run. GitHub limits all inputs of one dispatch to 65,535 characters together; every test codeunit of the corpus written out one by one is about 20,000.

The corpus CI batcher of al-runtime-rs uses `select_codeunits`. It merges many branches into one run, and the merged diff usually has more than 50 files, so `select_base` would mean a full run. The batcher passes the union of the selections of each branch alone instead. To check an input by hand:

```bash
python3 .github/scripts/select-tests.py --head HEAD --codeunits '{"tests/al-language":"50010,50012..50015"}'
```

---

## Push that changes only comments

A push to a pull request that changes only comment text, trailing blanks or `.md` files does not run the BC test legs again, when an earlier head of the same pull request had every `BC ` job of its `ci.yml` run green. The step `skip` of the job `prepare` (`.github/scripts/skip-comment-only.py`) gives every leg no shard, so each leg reports success without starting BC, as a leg with nothing affected does. The summary of `prepare` says in one line why, and names the green run. The cheap checks (object ids, id ranges, coverage facts, cited runs, the script self-tests) are other jobs and always run. Any doubt means the tests run:

- The earlier head is found through the API (a commit of the pull request, a run of `ci.yml` for the same head repository and branch), never from a commit message. It must be an ancestor of the head, and no commit in between is a merge (master merged into the branch).
- **Every job of that run whose name starts with `BC `** must have ended in `success`: all legs (`BC <version>`, OnPrem, OnPrem DotNet, TestLibraries, TryWrites, HttpsUrls, GetUrl, WebService, Install Session, Login Session, Implied App), the required ones and the others, and their shards. A red, cancelled, unfinished, skipped or missing one means the tests run. Only the helper jobs inside a leg (a name with ` / ` that does not end in ` / test`: `slim_check`, `list_slim_results`, `slim shard`, `base_plan`) may be `skipped`, as they are in every green run. The check of a leg without a shard (`BC <leg> <version> / test`) and `BC WebService` also count when they are skipped: nothing in them was affected.
- A run that itself skipped its legs by this rule (its step "The BC legs were skipped (comment-only push)" succeeded) tested nothing and never counts. The search goes on to the older heads and compares the new head directly with one that was tested.
- **Line numbers are visible to tests** (Code Coverage `Line No.`, `line N` in call stacks, the same reason as the rule for the test selection below that comments change a file). So a `.al` file counts as unchanged only when every line stays on its line: the files are equal after every comment is blanked in place (`//` and `/* */` outside text literals and quoted identifiers), byte for byte, trailing blanks of a line excepted. An added or removed line, a comment line or a blank line too, is code and runs the tests; the text of a comment that stays on its lines may change. A comment on a `#if`, `#pragma` or `#region` line is code. A file that was added, deleted or renamed, and every other file type (`app.json`, `.yml`, `.py`, `.xlf`, `.rdlc`, `.txt`, `.tsv`), is code.
- A comment that a script reads as data (`// @expect`, `@from`, `@until`, `@target`, `@depends`, `@tags`, `singleinstance-shared-on-purpose`, `Cited CI runs`) counts as code, so changing one runs the tests.
- The label `full-run`, a corpus bump (`al-runtime-rs-staging`) and any API error also run the tests. A pull request from a fork works: the step only reads, with the read-only token.
- The script and `ci.yml` that decide come from the pull request's own merge checkout, as every workflow file does. A pull request that edits them is not trusted more than before: the edit is code (a `.py` or `.yml` file), so it runs the tests of the push that carries it, but the next push of that pull request decides with the edited script.
- Master that moved without a merge into the branch is not a reason to run. The skipped head is then not tested against the newer master, like every open pull request that is not pushed after master moves. The scheduled runs of master test the merged result.

Dry run on a pull request: `GH_TOKEN=... python3 .github/scripts/skip-comment-only.py decide --repo aldevtools/BusinessCentral.AL.Language.Tests --pr <n> --head <head sha>` prints the decision and writes nothing.

## Slim app in pull requests

Publishing the al-language app is most of a leg's time (about 24,000 objects). A pull request that gets a subset run (see above) therefore builds a **slim variant of the same app**: same `app.json`, id, name, publisher and id ranges, only fewer `.al` files. The leg first runs the slim app. When that run has failed tests and nothing else (every test has a result and no codeunit ended with an error, job `slim_check`), the leg is red at once and names them: the full app failed the same tests every time this was measured. To run the full app anyway, use "Re-run failed jobs". When the slim run fails in any other way (compile, publish, container, a codeunit that did not finish), or a shard ran no test, or a re-run fails, the same leg runs the full app and its result decides; the merge leaves the slim results out (job `list_slim_results`), which needs no delete, so a fork pull request works the same way. The merged JUnit of a slim success is stamped `app=partial`. A missed compile reference costs time (the full app runs). A dropped file with an effect the scan cannot see could make a slim run pass where the full app would fail. On a pull request nothing catches that later: master runs the full app for the main legs only, and the side apps get a slim `al-language` on master too (see "Side apps" below), so a side app test is checked against the slim app only.

`.github/scripts/slim-app.py` (self-test `test-slim-app.py`, config `.github/slim-app.json`) picks the files:

- **Seeds:** the `.al` files the pull request changed and the files of the test codeunits the selection picked.
- **Forward:** every file that declares an object a kept file names (by name or id), until nothing new is found.
- **Reverse:** an extension object of something a kept file names, and an automatic event subscriber of a kept publisher.
- **Always kept (global effect):** Install, Upgrade and TestRunner codeunits; permission sets, entitlements and profiles; an automatic event subscriber of a publisher outside the app (platform, System, Base Application) or one the scan cannot read; an extension object of a Base Application or platform object (Base Application code can reach it in any test, also by number); a file with an object the scan cannot read; everything under `_fixtures/`. The script prints the reason per file, and its self-test checks the classification on the real tree.

The unit is a file, not a folder: 20 of 29 top folders hold a file with a global effect, so a folder cut would keep nearly everything. Moving files between folders changes nothing here.

**Full app instead** (the same as master): any non-pull-request run, a full-run selection, a change to a CI file that the selection does not ignore, `app.json`, a shared fixture, any non-`.al` file of the app that is not a layout (`.docx`, `.rdl`, `.rdlc`, `.xlsx`: a layout of the app or of the support app counts as the `.al` files that name it, and one that no file names is a full run), a file outside the app (unless only the jobs of another test app build it, such as `tests/al-language-onprem`, or it is an `.al` file of the support app without a global effect: every leg publishes the support app whole), or a file with a global effect (head or base version), an object the run reaches that lists something of the whole app (the run starts from the selected codeunits and every object of the changed files, and follows what they use in the support app too; another object that is only in the same file as a reached one does not count): object metadata (`full_tokens` in the config), a system table such as Event Subscription, Field, Key or Table Relations Metadata (`full_tables`), or the number of a platform system table that lists the app or cannot be read (`platform_ids` in the config: 52 of the ids 2000000000 to 2000000999, measured on BC 27.5, 28.5 and 29.0 by the probe pull request 2304; every other platform table reads the same in a slim app), more than 400 seed files, a slim app of more than 60% of the files, and any error in the script. **Side apps.** The test apps that depend on `al-language` (OnPrem, OnPrem DotNet, Test Libraries, Install Session, Login Session, Implied Application, Subscriber Order, de-DE) get a slim `al-language` in every run, also on master (`slim-app.py side`, job `prepare`). Their seeds are the files that declare the objects the side app names; the closure and the always-kept files are the ones above. Which objects are asked for a listing follows from the kind of run: a pull request asks only the objects the run reaches, and every other run (a full master run) asks every object of their files, because it is the check on the slim runs of pull requests. A side app with a test that reads a listing of the whole app (a name of `full_tokens` or `full_tables`, a number of `platform_ids`) takes the full app, and so does every leg whose slim run fails. Why not move the named objects into the support app: tests of the side apps assert the owning app in permission error texts (`TableData 91936 LT Y24 Row Read: AL Language Coverage Tests ...`), so an object that changes its app changes the expected text. `python3 .github/scripts/slim-app.py side --apps tests/al-language-onprem` prints the files that force the full app.

**Reviewed reads.** `reviewed_reads` in `.github/slim-app.json` names files that read such a listing and get the same rows from a slim app, each with the sha256 of the file text and the reason. An edit ends the exception: the leg takes the full app and `test-slim-app.py` fails until a person checks the file again. A side leg (and a pull request's slim side leg) also fails when a `[Test]` of its test app in its codeunit ranges has no result (`slim-app.py tests`, job `test` of `bc-leg.yml`).

## Publish once

Publishing `al-language` and the apps before it took 22 to 37 minutes in every leg and shard (measured in 3 full master runs, 12-14 to 12-17: 1030 of 1662 shard job-minutes). The job `base` of `ci.yml` publishes them once per BC version, backs up the database (bc-linux `backup_database`) and uploads it as the artifact `database-base-<bc version>`. A job that passes `base_database` to `bc-leg.yml` restores that database (bc-linux `database_bak_artifact`), skips the publish of the base apps (`skip_publish_app_ids`) and publishes only the apps it lists after them.

- **Who uses it.** The `al-language` legs (main and company shards, the bulk of the publish time), Install Session, Login Session, Implied App, Subscriber Order and de-DE. The test app of the main legs, `al-language`, is the base's last app. After a restore, bc-linux's test runner would publish the test app again, and a restored `al-language.app` is not byte-equal to the shard's own build (the compiler writes a new package id into every build), so BC upgrades it (581 s, then HTTP 100 in the first try of this change). bc-linux skips that publish for a test app listed in `skip_publish_app_ids` when a database is restored (`--skip-publish`, bc-linux PR 288) and fails the job when the database has no installed copy of that app in that version. The shard then tests the restored copy, which is correct only while base and shard build the same commit (same run). A job's log shows "Not publishing al-language.app" and `apps_skipped` 15. OnPrem, OnPrem DotNet, TestLibraries, TryWrites and WebService publish themselves: they insert apps between the base apps (OnPrem, TestLibraries), use another compiler (OnPrem DotNet) or publish almost nothing (TryWrites, WebService).
- **Same database as before.** The base job has the inputs of the job `test` (apps, order, build, image, settings) and runs no test. A restoring job takes the compiled apps of the job `base` too ("Compile once" below) and publishes the base apps no more. Its own apps are published in the order of its `app_dirs` and `test_app_dirs`, as before.
- **The rule.** A job that uses the base lists the base apps first, in the same order (`ci-base.py check`, run by `test-ci-base.py`). To add an app to the base, add it to the job `base` and to every job that uses it, in that position.
- **When there is no base.** A pull request with a slim app (see below) has none: its legs publish the slim app themselves. In any other run a leg never publishes the base apps itself: when the job `base` of any BC version did not succeed, every leg that uses a base starts no shard and fails at once with a message that names the job (`ci-base.py check`). Until 2026-12-31 the shards published the apps themselves in that case, 60 to 140 minutes each, and about half hit the job limit (one attempt that day: 48 shards, 3792 publish minutes). A slim leg needs no base and still runs.
- **Re-run.** The backup stays 14 days, like the JUnit artifacts, so "Re-run failed jobs" works. It runs a failed base job first and then every leg that uses a base, of every version, because all of them need the job `base`. The job `base-cleanup` deletes it once every job that uses it passed.

### Compile once

The compile of `al-language` needs up to 4.6 GB. Every leg and shard did it next to SQL Server and BC on a machine with 16 GB, and some lost their machine. Now the job `base` uploads the apps it compiled as the artifact `compiled-apps-base-<bc version>`, and every job that waits for it uses them (`compiled_apps`).

- **No wrong app.** bc-linux (`compiled-app-cache.py`) names each app after a hash of everything its compile reads: the files of the app dir (app.json and layout files included), the compiler, the symbol packages, the compile command with the preprocessor symbols, and the same hash of every app it depends on. A job computes that hash itself and takes an app only when it is equal. Any other app is compiled.
- **An artifact, not a cache.** It lives in the run, so a pull request from a fork has it too, and no other run reads it. It counts for no cache quota and stays 14 days, for "Re-run failed jobs".
- **When it is missing.** The job prints the warning "compiled apps: artifact ... could not be used" and compiles everything. The line "compiled apps: N reused, M compiled (...)" at the end of the step "Compile AL apps" says what happened.
- **Jobs that still compile `al-language`:** `base`, and OnPrem, OnPrem DotNet and TestLibraries, which start next to it. They set `compile_first`: SQL Server and BC start after the compile. `ci-base.py check` (run by `test-ci-base.py`) demands that of every job that lists `al-language`, and `compiled_apps` of every job that uses the base.
- **A pull request with a slim app** has no job `base`: each of its shards compiles the slim app, and BC starts after that compile where the job sets `compile_first`.

## Shards in CI

Each test job of `ci.yml` (one test app on one BC version, a "leg") calls `.github/workflows/bc-leg.yml`. That workflow runs the leg in one or more shards, each in a BC container of its own, and then merges their JUnit. The `al-language` legs run in the shards of `.github/ci-shards.json` (unit shards in a full run: BC 27.5 and 29.0 eight, 28.5 six) plus the company shards (six, five and six); the other test apps run in one.

- **Check names.** The leg "BC 29.0" has the checks `BC 29.0 / shard 1 of 3 / test` to `BC 29.0 / shard 3 of 3 / test` and `BC 29.0 / shard company 1 of 3 / test` to `BC 29.0 / shard company 3 of 3 / test`, one per shard, and `BC 29.0 / test`. The last one is the job that merges and reports; it is the check the master ruleset requires. It fails when any shard failed or was cancelled.
- **Artifact.** Each shard uploads `junit-test-results-<bc version>`. The merging job merges them (also when there is only one), adds the provenance of each codeunit (see "BC build and result provenance"), uploads the result under the same name and deletes the shards' artifacts, so each leg still has one artifact with one JUnit file. After **Re-run failed jobs**, the merge takes the earlier merged file and replaces the codeunits of the re-run shard.
- **Company shards.** A test codeunit that copies, creates, renames, deletes or locks a company runs in a company shard, never beside the other codeunits (issue 1919). `ci-shards.py` finds these codeunits in the source on every run: code that calls `CopyCompany`, runs the Copy Company report, or inserts, modifies, renames, deletes or locks a `Record Company` that is not temporary, directly or through any object under `tests/` that it names. So a new company test needs no list entry and cannot land in a normal shard. `python3 .github/scripts/ci-shards.py company --app tests/al-language` lists them. Why: a company operation creates or drops one table per table of the app in one transaction and takes 100 to 600 s in CI. In a normal shard they failed at random ("Transaction was rolled back by the server", "An unexpected error occurred after a database command was cancelled", "a record in table 'Company' is being updated in a transaction done by another session"), and they were half of each leg's test time, which pushed their shards to the 100-minute job limit. SQL Server also ran out of memory in them: every copy creates a table per table of the app, and after 12 to 18 company operations in one container the next `CREATE TABLE` failed with SQL error 701 ("insufficient system memory in resource pool") at bc-linux's default cap of 2048 MB. So the al-language leg sets `sql_memory_limit_mb: 4096` (`ci.yml`, passed on by `bc-leg.yml`). `.github/ci-shards.json` holds the company shard boundaries under `company`; an app without them runs its company codeunits in one company shard.
- **Shard ranges.** A shard is a range of codeunit ids. `.github/ci-shards.json` holds the first id of each shard per BC major. The ranges are balanced by the wall time of each codeunit in a full master run, timed within the container it ran in (a company shard runs at the same time as the normal shard of the same ids). A new codeunit falls into the shard of its neighbours, so adding tests needs no edit there.
- **Neighbours of one file stay together.** A shard never starts between two test codeunits of one file that are neighbours in id order. Such codeunits may depend on each other: a container runs its codeunits in id order, and a setup codeunit can commit state that the next codeunits of its file read (the SQFI NumberSequence probe), or a writer codeunit can leave rows for its reader (`OnRunDeleteCarry.al`). `measure` cuts only between files, and `test-ci-shards.py` fails when a boundary in `ci-shards.json` splits such a pair, also one edited by hand.
- **How many, and when to measure again.** Aim for at most 30 test minutes per shard. Why 30: the job limit is 100 minutes (`timeout_minutes` in `ci.yml`), a shard that restores the base database of its BC version spends up to 32 minutes before its first test (master run 51988572078) and up to about 55 on a slow machine, and 15 minutes are the reserve. A leg whose base database failed runs no shard, so look at the job `Base database` first. Do not raise the timeout when a shard nears it. When a shard's job passes about 70 minutes (see the "Run AL tests" step of each shard), measure again from the JUnit files of a full master run. Two commands, because a full run uses both: `measure-units` for the unit shards (`--shards`, per major `--shards-for`; it has no minute budget, so compare the measured minutes) and `measure --max-minutes 30` for the company shards. `measure` also rewrites the id spans under `apps`, which only the nightly Windows run uses now; copy just `company` from a scratch file when those should stay. Several artifacts of a run share one name, so download the al-language one by id (the large one):

  ```bash
  gh api 'repos/<owner>/<repo>/actions/runs/<run id>/artifacts?per_page=100' -q '.artifacts[]|"\(.id) \(.name) \(.size_in_bytes)"'
  gh api repos/<owner>/<repo>/actions/artifacts/<artifact id>/zip > 27.5.zip   # unzip each into /tmp/junit/junit-test-results-<version>/
  cp .github/ci-shards.json /tmp/used.json   # the file that run used: its shards ran at the same time
  python3 .github/scripts/ci-shards.py measure --max-minutes 30 --app tests/al-language \
    --file .github/ci-shards.json --sharded-by /tmp/used.json --source 'master run <run id>' \
    --junit 27=/tmp/junit/junit-test-results-27.5/junit-al-language.xml \
    --junit 28=/tmp/junit/junit-test-results-28.5/junit-al-language.xml \
    --junit 29=/tmp/junit/junit-test-results-29.0/junit-al-language.xml
  # the unit shards: the same arguments, `measure-units --shards 7 --shards-for 28=5` instead of `measure --max-minutes 30`
  ```

- **Unit shards.** They are on because `.github/ci-shards.json` has a `units` entry. `ci-shards.py measure-units` packs the chapters (the first folder below the app; two for `datatypes`, `objects` and `pages`) into N shards by the measured wall time; `plan` then gives each shard the ids of its chapters. A full-run shard whose chapters read no listing of the whole app (the rule of the slim app above) also gets `seeds` (in a run that is no pull request, "read no listing" is asked per file: every object of a file the run reaches counts): the leg's `slim_seeds_b64` is `per-shard`, and the shard publishes only the `al-language` files its tests reach. Any other shard publishes the full app. A new chapter joins the shard with the fewest chapters. Chapters named under `units_apart` in `ci-shards.json` (now `objects/permissionset`: its Y93 probe needs a session where Format Address is not loaded yet) run together in one extra shard after the packed ones. Measured on master run 51988572078: the chapter `objects/page` alone takes 37 minutes on BC 28.5 (28 on 27.5, 25 on 29.0), so more than 5 packed shards do not shorten the longest 28.5 shard.

- **Cost.** Each shard compiles and publishes every app again. A full run holds 39 al-language shards (8 + 6 + 8 unit shards, 6 + 5 + 6 company shards), and each is a BC container. The TestLibraries legs start when the OnPrem legs are done. History: with two normal and two company shards per version, master run 49085348360 (2026-12-13) ran 65.6 minutes of tests in BC 27.5 shard 1 (a 97-minute job) and 52.8 in BC 28.5 shard 1; on PR run 49042860087 BC 27.5 shard 1 hit the 100-minute limit.
- **Subset runs.** In a run with a test selection (a pull request, or a dispatched run with `select_codeunits` or `select_base`), a leg whose app has nothing affected (its selection is the sentinel only) starts no shard and takes no runner: its check (`BC OnPrem 29.0 / test`) ends as `skipped`, which the ruleset counts as passed. An app with at most 250 selected codeunits runs them in one shard, plus the sentinel (`SINGLE_SHARD_MAX` in `ci-shards.py`; each shard costs 9 to 14 minutes of setup before its first test, and 250 codeunits are about 5 minutes of tests). A larger selection runs, per shard range, the selected codeunits of that range plus the sentinel; a range with no selected codeunit does not start. Selected company codeunits run in their company shards; when nothing else is selected, the sentinel runs with them.

To see the shards of a run without CI:

```bash
python3 .github/scripts/select-tests.py --base origin/master --head HEAD --json /tmp/sel.json
python3 .github/scripts/ci-shards.py plan --ci-yml .github/workflows/ci.yml --file .github/ci-shards.json \
  --event pull_request --selection /tmp/sel.json --versions '{"include":[{"bc_version":"29.0"}]}'
```

## BC build and result provenance

al-runtime-rs takes the JUnit files of a green master run as its oracle. These files now say which BC build produced each result, and a green master run writes a manifest of its results.

- **One build per version and run attempt.** The `prepare` job resolves the BC build of each version once (`provenance.py resolve`). For a short version like `27.5` it takes the newest `27.5.x` build from Microsoft's index file, the same way bc-linux does: the released storage, and the insider storage only when the released index was read and has no build of the minor. A read error is retried; it never moves the run to an insider build. A full build like `28.5.54151.58194` is used as it is. Every leg and shard of the run gets the same `bc_artifact_url` from the matrix; the matrix also carries `bc_build` for the job summary and the manifest. Before, each shard resolved the newest build on its own, so two shards of one run could run different builds when Microsoft published a build during the run. The job summary of `prepare` lists the builds. When a version has no build in either index, `prepare` fails and no BC container starts. **Re-run failed jobs** keeps the builds of the first attempt. **Re-run all jobs** resolves again, so one attempt can run another build than the attempt before it. A codeunit that keeps the stamp of an earlier attempt must name the same build, or the merging job fails.
- **The BC 29 pin.** `PINNED` in `provenance.py` holds the artifact URL that every `29.x` version uses, with the reason (#561). It used to be written into each test job of `ci.yml`.
- **Provenance in the JUnit file.** The merging job of each leg (`bc-leg.yml`) gives every `<testsuite>` (one per codeunit) a `<properties>` element (`provenance.py stamp`):

  | Property | Value |
  |---|---|
  | `source_run` | the run that ran the codeunit on BC |
  | `source_attempt` | the attempt of that run in which the merging job first wrote the codeunit |
  | `source_commit` | the commit of that run; on a pull request run, the temporary merge commit GitHub made for it |
  | `bc_build` | the full BC build, taken from the artifact URL the leg's shards ran |
  | `app` | `full`: the run published the full `al-language`; `partial`: a slim one (a pull request's subset run, or a side app) |

  After **Re-run failed jobs**, a codeunit that the earlier attempt stamped keeps its stamp; a codeunit of a re-run shard gets the new attempt. The test results and the timestamps do not change.
- **Results manifest.** When every leg of a full master run succeeded (push runs of master wrote it too, until 2026-12-02), the job `manifest` writes `results-manifest.json` and uploads it as the artifact `results-manifest` (`provenance.py manifest`). It names the run, the attempt, the commit and, per BC version, the build, the artifact URL and, per leg, the number of codeunits. The job fails when a leg has no JUnit file or no codeunit, or a codeunit lacks this run's provenance (run, commit, `app` full) or names another build. The legs of the side apps (jobs whose `slim_seeds_b64` reads `slim_side`) run against a slim `al-language` on every run, so for them `app` `partial` counts too. The manifest of a full run has `base_run` null. The job "Nightly comparison" of the full master run adds the comparison to it (see "Scheduled full runs"). Pull request runs and dispatched runs with an input do not write a manifest.
- **When a manifest counts.** Only for the run's latest attempt, and only when the run's conclusion is success. A later attempt (**Re-run all jobs**, or a re-run of one job) replaces the legs' JUnit files; when it ends red, the job `manifest` is skipped and the manifest of the earlier attempt stays. Every reader checks this with `provenance.py check-manifest --manifest results-manifest.json --run-json run.json`, where `run.json` is `gh api repos/<repo>/actions/runs/<run id>`.
- **Downloads.** The merging job and the job `manifest` download the run's artifacts with `.github/scripts/run-artifacts.sh`. A download that answers HTTP 404 is skipped only when the artifact itself is gone, that is when `gh api repos/<repo>/actions/artifacts/<id>` also answers HTTP 404: another leg's merging job deleted that shard artifact after the listing. A 404 download of an artifact that still exists fails the job, and so does every other failure, including any other answer of that metadata call.

To see the builds a run would use, and to check a JUnit file:

```bash
python3 .github/scripts/provenance.py resolve --versions '{"include":[{"bc_version":"27.5"},{"bc_version":"28.5"},{"bc_version":"29.0"}]}'
python3 .github/scripts/provenance.py stamp --run 1 --attempt 1 --commit HEAD --app full \
  --bc-artifact-url https://bcartifacts-exdbf9fwegejdqak.b02.azurefd.net/sandbox/27.5.0.0/w1 /tmp/junit-al-language.xml
```

## Scheduled full runs

Master does not run CI on a push (owner, 2026-12-02). A full run costs about 810 job-minutes in 28 containers, and on 2026-12-01 master started about 46 push runs in 26 hours: 12 finished, 32 were cancelled by the next push. Instead `ci.yml` runs a full master run of master's newest commit from its schedule trigger, at nominal times 01:30, 07:30, 13:30 and 19:30 UTC. The checks of a merge are the checks of its pull request.

A full master run is a scheduled run, or a manual run (`workflow_dispatch`) on master without inputs. Both run every test, write the results manifest and run the comparison. al-runtime-rs takes the newest green full master run as its oracle and reads the comparison from these runs.

- **The cron is late.** GitHub starts scheduled runs late on this repository. The last 13 runs of the former 01:30 cron started 7 to 16 hours late (between 08:28 and 17:47 UTC, measured 2026-12-02), and GitHub may drop a delayed schedule event. Expect one or two scheduled runs a day, at no fixed time.
- **A run per bump.** When al-runtime-rs prepares a corpus bump and master's newest commit has no green full master run, its orchestrator starts one by hand (owner, 2026-12-02). Its bump tool prints the command (`gh workflow run ci.yml -R aldevtools/BusinessCentral.AL.Language.Tests --ref master`).
- **A started run always finishes.** Full master runs share one concurrency group that does not cancel a running run. GitHub keeps at most one more run waiting, the newest; a newer one replaces the waiting one before it starts.

- **Nothing new to test.** A scheduled run cancels itself in the job `prepare`, before any leg starts, when a green full master run (or a green push run from before 2026-12-02) already tested master's newest commit with the same BC build for every version (`provenance.py tested-by`). A new BC build at an unchanged commit is tested. A run that ended red, has no manifest, or has a manifest that does not count (for example after **Re-run failed jobs** on the comparison, see "Re-running") does not count, so the scheduled run tests the same commit again. A manual run never cancels itself.
- **A red full master run** can cover every merge since the previous one, which can be a day of merges. To find the merge that broke it, dispatch `ci.yml` on a branch that points at a suspect commit (its own concurrency group, so it does not cancel a full master run).
- **A manual run with an input** (`bc_version`, `select_base` or `select_codeunits`) is not a full master run. It writes no results manifest, so al-runtime-rs does not take its results.
- **What runs.** Every leg runs every test codeunit. When every leg succeeded, the job `manifest` writes the results manifest (see "BC build and result provenance").
- **The comparison.** The job "Nightly comparison" (`.github/scripts/compare-results.py nightly`; the name dates from when the 01:30 run was the only scheduled run, and al-runtime-rs looks for it) then compares the results of this run, per BC version, with those of the base run. "The nightly" below means the full master run. The base run is the newest green full master run (or push run from before 2026-12-02) of `ci.yml` on master whose commit is the nightly's commit or an ancestor of it, and whose manifest counts (`provenance.py check-manifest`). A git error while checking the ancestry stops the comparison.
- **What is compared.** Only the codeunits that a master run at the nightly's commit would have taken from the base run instead of running them. When the base run is at the nightly's commit, that is every codeunit. Otherwise `select-tests.py` selects from the base commit to the nightly's commit, and the codeunits the shard plan of that selection does not run (`ci-shards.py plan`) are compared. A full selection compares nothing, unless every changed file is one CI does not read. Each test of these codeunits is compared by leg, codeunit and test name; the value is the list of outcomes (passed, failure, error, skipped).
- **Differences.** A compared codeunit without a base result is a difference, and so is a test that one side lacks or that has another outcome. A compared codeunit that the base run has and this run lacks is a difference too, unless the commits differ and the diff between them deleted or renamed every file that declared it under the leg's test app. It is then counted as dropped.
- **Reused results in the base run.** The base run may hold results it reused from earlier runs. The job counts them per version (`base_reused`) and counts how many of them were compared or dropped (`base_reused_compared`). When the two differ, the version is `incomplete`: it cannot confirm the earlier results. `source_runs` lists, per run, how many compared codeunits came from that run.
- **Nothing to compare.** A BC version whose base run ran another build, a version the base run does not have, or no base run at all: nothing is compared. The version is `identical` (with `compared` 0 and the reason in `note`) when the base run reused nothing there, else `incomplete`.
- **The result.** The job writes `versions.<v>.comparison` (`identical`, `differs` or `incomplete`) and `versions.<v>.comparison_detail` into the manifest. The detail holds the run compared with (`compared_run`, `compared_attempt` the attempt of it that was downloaded, `compared_commit`), the counts, `source_runs`, the differences with the source run, commit and time of the base result, and the note. The job uploads the manifest again under the same name, `results-manifest`. Unless every version is `identical`, the job then fails and lists the counts and differences in its summary. When the comparison cannot run, the job fails and the manifest keeps no comparison.
- **Why.** al-runtime-rs refuses a corpus bump while the newest nightly at or before the bump's commit does not say `identical` for every BC version. A nightly whose only failed job is "Nightly comparison" can still be taken itself, because every result in it ran fresh. al-runtime-rs takes a run that reuses results only when the first nightly after it names that run in `comparison_detail.compared_run` and its attempt in `comparison_detail.compared_attempt`, so do not rename these two keys without changing al-runtime-rs.
- **Re-running.** When the job "Nightly comparison" fails or crashes, use **Re-run all jobs**, never **Re-run failed jobs**. A re-run of the failed job moves the run to a new attempt, while the manifest keeps the attempt in which the job `manifest` wrote it. al-runtime-rs then refuses that manifest, also for a bump from the nightly itself. A red test leg is different: **Re-run failed jobs** then runs the job `manifest` again in the new attempt, and that manifest counts.

Both runs of a comparison are green, so every test in them passed or was skipped. A failing test shows up as a red nightly leg, not as a difference. A difference is a codeunit or a test that one side lacks, or a test that passed on one side and was skipped on the other. While master runs are full runs, a difference means that the same commit and BC build gave another result: a test that depends on time, order or chance.

To compare two runs by hand, download their `results-manifest` and `junit-test-results-<v>` artifacts with `run-artifacts.sh` (it takes the run id from `GITHUB_RUN_ID`) and call `compare_version` or `compare` of `compare-results.py` from Python.

## Pull request checklist

Before opening a PR, verify:

- [ ] `Initialize()` is the first line of every `[Test]` procedure
- [ ] `Initialize()` calls `DeleteAll()` on every table used in the codeunit
- [ ] The file is in `<area>/<topic>/` (no writer id, issue number or batch name in a folder name), and a new topic is in the area README
- [ ] Shared fixtures used; each local object has a `// local object: <reason>` line
- [ ] No test asserts over an object id range that other files can add to (standing rule 10)
- [ ] New tests are at the end of the topic's existing codeunit
- [ ] A renamed, renumbered, removed or merged test or must-not-compile case, and a renamed codeunit, has a line in `tests/rename-map.tsv`
- [ ] A restructure pull request: every touched key keeps its outcome on every BC version (standing rule 11)
- [ ] Test name uniquely identifies the claim without opening the body
- [ ] Doc-link comment block is present at the top of the file
- [ ] Out-of-scope tests are in the area of the feature and confirm the error only
- [ ] Version-gated code uses `#if BC28PLUS` (or equivalent) with an explanatory comment
- [ ] The test fails for the right reason (remove the assertion and confirm it passes; restore it and confirm it fails)
- [ ] CI passes on your pull request (all required checks)
