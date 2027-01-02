# recordref-fieldref

RecordRef, FieldRef and KeyRef.

## Topics

- (area folder itself): 32 AL files that are about the area as a whole or were not given a topic yet.
- `fieldref/`: FieldRef (55 AL files).
- `fieldref-value-convert/`: a value of another type through a FieldRef, and through a Variant or `FieldRef.Value` in a Record call (12 AL files).
- `recordref/`: RecordRef and KeyRef (103 AL files).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 94 files
- table 60000 "ALT Universal": 18 files
- table 60990 "Shipping Agent": 3 files
- table 60991 "Config. Package Table": 3 files
- enum 60009 "ALT Status": 2 files
- table 60030 "ALT Relation Parent B": 2 files
- table 60480 "ALT Rel Where Parent": 2 files
- table 60481 "ALT Rel Where Child": 1 file
- table 60483 "ALT Rel Field Class": 1 file
- table 60002 "ALT Triggered": 1 file
- table 60003 "ALT Trigger Log": 1 file
- table 60291 "ALT CRM Entity": 1 file

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (50, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0230-recordref-no-fieldd`, `0566-database-alterkey-is-onprem`, `1140-recordref-gettable-of-recordref`, `1341-page-run-fqn-fieldref`, `1633-page-run-recordref-bc27`, `1634-page-run-recordref`, `1786-codeunit-run-recordref`, `1787-codeunit-run-recordref-bc27`, `1792-fieldref-value-equals-text`, `1793-fieldref-value-equals-integer`, `2184-too-few-arguments-complex-parameters`, `2501-recordref-locktable-assign`, `2502-recordref-readconsistency-assign`, `2503-fieldref-setrange-assign`, `2504-fieldref-setfilter-assign`, `2548-record-validate-fieldref-value`, `2549-record-field-assign-fieldref`, `2556-fieldref-value-ordered-compare`, `3834-integer-plus-assign-fieldref-value`, `3835-integer-minus-assign-fieldref-value`, `3850-integer-parameter-plus-assign-fieldref-value`, `3851-integer-var-parameter-plus-assign-fieldref-value`, `3852-integer-global-plus-assign-fieldref-value`, `3853-integer-plus-assign-recordref-field-value`, `3854-integer-plus-assign-fieldref-array-element-value`, `3855-integer-plus-assign-fieldref-parameter-value`, `3856-decimal-plus-assign-fieldref-value`, `3857-biginteger-plus-assign-fieldref-value`, `3858-text-plus-assign-fieldref-value`, `3859-integer-plus-assign-fieldref-value-without-parentheses`, `3860-integer-times-assign-fieldref-value`, `3861-integer-divide-assign-fieldref-value`, `3862-page-run-recordref-parameter`, `3863-page-run-recordref-var-parameter`, `3864-page-run-recordref-global`, `3865-page-run-recordref-field-number`, `3866-report-runmodal-recordref`, `3867-xmlport-run-recordref`, `3868-codeunit-run-recordref`, `3869-integer-plus-assign-recordref-fieldindex-value`, `3870-integer-plus-assign-keyref-fieldindex-value`, `3871-integer-plus-assign-returned-fieldref-value`, `3872-integer-plus-assign-global-fieldref-value`, `3873-named-return-value-plus-assign-fieldref-value`, `3874-integer-plus-assign-named-return-fieldref-value`, `3875-integer-plus-assign-var-fieldref-parameter-value`, `3876-page-run-recordref-named-return`, `3877-keyref-fieldcount-unused`, `5060-fieldref-value-compare-guid-text`, `5406-keyref-fieldcount-unused-shapes`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
