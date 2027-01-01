# xmlports

The xmlport object: import, export, element and attribute properties.

## Topics

- (area folder itself): 22 AL files that are about the area as a whole or were not given a topic yet.
- `import/`: xmlport import (20 AL files).
- `shapes-properties/`: xmlport shapes, elements and properties (48 AL files).
- `../datatypes/xmlport/settableview/`: XmlPort.SetTableView and which table element the view goes to (1 AL file).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 55 files
- table 60000 "ALT Universal": 6 files
- table 60008 "ALT Blob": 4 files
- table 60004 "ALT Parent": 2 files
- table 60005 "ALT Child": 2 files
- xmlport 60025 "ALT Variable XmlPort": 2 files
- xmlport 60023 "ALT Universal XmlPort": 2 files
- xmlport 60024 "ALT Parent Child XmlPort": 1 file
- table 60002 "ALT Triggered": 1 file
- table 60003 "ALT Trigger Log": 1 file
- xmlport 67451 "ALT XPM Probe": 1 file

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (125, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0105-xmlport-textencoding-on-xml-format`, `0106-xmlport-encoding-msdos`, `0210-unknown-variable-xmlport-trigger`, `0218-xmlport-unknown-table`, `0321-onprexmlport-in-report`, `0704-xmlport-fieldelement-tablerelation`, `0816-xmlport-requestfilterheading-and-ml`, `0819-xmlport-fieldelement-xmlname-invalid`, `0820-xmlport-fieldelement-xmlname-empty`, `0821-xmlport-fieldattribute-width-out-of-range`, `0822-xmlport-tableelement-width-out-of-range`, `0823-xmlport-textattribute-width-out-of-range`, `0824-xmlport-textelement-width-out-of-range`, `0825-xmlport-xmlversionno-invalid`, `0826-xmlport-tableelement-autocalcfield`, `1050-xmlport-fieldelement-occurrence`, `1051-xmlport-textelement-occurrence`, `1052-xmlport-tableelement-occurrence`, `1053-xmlport-fieldattribute-occurrence-invalid-value`, `1063-xmlport-linkfields-without-linktable`, `1247-unknown-bare-call-reportext-tableext-query-xmlport`, `1440-xmlport-fieldvalidate-true-false`, `1717-accessbypermission-report-query-xmlport`, `1856-xmlport-namespaces-empty-prefix`, `1857-xmlport-namespaces-string-form`, `2111-xmlport-requestpage-rec-without-sourcetable`, `2112-xmlport-trigger-rec-without-requestpage`, `2114-xmlport-requestpage-currpage`, `2126-xmlport-name-31-characters`, `2139-two-xmlports-same-id`, `2159-exit-value-in-xmlport-trigger`, `2160-exit-value-in-xmlport-procedure`, `2253-xmlport-attribute-after-child-element`, `2513-testrequestpage-typed-on-xmlport`, `2546-bare-run-page-in-xmlport`, `2620-obsolete-on-xmlport-schema-elements`, `2642-xmlport-variable-break-quit-skip`, `2643-xmlport-variable-userequestpage`, `2650-xmlport-separator-assigned-integer`, `2651-xmlport-textencoding-assigned-integer`, `2652-xmlport-separator-read-into-char`, `2715-bindsubscription-this-in-xmlport`, `2780-xmlport-defaultnamespace-variabletext`, `2781-xmlport-usedefaultnamespace-variabletext`, `3112-table-field-type-char-and-byte`, `3398-xmlport-fieldelement-named-fieldelement`, `3399-xmlport-tableelement-named-tableelement`, `3400-xmlport-textelement-named-tableelement`, `3401-xmlport-fieldattribute-named-tableelement`, `3402-xmlport-textattribute-named-tableelement`, `3403-xmlport-requestpage-field-named-procedure`, `3734-xmlport-fieldelement-named-all-words`, `3735-xmlport-tableelement-named-all-words`, `3736-xmlport-textelement-named-all-words`, `3737-xmlport-fieldattribute-named-all-words`, `3738-xmlport-textattribute-named-all-words`, `3739-xmlport-requestpage-field-named-all-words`, `3745-xmlport-fieldelement-named-all-words`, `3746-xmlport-tableelement-named-all-words`, `3747-xmlport-textelement-named-all-words`, `3748-xmlport-fieldattribute-named-all-words`, `3749-xmlport-textattribute-named-all-words`, `4236-xmlport-requestpage-before-schema`, `4237-xmlport-var-before-schema`, `4238-xmlport-requestpage-actions-before-layout`, `4299-xmlport-schema-twice`, `4300-xmlport-requestpage-twice`, `4304-xmlport-requestpage-layout-twice`, `4305-xmlport-requestpage-actions-twice`, `4816-xmlport-requestpage-before-schema-bc27-28`, `4817-xmlport-var-before-schema-bc27-28`, `4818-xmlport-requestpage-actions-before-layout-bc27-28`, `4875-xmlport-schema-twice-bc27-28`, `4876-xmlport-requestpage-twice-bc27-28`, `4880-xmlport-requestpage-layout-twice-bc27-28`, `4881-xmlport-requestpage-actions-twice-bc27-28`, `5004-xmlport-schema-after-protected-var`, `5005-xmlport-schema-after-protected-var-bc27-28`, `5006-xmlport-requestpage-after-var`, `5007-xmlport-requestpage-after-var-bc27-28`, `5008-xmlport-requestpage-after-protected-var`, `5009-xmlport-requestpage-after-protected-var-bc27-28`, `5039-xmlport-requestpage-layout-after-its-var`, `5040-xmlport-requestpage-layout-after-its-var-bc27-28`, `5041-xmlport-requestpage-layout-after-its-protected-var`, `5042-xmlport-requestpage-layout-after-its-protected-var-bc27-28`, `5043-xmlport-requestpage-actions-after-its-var`, `5044-xmlport-requestpage-actions-after-its-var-bc27-28`, `5045-xmlport-requestpage-actions-after-its-protected-var`, `5046-xmlport-requestpage-actions-after-its-protected-var-bc27-28`, `4358-xmlport-property-after-schema`, `4359-xmlport-requestpage-property-after-layout`, `4377-xmlport-tableelement-property-after-fieldelement`, `4419-xmlport-property-after-var`, `4501-xmlport-schema-property-after-textelement`, `4502-xmlport-schema-property-first`, `4503-xmlport-schema-textelement-property-after-tableelement`, `4504-xmlport-schema-textelement-fieldelement-property-after-trigger`, `4505-xmlport-schema-textelement-fieldattribute-property-after-trigger`, `4506-xmlport-requestpage-layout-property-after-area`, `4507-xmlport-requestpage-layout-property-first`, `4510-xmlport-schema-textelement-textattribute-property-after-trigger`, `4586-xmlport-requestpage-layout-area-property-after-field`, `4587-xmlport-requestpage-layout-group-property-after-field`, `4588-xmlport-requestpage-layout-field-property-after-trigger`, `4589-xmlport-requestpage-actions-property-after-area`, `4590-xmlport-requestpage-actions-property-first`, `4591-xmlport-requestpage-actions-area-property-after-action`, `4592-xmlport-requestpage-actions-area-action-property-after-trigger`, `4593-xmlport-requestpage-property-after-layout`, `4594-xmlport-requestpage-actions-area-group-property-after-action`, `4631-xmlport-every-value-property-after-var`, `4638-xmlport-property-after-each-member`, `4651-xmlport-each-member-around-var-then-property`, `4654-xmlport-tableelement-autocalcfield-after-fieldelement`, `4657-xmlport-textattribute-after-textelement-after-the-pair`, `4918-xmlport-textattribute-after-textelement-property-first`, `5504-xmlport-onrun-trigger`, `5518-xmlport-without-id`, `6330-xmlport-requestpage-unknown-trigger`., `6348-xmlport-textelement-unknown-trigger`, `6349-xmlport-tableelement-unknown-trigger`, `6350-xmlport-fieldelement-unknown-trigger`, `6351-xmlport-textattribute-unknown-trigger`, `6352-xmlport-fieldattribute-unknown-trigger`

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
