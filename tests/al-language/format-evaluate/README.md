# format-evaluate

Format and Evaluate of every type, format strings and AutoFormat.

## Topics

- (area folder itself): 86 AL files that are about the area as a whole or were not given a topic yet.
- `autoformat/`: AutoFormatType and AutoFormatExpression (7 AL files).
- `../datatypes/fieldref/record/`: Format of a Record, RecordRef and FieldRef, also as a %n argument of StrSubstNo, Message and Error (1 AL file).
- `format-length/`: Format with a Length argument, per type, with and without format strings, including FieldClass values with a <Number> or <Text> element.
- `format-matrix/`: Format with every standard format number and a list of format-string elements, and Evaluate (boolean and statement form, format 0 and 9), for every simple type, also through FieldRef (28 AL files). `FMOptionBlank*.al` (4 files) cover blank option members (" ", "" and an unquoted empty member at the first, middle and last position and two blanks) as an Option variable, an Option table field and an Enum.
- `../datatypes/system/format/FMCollections.al`: Format of a List, of the Keys() and Values() of a Dictionary, of a Dictionary, and of a Variant holding a List or a Dictionary, with standard format numbers and lengths, and of a List, a Dictionary and such Variants with format strings.

- `SoEvaluateSystemOptions.al` (in the area folder itself): Evaluate into the system option types ObjectType, Verbosity, TelemetryScope, DataClassification, TransactionType, ReportFormat, ErrorType, DefaultLayout, TestPermissions, DataScope, ExecutionContext, NotificationScope, WebServiceActionResultCode and FieldClass.
- `SoEvaluateSystemOptionsHidden.al` (in the area folder itself): the part of the system option Evaluate probe that `SoEvaluateSystemOptions.al` left open: the numbers of WebServiceActionResultCode (200, 201, 204 and around), the names of members AL cannot name (ObjectType Form and Enum, ReportFormat None, Jpeg, Xps, Meta, ExcelDataset, Custom, Zip, ExecutionContext Uninstall, FieldClass KeyFieldReference on BC 27), and rejected texts with blanks or TABs around them in the statement form.
- `IsolationLevelFormatMatrix.al` (in the area folder itself): Format of every IsolationLevel value without a number and with format 0, 1, 2 and 9, from the literal, a variable, Record.ReadIsolation and RecordRef.ReadIsolation, and Evaluate back from names, lower-case names, ordinals and with format 9 (al-runner issue 9685).
- `EvalNamedBlankCaption.al` (in the area folder itself): Format and Evaluate of a first enum or option member that is named (None) and has a blank or empty caption, under GlobalLanguage 1034, 2067 and 1033, including a JSON text round trip of the Format text (al-runner issue 6924).
- `EvalOptionBlankCaptions.al` (in the area folder itself): Evaluate of a blank text into Option fields whose OptionCaption has blank or empty entries (members "", " " or named), of ordinals past the members and negative ones into an Option field with an OptionCaption, and of a blank text into enums with a named member whose Caption is blank or empty (al-runner issues 8354, 8355, 8356).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 84 files
- table 60000 "ALT Universal": 1 file
- codeunit 67703 "W3 Dataset": 1 file

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (17, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0252-evaluate-one-arg`, `0257-format-four-args`, `1312-database-datafileinformation-cloud`, `1393-continue-statement-with-variable-named-continue`, `1437-autoformattype-enum-value`, `3120-option-variable-duplicate-blank-quoted-empty`, `3121-option-variable-duplicate-blank-space`, `3122-option-field-duplicate-blank-quoted-empty`, `3123-option-field-duplicate-blank-space`, `3124-enum-duplicate-blank-quoted-empty`, `3125-enum-duplicate-blank-space`, `3126-option-quoted-empty-member-has-no-name`, `3127-option-unquoted-empty-member-has-no-name`, `3128-option-space-member-is-not-the-empty-name`, `3129-option-quoted-empty-member-is-not-the-space-name`, `3130-option-field-quoted-empty-member-has-no-name`, `3131-enum-quoted-empty-value-has-no-name`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.

- `tablefilter-neutral/`: neutral public-API and page contracts reproduced from AL Runner reports.

- `tablefilter-neutral/`: quoted blank enum-member filters and non-empty Code predicates select the intended row.

- `tablefilter-neutral/`: CaptionClass field-name/caption lookup and quoted blank Code[10] predicates, alone and in a compound filter.

- `tablefilter-neutral/`: quoted numeric grouping commas, quoted literal commas, and compound-condition boundaries (en-US), with plain/quoted controls.

- `tablefilter-neutral/`: quoted blank Text equality/inequality and rejection of an incomplete bare inequality.

- `tablefilter-neutral/`: declared and undeclared enum ordinal conditions, including preserving the numeric filter when no declared row matches.

- `tablefilter-neutral/`: setup-grammar batch controls for Code wildcards, Boolean Yes, nonzero Decimal and sum FlowField predicates, and nonempty Text wildcards.

- `EvalOptionEnumTextObjects.al`, `EvalOptionTextForms.al`, `EvalEnumVarTextForms.al`, `EvalEnumFieldTextForms.al`, `EvalOptionEnumFieldRefTextForms.al`: Evaluate of blank texts, names, captions and ordinals into Option variables, Option fields, Enum variables, Enum fields and FieldRefs, with and without format number 9, as a function and as a statement, including enumextension members with blank captions.

- `../datatypes/datetime/data-type/EvalShortUsDate.al`: Evaluate of short US dates into Date and DateTime, with every kind of text after the date and with dates that do not exist.
- `../datatypes/system/format/OptionEnumTextConversion.al`: Format of an Option or Enum with a length and `<Number>` strings, a Variant of an Option field, FieldRef.Validate and assignment of a text, and SetFilter by name, caption and unknown text.
