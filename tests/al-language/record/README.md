# record

The Record type: insert, modify, delete, get and find; filters; keys and sorting; FlowFields and CalcFields; loading fields; table views; temporary records; system fields; TestField; table relations; captions.

## Topics

- (area folder itself): 293 AL files that are about the area as a whole or were not given a topic yet.
- `../language/methods/general/`, `../datatypes/record/data-type/`: procedures named like built-in methods (2 AL files).
- `../objects/table/properties/captionclass/`, `../datatypes/record/fieldcaption/`: captions and CaptionClass of fields and records (12 AL files).
- `crud/`: Insert, Modify, Delete, Rename, Get, Find*, TransferFields, Copy and Init (49 AL files).
- `media-rollback/`: what an error that rolls back does to media imported with ImportStream (1 AL file).
- `../datatypes/record/fieldno/`: CurrFieldNo passed on (1 AL file).
- `events/`: record and table events seen from the record (2 AL files).
- `filters/`: SetRange, SetFilter, filter syntax and GetFilter(s) (72 AL files).
- `../objects/table/properties/calcformula/`, `../datatypes/record/calcfields/`, `../datatypes/record/data-type/`, `../objects/table/properties/general/`, `../datatypes/record/calcsums/`, `../datatypes/record/validate/`, `../datatypes/blob/length/`, `../datatypes/record/setautocalcfields/`: FlowFields, CalcFields, CalcSums, CalcFormula and AutoCalcFields (22 AL files).
- `../datatypes/record/setcurrentkey/`, `../datatypes/record/setascending/`, `../datatypes/record/insert/`, `../datatypes/record/setview/`, `../datatypes/record/modify/`, `../objects/table/keys/`, `../datatypes/record/data-type/`: keys, SetCurrentKey, SetAscending and sort order (11 AL files).
- `load-fields/`: SetLoadFields, AddLoadFields and AreFieldsLoaded (11 AL files).
- `lt-blob-field-assign/`: Blob fields that are assigned, copied, read by the platform or modified without being loaded (7 AL files).
- `../datatypes/record/find/`: Find on stale record buffers (1 AL file).
- `../datatypes/record/insert/`, `../objects/table/properties/sqldatatype/`, `../datatypes/record/getbysystemid/`, `../objects/general/`, `../datatypes/record/modify/`, `../objects/table/system-fields/`, `../datatypes/record/rename/`, `../datatypes/fieldref/data-type/`: SystemId, SystemCreatedAt and the other system fields, timestamps (12 AL files).
- `../objects/table/general/`: table globals of arrays of records (1 AL file).
- `table-properties/`: table and field properties seen through a record (12 AL files).
- `../objects/table/properties/tablerelation/`, `../datatypes/record/rename/`, `../objects/table/properties/calcformula/`: TableRelation and its conditions (9 AL files).
- `../data/temporary-tables/`, `../datatypes/record/data-type/`, `../objects/table/properties/sqltimestamp/`, `../objects/codeunit/properties/singleinstance/`, `../datatypes/recordref/copy/`: temporary records and tables (6 AL files).
- `testfield/`: TestField and FieldError (29 AL files).
- `truncate/`: what a refused Truncate() returns, raises and leaves, by reason of the refusal (2 AL files).
- `transferfields-cross-app/`: TransferFields between tables of different apps, between fields of different apps, and from a removed source field into a live field of the same number in every state of the two records, in the OnInsert trigger of the source and in a chain, also over further primary key shapes and record histories (7 AL files).
- `../datatypes/record/validate/`, `../datatypes/record/insert/`, `../language/operators/arithmetic/`: Validate of a field with values of other types, through a Variant; the xRec a table or table extension procedure reads when the field trigger, a codeunit or an event subscriber calls it, whoever calls the Validate and with two subscribers on the event (15 AL files).
- `../datatypes/record/setview/`, `../datatypes/recordref/setview/`, `../datatypes/recordref/find/`, `../datatypes/codeunit/run/`: SetView and GetView (5 AL files).
- `xrec-whole/`: the xRec a table procedure, a trigger or a subscriber reads, per operation, layout and record state; the xRec of one Insert, Delete or Rename is one buffer that every site sees, writes included; what happens when the own trigger, an extension trigger, a rename subscriber, a table procedure or a callee WRITES xRec (6 AL files).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 259 files
- table 60000 "ALT Universal": 51 files
- table 60003 "ALT Trigger Log": 19 files
- table 60002 "ALT Triggered": 15 files
- table 60007 "ALT Base": 10 files
- table 60006 "ALT Keyed": 9 files
- table 60004 "ALT Parent": 8 files
- table 60028 "ALT Relation Parent": 7 files
- page 60016 "ALT List Page": 7 files
- table 60005 "ALT Child": 7 files
- table 60001 "ALT Composite": 5 files
- table 60030 "ALT Relation Parent B": 4 files

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): `tests/al-language-onprem/record/`.
- Must-not-compile cases (28, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0014-cloud-app-api-webhook-entity`, `0060-record-field-does-not-exist`, `0061-record-method-does-not-exist`, `0227-record-no-insertt`, `0253-setrange-no-args`, `0256-record-insert-text-arg`, `0266-record-to-integer`, `0277-record-plus-record`, `0284-record-equals-integer`, `0363-file-copy-cloud`, `0620-record-fullyqualifiedname-runtime-16`, `0621-record-fullyqualifiedname-runtime-16-al17`, `0722-subscribe-globaltriggers-insert-wrong-type`, `0960-record-isdirty`, `1141-record-testfield-byte-value`, `1361-setfilter-text-placeholder-decimal-field`, `1426-removed-field-of-dependency`, `1442-geturl-variant-record-ambiguous`, `1450-setrange-value-without-field`, `1770-case-over-record`, `1784-record-to-var-variant`, `2081-namespace-record-integer-without-using`, `2168-too-few-arguments-record-method`, `2174-too-few-arguments-record-parameter`, `2175-too-few-arguments-var-record-parameter`, `2176-too-few-arguments-temporary-record-parameter`, `2719-record-method-on-this-keyword-with-record-variable-named-this`, `2794-loadpackagedata-record-argument`.

## Line-sensitive files

These files assert line numbers or call stacks. Only append at the end of the codeunit; never add or remove lines above existing code (standing rule 5).

- `TestCalcFormulaSystemFieldsHeader.Table.al`
- `TestCalcFormulaSystemFieldsTests.Codeunit.al`
- `TestRenameKeyRelation.al`

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
`../objects/table/properties/calcformula/`: enum-qualified const/filter in CalcFormula and SourceTableView, with a plain-const control.
