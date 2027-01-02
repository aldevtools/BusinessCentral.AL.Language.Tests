# Must-not-compile corpus

Each file in `cases/` is a small AL file that the real AL compiler REJECTS. The file records the diagnostic(s) the compiler gives, so a
runtime that claims to accept or refuse AL source can be held to the same verdict as real Business Central (`code AL0161` and the text, not a
guess). The corpus is not an app: every file is compiled alone, in a fresh one-file project.

## One case = one file

`cases/NNNN-short-name.al`, numbered in the order they were added. The file holds every object the case needs (the base page and the extension
that fails, the table, ...); object ids use 50000 to 59999, names start with `MNC`.

The header is the run of `//` comment lines at the top. A line `// @key value` is machine readable, any other comment line is for people.

| line | meaning |
|---|---|
| `// @expect AL0161 \| 'Hidden' is inaccessible due to its protection level` | one expected diagnostic: code, then the text. Repeat the line for several diagnostics. The recorded text must be the START of the compiler's text (the compilers differ in the explanation they append), and the diagnostics found must match the `@expect` lines exactly, none missing, none extra. |
| `// @target OnPrem` | the app's target; default `Cloud`. |
| `// @depends Base Application,System Application` | the dependencies; this is the default (names are `Base Application` and `System Application`). A cross-app case may also name the corpus apps `AL Internals Test Fixture`, `AL Language XApp A`, `AL Language XApp B` and `AL Language XApp C` (CONTRIBUTING.md, "Multi-app fixtures"); their compiled `.app` files, and those of their dependencies, must then be in the `--symbols` folder. |
| `// @appjson {"assemblyProbingPaths": ["./x"]}` | JSON merged into the generated app.json (for diagnostics about app.json). |
| `// @from 27` / `// @until 28` | the BC majors the verdict holds for (default all). |
| `// @max-al 17` | the case is skipped with a compiler newer than this AL major (the verdict is that of the AL 16 and 17 compilers; AL 18 and later accept the file). |
| `// @min-al 18` | the case is skipped with a compiler older than this AL major (AL 16 and 17 report AL0451 for a `dotnet` block before they reach the real error). |

The expected `AL` code and text are for the compiler of that BC major; where two majors differ, write two files (with `@from`/`@until`).

## How a case is checked

`.github/scripts/check-must-not-compile.py --al "<AL command>" --symbols <dir of .app symbol packages> --bc-major 27 [--al-major 16]` builds for
each file a project with a generated `app.json` (`runtime` 16.1 for BC 27, 17.1 for BC 28, 18.0 for BC 29, or `--runtime`; platform and application 27.0.0.0 unless `@appjson` says otherwise) and the file as
`src/case.al`, runs `AL compile /project:... /packagecachepath:... /out:... /define:BC<major>PLUS`, and requires: the compiler exits with errors, no
package is written, and the `error ALxxxx: text` lines equal the `@expect` lines. `.github/scripts/test-must-not-compile.py` tests the parsing and the
comparison without a compiler (it runs in the existing self-test job).

## Order of the diagnostics

The `@expect` lines of a case are a multiset: the checker does not look at their order, and the writer of a case may list them in any order
(for 10 cases of BC 29 the lines are not in the order of the compiler). The order in which the compiler REPORTS the diagnostics is recorded
apart, in `order.tsv`, so no case file changes. One row per case with two or more `@expect` lines, BC major and compiler order:

| column | meaning |
|---|---|
| case | the file name of the case without `.al` |
| BC major | 27, 28 or 29 (the cases that do not apply to a major, `@from` / `@until`, have no row for it) |
| AL major | the compilers the row holds for: 16 (BC 27), 17 (BC 28), 18 (BC 29), 30 (the compiler of the CI legs). A compiler that cannot compile the case as recorded (older than the feature) has no row |
| codes | the codes in the order the compiler printed them, one per diagnostic |
| positions | `line:col` of each code, in the same order (one sample: the order of equal codes between lines can change, see below) |

The checker compares the printed codes with the rows of its `--bc-major` and `--al-major` (without `--al-major`, any recorded row passes). The positions are for
people and for runtimes; they are not compared. `--require-order` fails a case with two or more `@expect` lines and no row. `--record-order FILE`
(with `--al-major`) measures instead of checks and updates the rows of that BC major and compiler. `test-must-not-compile.py` checks the file without a compiler: every row
belongs to a case that applies to its BC major, holds exactly the `@expect` codes, and every case with two or more `@expect` lines has a row for each BC major it applies to.

What the measurement shows (compilers AL 16.2, 17.0, 18.0 and 30.0 on the symbols of 27.5, 28.5 and 29.0; the 27 and 28 compilers with runtime 16.0 and 17.0, the others with
the runtime of the CI legs):

- The order is the same on BC 27, 28 and 29, and the same on the compiler of the BC major and on AL 30. The exceptions are six cases whose order is not the same twice (below).
- It is not the order of the codes, and warnings between the errors do not change it (only errors are recorded). It is mostly the order of the source
  (about 95% of the cases with two or more distinct codes), but it is the compiler's order of passes, not of positions: a diagnostic of an inner node comes before
  that of its outer node on the same line (AL0345 at column 23 before AL0353 at column 20 in 0058; AL0850 before AL0296 in 0705), a duplicate declaration is reported at
  the later declaration first (0016), and some checks of a whole object come after the checks of its members (0217).
- In 6 cases the compiler's order changes from run to run on the same compiler and the same input (0709, 1377, 1384, 1411, 1427, 3902; the analysis runs in parallel). For these the
  file lists every order seen in 30 or more runs per compiler, as several rows, and the checker accepts each of them. For 1377, 1384 and 3902 the FIRST code changes too
  (1377: AL0582 or AL0922, 1384: AL0582 or AL0831, 3902: AL0440 or AL0582). For all other cases the first code of the file is the first code of every run.
- Equal codes at different positions can swap their positions between runs (13 more cases did in two runs); the codes of the row do not change.
- The case lists another first code than the compiler reports in 6 cases, on every BC major the case applies to: 0023 and 0024 (AL0161 listed, AL0296 first), 0328 (AL0104 listed, AL0114 first),
  1380 (AL0353 listed, AL0815 first), 1386 (AL0224 listed, AL0870 first), 1413 (AL0161 listed, AL0118 first).

A runtime that wants the first code of a case reads it from `order.tsv`, not from the `@expect` lines, and accepts every first code of the rows of an unstable case.

## For the runtime

The format is plain text on purpose. A runtime reads a case with: the header lines (`// @expect CODE | text`) and the rest of the file as source.
For every case the runtime should refuse the source (not run it) with a diagnostic whose code is the recorded one; the text is the compiler's and
is only a reference.

## Cases so far

| file | code | what |
|---|---|---|
| 0001 | AL0161 | page extension names a non-protected variable of its base page |
| 0002 | AL0161 | page extension calls a local procedure of its base page |
| 0003 | AL0440 | page extension procedure with the signature of a base page procedure |
| 0004 | AL0162 | OnInit trigger in a page extension |
| 0005 | AL0118 | `CreateSequentialGuid` does not exist |
| 0006 | AL0296 | Cloud app names a Scope = OnPrem table |
| 0007 | AL0124 | `assemblyProbingPaths` in app.json at runtime 16.0 |
| 0008 | AL0175 | `=` between two DotNet class objects (OnPrem, AL 18+) |
| 0009 | AL0365 | `DataItemLink` on a query data item with `SqlJoinType = CrossJoin` |
| 0010 to 0013 | AL0132 | `ExecutionMode::Install`, `Uninstall`, `Upgrade` and `Report` do not exist (only Standard and Debug) |
| 0014 | AL0296 | Cloud app names the Scope = OnPrem table `API Webhook Entity` |
| 0015 | AL0385 | `IncludeCaption` on a report column whose source is an expression |
| 0016 | AL0197 | two codeunits of the same name (one diagnostic per declaration) |
| 0017, 0018 | AL0162 | `OnFindRecord` and `OnNextRecord` in a page extension (every other page trigger, 12 of them, compiles in an extension: see tests/al-language/pages/extensions/POPageExtTriggers.al) |
| 0019 | AL0132 | `ExecutionMode::Profile` does not exist |
| 0020 to 0024 | AL0296 (and AL0433 for removed tables) | all 123 platform tables of System.app with Scope = OnPrem named from a Cloud app, 30 per case; symbols of BC 27.0 only (`@from 27`, `@until 27`) |
| 0030 to 0033 | AL0118 | an unknown bare procedure name inside a table, a page, a report and a page extension |
| 4028, 4029 | AL0261 | a permission set, and a permission set extension of a set of another app, list one set twice in `IncludedPermissionSets` (one diagnostic per occurrence) |
| 4030 | AL0740 | a permission set includes and excludes one set (one diagnostic per property) |
| 4024 to 4026, 4031 | AL0261 | a set listed three times, twice in two spellings, twice in `ExcludedPermissionSets`, two sets each twice (one diagnostic per occurrence) |
| 4027 | AL0740 | the exclude written before the include, in another case (the text has the declared spelling) |
| 2980 to 2984 | AL0118 (AL0204) | `ColumnFilter` with a qualified enum value `"Enum"::Member` (filter, const, OR, quoted member, field named like the enum); DataItemTableFilter accepts it |
| 0034, 0035 | AL0197 | two page extensions / two tables of the same name |
| 0036 | AL0264 | two codeunits with the same id |
| 0040 to 0042 | AL0161, AL0161, AL0440 | report extension forms of cases 0001 to 0003 |
| 0043 | AL0440 | two procedures with the same parameter types in one codeunit |
| 0044 | AL0121 | a variable declared twice |
| 0045, 0046 | AL0155, AL0231 | an enum with a duplicate value name / ordinal |
| 0047 | AL0280 | an event subscriber for an event the publisher does not have |
| 0048 | AL0139 | `exit(1)` in a procedure without a return value |
| 0049 | AL0499 | `HandlerFunctions` naming a procedure that does not exist |
| 0050 | AL0582 | a codeunit implements an interface and lacks a member |
| 0051 | AL0130 | a literal passed for a `var` parameter |
| 0053 | AL0111 | a statement without its semicolon |
| 0054, 0055 | AL0297, AL0305 | object id outside the `idRanges` of app.json / object name longer than 30 characters |
| 2115 | AL0305 | a test codeunit name of 31 characters, one over the limit (30 compiles: tests/al-language/objects/codeunit/general/TestScopeIsolationContracts.al) |
| 0056 | AL0152 | an Option variable that repeats a member |
| 0057 | AL0247 | a page extension of a page that does not exist |
| 0058 | AL0345, AL0353 | a query column over a field the table lacks |
| 0059 | AL0118 | `Rec` in a codeunit without `TableNo` |
| 0060, 0061 | AL0132 | a field / a method that a Record does not have |
| 0062, 0063, 0064 | AL0155, AL0206, AL0155 | a report column / table field id / table field name declared twice |
| 0065, 0068 | AL0244 | a `[Test]` procedure or a `[TryFunction]` with a return value |
| 0066, 0067 | AL0135, AL0126 | too few / too many arguments |
| 0069, 0070 | AL0122 | Integer to Text and Text to Integer assignment |
| 0071 to 0073 | AL0124 | `assemblyProbingPaths` at runtime 15.0, 16.1 and 17.0 (16.1 and 17.0 need AL 17 or newer) |
| 0074, 0075 | AL0122 | an enum assigned to an enum of another type whose TARGET lacks `AssignmentCompatibility` (the source's flag does not help) |
| 0076 | AL0126 | `Media.ImportStream` with a file name as a fourth argument (BC 27 has three) |
| 0100 | AL0390 | A DateFormula field whose InitValue is not a date formula. |
| 0101 | AL0342 | A query with two dataitems nested under the same parent dataitem (siblings). |
| 0102 | AL0353 | A query column with Method = Count that names a source field. |
| 0103 | AL0124 | OrderBy written on a query dataitem (it belongs to the query object). |
| 0105 | AL0167 | TextEncoding on an xmlport whose Format is Xml (it needs VariableText or FixedText). |
| 0106 | AL0169 | Encoding = MSDOS on an xmlport (Encoding takes UTF8 or UTF16). |
| 0107 | AL0132 | Text has no Length method (StrLen is the function). |
| 0108 | AL0347 | A query column with Method = Sum over a Text field. |
| 0109 | AL0347 | A query column with Method = Average over a Date field. |
| 0110 | AL0296 | GetLastErrorObject has scope OnPrem; a Cloud app names it. |
| 0111 | AL0130 | this passed to a var parameter of another codeunit. |
| 0112 | AL0296 | SecretText.Unwrap named from a Cloud app (the method has scope OnPrem). |
| 0113 | AL0296 | A variable of the File data type in a Cloud app. |
| 0640 | AL0666 | `JsonArray.SelectTokens` needs runtime 17; the BC 27 app runs on 16.1 (BC 28 and 29 compile it) |
| 0641, 0642 | AL0126 | `MediaSet.ImportStream` and `Media.ImportStream` with a file name as fourth argument (0642: on 27, 28 and 29) |
| 0643 to 0646 | AL0296 | `Media.ExportFile`, `Media.ImportFile`, `MediaSet.ExportFile` and `MediaSet.ImportFile` named from a Cloud app (Scope = OnPrem) |
| 0647 to 0650 | AL0133 | `Query.SaveAsCsv` and `Query.SaveAsXml` with a file name (instance and by object number): in a Cloud app only the OutStream forms exist |
| 0651 to 0653 | AL0296 | `HttpClient.UseDefaultNetworkWindowsAuthentication` and `UseWindowsAuthentication` (Text and SecretText) named from a Cloud app |
| 0660 | AL0296 | Report.SaveAsExcel, SaveAsHtml, SaveAsPdf, SaveAsWord and SaveAsXml of the global Report object (object id and file name) are Scope = OnPrem: a Target = Cloud app cannot name them. (5 diagnostics) |
| 0661 | AL0296 | Report.SaveAsExcel, SaveAsHtml, SaveAsPdf, SaveAsWord and SaveAsXml on a Report variable (file name) are Scope = OnPrem: a Target = Cloud app cannot call them. (5 diagnostics) |
| 0664 | AL0666 | The fully qualified name overloads of Report.Run, Report.RunModal, Report.Execute, Page.Run and RecordRef.Open and RecordRef.FullyQualifiedName need runtime 17.0: the BC 27 app runtime is 16.1 and cannot call them (the BC 28 and 29 apps run on 17.1 and 18.0, where tests/al-language pins them). (6 diagnostics) |
| 0665 | AL0666 | The fully qualified name overloads of Report.Run, Report.RunModal, Report.Execute, Page.Run, Page.RunModal and RecordRef.Open and RecordRef.FullyQualifiedName need runtime 17.0: an app with runtime 16.0 (the default here) cannot call them on any BC major. (8 diagnostics) |
| 0680 | AL0246 | A page extension cannot change DecimalPlaces of a base field with modify. |
| 0681 | AL0246 | A page extension cannot change DrillDown of a base field with modify. |
| 0682 | AL0246 | A page extension cannot change Lookup of a base field with modify. |
| 0683 | AL0246 | A page extension cannot change ShowFilter of a base part with modify. |
| 0684 | AL0666 | A page extension cannot change Editable of a base part with modify (runtime 16.0). |
| 0685 | AL0169 | UpdatePropagation knows Both and SubPart only. |
| 0686 | AL0246 | A page extension cannot change UpdatePropagation of a base part with modify. |
| 0687 | AL0223 | DataAccessIntent is allowed on an API page only, and then only with Editable = false. (2 diagnostics) |
| 0688 | AL0167 | IsPreview is allowed on PromptDialog and ConfigurationDialog pages only. |
| 0689 | AL0674 | A custom action of type Flow needs a FlowId. |
| 0690 | AL0169 | CustomActionType takes a known value only. |
| 0691 | AL0169 | Scope of a file upload action takes Page or Repeater only. |
| 0692 | AL0825 | MovedFrom on a field of a base table (not of a table extension). |
| 0693 | AL0734 | MovedFrom takes the id of an app, a GUID. |
| 0694 | AL0167 | MovedTo needs ObsoleteState PendingMove or Moved. |
| 0695 | AL0167 | ExternalSchema needs TableType CRM, ExternalSQL or CDS. |
| 0696 | AL0167 | OptionOrdinalValues needs TableType CRM or CDS and an ExternalType of Picklist, State or Status. (2 diagnostics) |
| 0697 | AL0447 | TableType ExternalSQL cannot be used for Cloud development (ExternalSchema is meant for it). |
| 0698 | AL0124 | MaxLength is a modifier of Caption only; on a field it is not a property. |
| 0699 | AL0829 | MovedTo names the app of the extension itself. |
| 0700 | AL0456 | OptionOrdinalValues needs one value per option member. |
| 0701 | AL0124 | Width is not a property of a report column. |
| 0702 | AL0439 | A report label takes Comment, Locked and MaxLength only; CaptionClass is not one of them. |
| 0703 | AL0706 | RDLCLayout and WordLayout cannot be used while the report has a rendering section. (2 diagnostics) |
| 0704 | AL0124 | TableRelation is not a property of an XmlPort field element (the table field carries it). |
| 0705 | AL0850, AL0296 | Scope = OnPrem on an interface is refused for a Cloud app. (2 diagnostics) |
| 0706 | AL0223 | TestIsolation is a property of a test runner codeunit; a test codeunit cannot state it. |
| 0707 | AL0195 | InherentPermissions on a report takes X only. |
| 0708 | AL0674 | An entitlement of type ConcurrentUserServicePlan needs an Id. (2 diagnostics) |
| 0709 | AL0169, AL0327 | Removed is not a value of ObsoleteState for these object kinds (it is for table fields). (9 diagnostics) |
| 0710 | AL0169 | Removed is not a value of ObsoleteState for an enum value or an enum extension value. (2 diagnostics) |
| 0711 | AL0169 | Removed is not a value of ObsoleteState for a page group, cue group, label, field or separator. (4 diagnostics) |
| 0712 | AL0169 | Removed is not a value of ObsoleteState for a page extension, or for a group, field or action it adds. (4 diagnostics) |
| 0713 | AL0223 | ObsoleteReason and ObsoleteTag need ObsoleteState = Pending, on every object kind. (14 diagnostics) |
| 0714 | AL0169 | RoleType takes Local or Delegated only. |
| 0715 | AL0674 | An entitlement of type Role needs an Id. |
| 0716 | AL0223 | RoleType needs Type = Role, and GroupName needs Type = ConcurrentUserServicePlan. (2 diagnostics) |
| 0722 | AL0284 | A subscriber to Global Triggers.OnGlobalInsert declares its parameter as Integer instead of RecordRef. |
| 0723 | AL0284 | A subscriber to Environment Triggers.OnAfterCopyEnvironmentPerDatabase declares the environment types as Integer instead of an Option (two diagnostics). |
| 0724 | AL0282 | A subscriber to Reporting Triggers.GetPrinterName declares a parameter the event does not have. |
| 0725 | AL0280 | A subscriber names an event that Company Triggers does not declare (OnCompanyOpened). |
| 0740 | AL0161 | An app subscribes to GetRoleCenterBannerPartID of the platform codeunit "System Action Triggers"; the event is declared an InternalEvent. |
| 0760 | AL0844 | A Date field cannot carry DateFormula = true (the property exists only on Text-like fields). |
| 0761 | AL0843 | SQLDataType is allowed on Code fields only. |
| 0762 | AL0169 | MaskType takes None or Concealed. |
| 0763 | AL0103 | Width on a table field with a value that does not fit an Integer. |
| 0764 | AL0232 | Width with a negative value. |
| 0765 | AL0169 | AllowInCustomizations takes ToBeClassified, Never, AsReadOnly or AsReadWrite. |
| 0766 | AL0169 | Same as 0765, on a table extension. |
| 0767 | AL0186 | ColumnStoreIndex names a field the table does not have. |
| 0768 | AL0223 | LinkedInTransaction on a table that is not LinkedObject. |
| 0769 | AL0185 | DrillDownPageId of a table extension names a page that does not exist. |
| 0770 | AL0185 | LookupPageId of a table extension names a page that does not exist. |
| 0771 | AL0169 | modify() of a field with an invalid MaskType value. |
| 0772 | AL0103 | modify() of a field with a Width out of range. |
| 0773 | AL0876 | MaskType = Concealed together with ExtendedDatatype = Masked. |
| 0774 | AL0843 | SQLTimestamp on an Integer field. |
| 0775 | AL0843 | OptionCaptionML on a Text field. |
| 0777 | AL0666 | BC 28 only: a page content area and an action area take none of ObsoleteState, ObsoleteReason and ObsoleteTag (not available in runtime 17.1). (6 diagnostics) |
| 0778 | AL0666 | BC 29 and later: the same as 0777 at runtime 18.0. (6 diagnostics) |
| 0780 | AL0223 | RequiredTestIsolation is only allowed on a codeunit with Subtype = Test. |
| 0781 | AL0223 | TestType is only allowed on a codeunit with Subtype = Test. |
| 0782 | AL0169 | TestType takes UnitTest, IntegrationTest, Uncategorized or AITest. |
| 0783 | AL0169 | RequiredTestIsolation takes None, Disabled, Codeunit or Function. |
| 0784 | AL0666, AL0928 | BC 27 only: TestHandlers needs runtime 18.0, and the BC 27 symbols lack the system enum TestHandler. (2 diagnostics) |
| 0787 | AL0103 | MaximumHeight of a control add-in does not fit an Integer. |
| 0788 | AL0103 | MaximumWidth of a control add-in does not fit an Integer. |
| 0789 | AL0223 | AssignmentCompatibilityReason needs AssignmentCompatibility = true. |
| 0790 | AL0185 | ExcludedPermissionSets names a permission set that does not exist. |
| 0791 | AL0428, AL0543 | A query sets HelpLink and ContextSensitiveHelpPage together. (3 diagnostics) |
| 0792 | AL0543 | ContextSensitiveHelpPage on a query needs contextSensitiveHelpUrl in app.json. |
| 0793 | AL0471 | HelpLink on a query with a text that is not a URL. |
| 0794 | AL0223 | EntityCaption on a query that is not of QueryType API. |
| 0795 | AL0160 | ProfileDescriptionML with a language code that does not exist. |
| 0796 | AL0428 | EntityCaption together with EntityCaptionML, and EntitySetCaption together with EntitySetCaptionML, on a query. (4 diagnostics) |
| 0797 | AL0169 | Removed is not a value of ObsoleteState for page controls and actions. (11 diagnostics) |
| 0798 | AL0169 | Removed is not a value of ObsoleteState for a table field group, page customization, permission set, profile, query column and query filter. (8 diagnostics) |
| 0799 | AL0666 | BC 27 only: the same as 0777 at runtime 16.1. (6 diagnostics) |
| 0800 | AL0666 | Report parts need runtime 18.0 (BC 29). BC 27 compiles at runtime 16.1, BC 28 at 17.1: the text differs only in the version, so the recorded text stops before it. BC 29: positive test report/lt-y-report-props/YReportParts.al. (@until BC 28) |
| 0801 | AL0666 | Report parts need runtime 18.0 (BC 29). BC 27 compiles at runtime 16.1, BC 28 at 17.1: the text differs only in the version, so the recorded text stops before it. BC 29: positive test report/lt-y-report-props/YReportParts.al. (@until BC 28) |
| 0802 | AL0666 | Report parts need runtime 18.0 (BC 29). BC 27 compiles at runtime 16.1, BC 28 at 17.1: the text differs only in the version, so the recorded text stops before it. BC 29: positive test report/lt-y-report-props/YReportParts.al. (@until BC 28) |
| 0803 | AL0666 | Report parts need runtime 18.0 (BC 29). BC 27 compiles at runtime 16.1, BC 28 at 17.1: the text differs only in the version, so the recorded text stops before it. BC 29: positive test report/lt-y-report-props/YReportParts.al. (@until BC 28) |
| 0804 | AL0666 | Report parts need runtime 18.0 (BC 29). BC 27 compiles at runtime 16.1, BC 28 at 17.1: the text differs only in the version, so the recorded text stops before it. BC 29: positive test report/lt-y-report-props/YReportParts.al. (@until BC 28) |
| 0805 | AL0223 | Runtime 18.0 (BC 29): layout Subtype needs Type = Word. BC 27 and 28 give AL0666 for Subtype instead (case 0803). (@from BC 29) |
| 0806 | AL0296 | . |
| 0807 | AL0169 | . |
| 0808 | AL0169 | . |
| 0809 | AL0169 | . |
| 0810 | AL0169 | . |
| 0811 | AL0436 | . |
| 0812 | AL0543 | ContextSensitiveHelpPage needs the manifest property contextSensitiveHelpUrl, which the corpus apps do not set. |
| 0813 | AL0543, AL0428 | . |
| 0814 | AL0471 | . |
| 0815 | AL0185 | . |
| 0816 | AL0428 | . |
| 0817 | AL0324 | . |
| 0818 | AL0160 | . |
| 0819 | AL0359 | . |
| 0820 | AL0373 | . |
| 0821 | AL0103 | . |
| 0822 | AL0103 | . |
| 0823 | AL0103 | . |
| 0824 | AL0103 | . |
| 0825 | AL0169 | . |
| 0826 | AL0124 | . |
| 0840 | AL0543, AL0428 | HelpLink and ContextSensitiveHelpPage cannot both be set on a page. (3 diagnostics) |
| 0841 | AL0543 | ContextSensitiveHelpPage needs the manifest property contextSensitiveHelpUrl (app.json has none). |
| 0842 | AL0428 | EntityCaption and EntityCaptionML cannot both be set on an API page. (2 diagnostics) |
| 0843 | AL0428 | EntitySetCaption and EntitySetCaptionML cannot both be set on an API page. (2 diagnostics) |
| 0844 | AL0428 | PromotedActionCategories and PromotedActionCategoriesML cannot both be set on a page. (2 diagnostics) |
| 0845 | AL0428 | AdditionalSearchTerms and AdditionalSearchTermsML cannot both be set in a page extension. (2 diagnostics) |
| 0846 | AL0169 | PromptMode knows Prompt, Content and Generate only. |
| 0847 | AL0223 | A PromptDialog page must set Extensible = false. |
| 0848 | AL0471 | HelpLink must be a URL. |
| 0849 | AL0246 | A page extension cannot change DecimalPlaces with modify. |
| 0850 | AL0246 | A page extension cannot change DrillDown with modify. |
| 0851 | AL0246 | A page extension cannot change Lookup with modify. |
| 0852 | AL0246 | A page extension cannot change ShowFilter of a part with modify. |
| 0853 | AL0246 | A page extension cannot change UpdatePropagation of a part with modify. |
| 0854 | AL0185 | CardPageId must name an existing page. |
| 0855 | AL0185 | LookupPageId must name an existing page. |
| 0856 | AL0169 | MaskType knows None and Concealed only. |
| 0857 | AL0169 | Style knows the ten named styles only. |
| 0858 | AL0232 | Width must be within the allowed range (a negative value). |
| 0860 | AL0808 | A page customization cannot set Editable = true on a control whose source field has AllowInCustomizations ToBeClassified. |
| 0861 | AL0223 | ClearViews is for list pages only. |
| 0862 | AL0169 | Importance knows Standard, Promoted and Additional only. |
| 0863 | AL0169 | MaskType knows None and Concealed only. |
| 0864 | AL0232 | Width must be within the allowed range (a negative value). |
| 0865 | AL0161 | A page customization cannot name a variable of the page it customizes in an expression. |
| 0866 | AL0270 | modify() names a control that the customized page does not have. |
| 0868 | AL0208 | QuickEntry takes a boolean constant. |
| 0869 | AL0844 | BlankZero on a Text field of a page extension (a number property). |
| 0870 | AL0843 | OptionCaptionML on a Text field. |
| 0920 | AL0314 | FreezeColumn is a repeater property: a cue group refuses it (an unknown field name does not matter, the container is refused first). |
| 0921 | AL0591 | GridLayout is a grid property: a cue group refuses it. |
| 0922 | AL0314 | IndentationColumn is a repeater property: a cue group refuses it. |
| 0923 | AL0314 | IndentationControls is a repeater property: a cue group refuses it (a field that exists). |
| 0924 | AL0314 | IndentationControls is a repeater property: a cue group refuses it (a control that does not exist). |
| 0925 | AL0591 | TreeInitialState is a repeater property: a cue group refuses it. |
| 0926 | AL0169 | CuegroupLayout has one value, Wide (case does not matter: pages/lt-ab-group-properties/ABLayouts.al compiles Wide and wide). |
| 0927 | AL0169 | CuegroupLayout has one value, Wide. |
| 0928 | AL0169 | CuegroupLayout has one value, Wide: any other name is refused. |
| 0929 | AL0186 | FileUploadAction names an action of the page; an action that does not exist is refused. |
| 0930 | AL0591 | FileUploadRowAction is a repeater property: a cue group refuses it even when the action exists. |
| 0931 | AL0591 | CuegroupLayout is a cue group property: a fixed group refuses it. |
| 0932 | AL0314 | FreezeColumn is a repeater property: a fixed group refuses it. |
| 0933 | AL0591 | GridLayout is a grid property: a fixed group refuses it. |
| 0934 | AL0314 | IndentationColumn is a repeater property: a fixed group refuses it. |
| 0935 | AL0314 | IndentationControls is a repeater property: a fixed group refuses it. |
| 0936 | AL0591 | TreeInitialState is a repeater property: a fixed group refuses it. |
| 0937 | AL0186 | FileUploadAction names an action of the page; an action that does not exist is refused. |
| 0938 | AL0591 | FileUploadRowAction is a repeater property: a fixed group refuses it even when the action exists. |
| 0939 | AL0591 | CuegroupLayout is a cue group property: a grid refuses it. |
| 0940 | AL0314 | FreezeColumn is a repeater property: a grid refuses it. |
| 0941 | AL0314 | IndentationColumn is a repeater property: a grid refuses it. |
| 0942 | AL0314 | IndentationControls is a repeater property: a grid refuses it. |
| 0943 | AL0591 | TreeInitialState is a repeater property: a grid refuses it. |
| 0944 | AL0169 | GridLayout has the values Rows and Columns (pages/lt-ab-group-properties/ABLayouts.al): any other name is refused. |
| 0945 | AL0186 | FileUploadAction names an action of the page; an action that does not exist is refused. |
| 0946 | AL0591 | FileUploadRowAction is a repeater property: a grid refuses it even when the action exists. |
| 0947 | AL0162 | A control add-in trigger of a page field cannot be added to a field through a page extension modify block: OnControlAddIn is not a valid trigger there. |
| 0948 | AL0162 | A request page extension refuses the trigger OnFindRecord (every other page trigger compiles there: report/lt-ab-request-page-triggers/ABRequestPageExt.al); a page extension refuses the same two (0017, 0018). |
| 0949 | AL0162 | A request page extension refuses the trigger OnNextRecord (every other page trigger compiles there: report/lt-ab-request-page-triggers/ABRequestPageExt.al); a page extension refuses the same two (0017, 0018). |
| 0950 | AL0161 | The Rec variable of the base request page is not accessible from a trigger of a request page extension (the base page's own triggers use it: report/lt-ab-request-page-triggers/ABRequestPageFixtures.al). |
| 0951 | AL0477 | OnValidateUpgradePerCompany and OnValidateUpgradePerDatabase are valid only in a codeunit with Subtype = Upgrade (such a codeunit runs at publish, so the corpus holds none: .github/scripts/check-install-triggers.py). (two diagnostics). |
| 0960 | AL0132 | Record.IsDirty() exists from BC 29 (AL 18); BC 27 and 28 reject it. Runtime tests for BC 29: tests/al-language/lt-ac. |
| 0961 | AL0134 | The DataSourceContext type exists from BC 29. Runtime test for BC 29: tests/al-language/testing/general/ACContexts.al. |
| 0962 | AL0134 | The TestHandlerContext type exists from BC 29. Runtime test for BC 29: tests/al-language/testing/general/ACContexts.al. |
| 0963 | AL0126 | IsolatedStorage.Get with an IsolationLevel exists from BC 29. Runtime tests for BC 29: tests/al-language/lt-ac. |
| 0964 | AL0132 | ModuleInfo.ContextSensitiveHelpUrl, EULA, Help and PrivacyStatement exist from BC 29. Runtime tests for BC 29: tests/al-language/lt-ac. (4 diagnostics) |
| 0965 | AL0133 | NavApp.GetResource, GetResourceAsText and GetResourceAsJson with an AppId exist from BC 29. Runtime tests for BC 29: tests/al-language/lt-ac. (4 diagnostics) |
| 0966 | AL0126, AL0132 | NavApp.ListResources(AppId) and NavApp.ListAppsWithPublicResources exist from BC 29. Runtime tests for BC 29: tests/al-language/lt-ac. (2 diagnostics) |
| 0967 | AL0895 | The Native attribute on a procedure with a body outside the platform symbols app. (2 diagnostics) |
| 0968 | AL0112 | The Scope attribute takes OnPrem, Internal or Cloud; any other value is reported as an unknown attribute. |
| 0969 | AL0195 | InherentPermissions with a permission letter that is not R, I, M or D. |
| 0970 | AL0433 | A table with ObsoleteState = Removed is used as a record variable. A codeunit cannot be Removed (AL0169), a table can. |
| 0971 | AL0112 | The RequiredPending attribute exists from BC 29. |
| 0972 | AL0772 | RequiredPermissions is only valid on an external business event. |
| 0973 | AL0187, AL0296 | RunOnClient on a procedure: it is only valid on variables, and it has scope OnPrem. (2 diagnostics) |
| 0974 | AL0187, AL0296 | SuppressDispose on a procedure: it is only valid on variables, and it has scope OnPrem. (2 diagnostics) |
| 0975 | AL0187, AL0296 | WithEvents on a procedure: it is only valid on variables, and it has scope OnPrem. (2 diagnostics) |
| 0976 | AL0187 | SecurityFiltering on a procedure (it belongs on a Record variable: tests/al-language/reports/runtime/ACAttributes.al). |
| 0977 | AL0187 | InDataSet on a procedure. The attribute is deprecated (AL0667 warning) and valid only on variables. |
| 0978 | AL0243 | The TestPermissions attribute on a procedure of a codeunit that is not a test codeunit. |
| 0979 | AL0132 | TestPermissions has Disabled, Restrictive, NonRestrictive and InheritFromTestRunner; there is no Normal. |
| 0980 | AL0619 | The Caption attribute on a procedure of a test codeunit (a plain codeunit accepts it). With ServiceEnabled it compiles: tests/al-language/reports/runtime/ACAttributes.al. |
| 0981 | AL0296 | A procedure with [Scope('OnPrem')] called from the same Cloud app. |
| 0982 | AL0296 | A procedure with [Scope('Internal')] called from the same Cloud app. |
| 0983 | AL0296 | The HttpClientHandler attribute in a Cloud app (it has scope OnPrem). |
| 0984 | AL0241 | An HttpClientHandler procedure without parameters. |
| 0985 | AL0241 | A ReportHandler procedure without the Report parameter. Runtime test: tests/al-language/reports/runtime/ACAttributes.al. |
| 0986 | AL0243 | The ReportHandler attribute in a codeunit that is not a test codeunit. |
| 0987 | AL0112 | The TestDataSource attribute exists from BC 29. |
| 0988 | AL0595 | On BC 29 the TestDataSource attribute names a codeunit that must implement ITestDataSource. |
| 0989 | AL0175 | PageStyle is option-like: it supports = and <> but not an ordering operator. The same holds for HttpRequestType, AuditCategory, SecurityOperationResult and PageBackgroundTaskErrorLevel. |
| 0990 | AL0132, AL0122 | HttpRequestType is option-like: no AsInteger, and an Integer cannot be assigned. The same holds for PageStyle, AuditCategory, SecurityOperationResult and PageBackgroundTaskErrorLevel. (2 diagnostics) |
| 0991 | AL0132 | A page calls a procedure that the control add-in does not declare. Runtime test for the valid call: tests/al-language/datatypes/testpage/data-type/ACControlAddIn.al. |
| 0992 | AL0458 | WithEvents on a variable of a type that has no events (OnPrem app). Runtime test for a DotNet variable: tests/al-language-onprem-dotnet/dotnet/general/AcDnAttributes.al. |
| 0993 | AL0458 | RunOnClient on a Boolean variable (OnPrem app): the attribute is valid only on DotNet variables. Runtime test: tests/al-language-onprem-dotnet/dotnet/general/AcDnAttributes.al. |
| 0994 | AL0895 | The Native attribute needs runtime 17.0; at that runtime a procedure with a body outside the platform symbols app is rejected (once for the object, once for the attribute). (2 diagnostics) |
| 0995 | AL0666 | The DataSourceContext type needs runtime 18.0 (BC 29 and later). An app below that runtime gets AL0666 on every BC major (the AL 16 and 17 compilers' verdict for BC 27 and 28 is in cases 0961, 0962, 0971). |
| 0996 | AL0666 | The TestHandlerContext type needs runtime 18.0 (BC 29 and later). An app below that runtime gets AL0666 on every BC major (the AL 16 and 17 compilers' verdict for BC 27 and 28 is in cases 0961, 0962, 0971). |
| 0997 | AL0666 | The RequiredPending attribute needs runtime 18.0 (BC 29 and later). An app below that runtime gets AL0666 on every BC major (the AL 16 and 17 compilers' verdict for BC 27 and 28 is in cases 0961, 0962, 0971). |
| 0998 | AL0666 | The BC 29 methods Record.IsDirty, IsolatedStorage.Get with an IsolationLevel, ModuleInfo.ContextSensitiveHelpUrl, EULA, Help, PrivacyStatement and the NavApp resource methods need runtime 18.0. An app declared at runtime 16.0 gets AL0666 for each, on every BC major; the corpus app itself uses runtime 18.0 on BC 29 and guards them with BC29PLUS. (14 diagnostics) |
| 1040 | AL0175 | A Char minus a Text literal of two characters or of none, and the same literals minus a Char (four diagnostics). A one-character literal compiles. |
| 1041 | AL0122 | A Char minus a one-character literal is an Integer and cannot be assigned to a Text; a Char plus a two-character literal is a Text and cannot be assigned to an Integer (two diagnostics). |
| 1050 | AL0124 | XmlPort fieldelement: Occurrence belongs to attributes; elements use MinOccurs and MaxOccurs. |
| 1051 | AL0124 | XmlPort textelement: Occurrence belongs to attributes; elements use MinOccurs and MaxOccurs. |
| 1052 | AL0124 | XmlPort tableelement: Occurrence belongs to attributes; elements use MinOccurs and MaxOccurs. |
| 1053 | AL0169 | XmlPort fieldattribute: Occurrence takes Optional or Required. |
| 1150 | AL0122 | A Text character by index plus or minus a one-character literal is an Integer: it does not assign to a Text (three statements). |
| 1060 | AL0316 | A tree repeater whose IndentationColumn is a Decimal field. |
| 1360 | AL0271 | A page extension adds to area Creation of a ListPart page that declares no actions (a ListPart has no implicit Creation area). |
| 1361 | AL0193 | SetFilter on a Decimal field with a %1 placeholder whose value is a Text constant. |
| 1061 | AL0316 | A tree repeater whose IndentationColumn is a Text field. |
| 1062 | AL0316 | A tree repeater whose IndentationColumn is an Option field. |
| 1696 | AL0161 | Rec.CurrFieldNo in a table extension procedure is inaccessible; the unqualified CurrFieldNo := 10 compiles. |
| 1063 | AL0171 | An XmlPort table element sets LinkFields but no LinkTable. |
| 1090 | AL0132 | CurrPage.PromptMode is set to PromptMode::Lookup on a PromptDialog page: PromptMode has no member Lookup. |
| 1091 | AL0124 | ApplicationArea on a page group: the property is not available on a group. |
| 1270 | AL0270 | A page extension adds to an area name that is not a layout area (FactBoxes is accepted even when the base page does not declare it). |
| 1140 | AL0133 | RecordRef.GetTable with a RecordRef argument (a Variant that holds the RecordRef compiles). |
| 1141 | AL0196 | Record.TestField(Field, Value) with a Byte variable: ambiguous between the Integer and BigInteger overloads. |
| 1530 | AL0369 | A for loop over an Integer control variable with a BigInteger literal end bound above the Integer range. |
| 1531, 1532, 1533 | AL0172 | Unary minus on an Option variable, on an Option table field, and on an Enum. |
| 1534 | AL0530 | A Code[2049] variable (Code[1025] to Code[2048] compile). |
| 1535, 1536 | AL0154 | A Code[2049] and a Text[2049] table field. |
| 1537 | AL0581 | A Code[0] variable. |
| 1538 | AL0133 | A Code[20] variable passed to a var Text parameter. |
| 1539 | AL0133 | A Text[100] table field passed to a var Code[20] parameter. |
| 1540, 1541, 1542 | AL0204 | BC 27/28 only (AL 16 and 17): a CalcFormula or TableRelation where clause that filters an Integer or Enum field by a BigInteger field (AL 18 and later warn, AL0662/AL0663). |
| 1080 | AL0777 | Guid assigned to Text[10]. |
| 1120 | AL0132 | A TestRequestPage data item (TestFilter) has no SetRange, GetRangeMin or GetRangeMax. |
| 1121 | AL0721 | A report rendering section without DefaultRenderingLayout. |
| 1122 | AL0379 | A report column name with a space. |
| 1160, 1161 | AL0196 | A Decimal variable and a Decimal literal passed to a procedure whose only overloads take Integer and BigInteger. |
| 1162 | AL0193 | CopyArray with a two-dimensional destination and a one-dimensional source. |
| 1170 | AL0132 | CommitBehavior with a member other than Ignore and Error. |
| 1171 | AL0238 | The CommitBehavior attribute without its argument. |
| 1172 | AL0433 | The removed User Group Member table. |
| 1180 | AL0169 | A report layout with ObsoleteState = Removed (a layout takes only No and Pending). |
| 1190, 1191 | AL0122 | A Boolean assigned to a Text and to a Code variable. |
| 1192 | AL0111 | A number literal with an exponent (1e19) is a syntax error. |
| 1193 | AL0122 | A Date assigned to a DateTime variable. |
| 1240 | AL0296 | OnPrem-scoped platform tables of BC 28 and 29 used from a Cloud app (the BC 27 list is 0020 to 0024). |
| 1241 | AL0162 | Triggers of other object types (OnRun, OnInsert, OnValidate, OnAction, OnPreReport, OnBeforeOpen, ...) in a page extension. |
| 1242 | AL0440 | Foo(var A: Integer) next to Foo(A: Integer): var does not make a different signature. |
| 1243 | AL0440 | Two procedures with the same name and parameter types in a table, a page and a report. |
| 1244 | AL0124 | assemblyProbingPaths in app.json of a Target = OnPrem app at runtime 16.0. |
| 1245 | AL0124 | assemblyProbingPaths in app.json of a Cloud app at runtime 18.0. |
| 1246 | AL0132 | An unknown field of a table that has a table extension, and of a table of a dependency app. |
| 1247 | AL0118 | A bare call of an unknown name in a report extension, a table extension, a query trigger and an xmlport trigger. |
| 1248 | AL0197 | Two table extensions and two report extensions of one name. |
| 1249 | AL0133 | An enum value passed by value to a parameter of another enum type without AssignmentCompatibility. |
| 1250 | AL0122 | Integer from a Text variable, Code from an Integer, Text from an Integer expression. |
| 1251 | AL0122 | A two-character literal assigned to a BigInteger and to a Decimal. |
| 1252 to 1258 | AL0591, AL0314 | Cue group, file upload, freeze column, grid, indentation and tree properties on a plain group. |
| 1259, 1260 | AL0591 | CuegroupLayout and GridLayout on a repeater. |
| 1261 | AL0171 | SubPageLink on a system part. |
| 1262 | AL0171 | SubPageView on a system part. |
| 1263 | AL0543 | ContextSensitiveHelpPage on a page extension without the manifest property contextSensitiveHelpUrl. |
| 1264 | AL1150 | A contextSensitiveHelpUrl in app.json that is not a URL. |
| 1310 | AL0296 | File.IsPathTemporary from a Cloud app. |
| 1311 | AL0296 | File.Download from a Cloud app. |
| 1312 | AL0296 | Database.DataFileInformation from a Cloud app. |
| 1210 | AL0240 | A ModalPageHandler with a Page parameter and no var Response: Action. |
| 1211 | AL0241 | A ModalPageHandler with a TestPage parameter and a Response parameter. |
| 1212 | AL0132 | A TestPage has no Delete method for the standard Delete action. |
| 1370 | AL0779 | ModifyAll on a FlowField (Sum, Lookup); ModifyAll on a FlowFilter and assignments to either compile (corpus #664 item 4). |
| 1371 | AL0777 | A Guid assigned to Text[10] or Code[20] overflows; Code[50] and Text take it (corpus #664 item 5). |
| 1372 | AL0774 | exit(false) / exit(true) in a [TryFunction]; a bare exit compiles (corpus #664 item 6). |
| 1373 | AL0896 | FlowFields whose CalcFormula forms a cycle, directly or through a second FlowField (corpus #664 item 9). |
| 1374 | AL0873 | continue outside a loop (corpus #664 item 11). |
| 1375 | AL0855, AL0155, AL0379 | A variable named ""; a query data item and column named "" (corpus #664 item 13). |
| 1376 | AL0926, AL0104 | Table fields and keys after a procedure (corpus #664 item 15). BC 29 (AL 18.0); BC 27 and 28: 4886. |
| 1377 | AL0582, AL0922 | A local procedure, and a Scope OnPrem procedure, as an interface implementation (corpus #664 item 19). |
| 1378 | AL0104, AL0107 | '?' or '*' in a variable name (corpus #664 item 22). |
| 1379 | AL0224, AL0111, AL0104, AL0198 | Nested block comments; braces used as a comment in a procedure body (corpus #664 items 23, 24). |
| 1380 | AL0353, AL0815 | A query column whose source is a FlowFilter (corpus #664 item 5). |
| 1381 | AL0190 | Time literals with fewer than six digits: 2359T, 1130T, 12T, 123T (corpus #664 item 27). |
| 1382 | AL0111, AL0224, AL0104 | Lower-case literal suffixes 0d, 0t, 0dt, 20200101d, 120000t; DMY2Date(1, , 2020) (corpus #664 items 28, 34). |
| 1383 | AL0623, AL0622 | A #region that starts outside an #if and ends inside it (corpus #664 item 29). |
| 1384 | AL0831, AL0582 | A [TryFunction] as an interface implementation (corpus #664 item 6). |
| 1385 | AL0806 | Record "18": a quoted object id (corpus #664 item 31). |
| 1386 | AL0870, AL0224, AL0111 | @ not followed by a quote (corpus #664 item 11). |
| 1387 | AL0165, AL0750, AL0118 | Trigger called directly; chained enum value; "17".DeleteAll and Customer.Count without a variable (corpus #664 items 30, 32, 33). |
| 1388 | AL0185, AL0851 | 'as' with a target that is not an interface (corpus #664 item 19). |
| 1389 | AL0159 | Blob and TestPage as return types; the other complex types and the Http types compile (corpus #664 items 35, 36). |
| 1490 | AL0839 | a table and its table extension in the same app both set `Caption` (same XLIFF trans-unit id; Caption on a table extension alone compiles) |
| 1491 | AL0404 | `Clustered` and `Unique` on a key that a table extension adds (`MaintainSqlIndex = false` compiles) |
| 1492 | AL0246 | `CompressionType` on a table extension |
| 1493 | AL0690, AL0687 | `IncludedFields` on the primary key / a secondary key whose `IncludedFields` names a primary-key field |
| 1494 | AL0246 | `DataPerCompany` on a table extension |
| 1495 | AL0525 | a table extension of the system table `User` and of the virtual table `Integer` |
| 1496 | AL0564 | a table extension of a table with `Extensible = false` |
| 1497 | AL0440 | a table extension procedure with the name (case-insensitive) and parameter types of a procedure of its table (an overload compiles) |
| 1498 | AL0404 | `SqlTimestamp` on a field that a table extension adds |
| 1499 | AL0171 | `modify()` of a base table field in a table extension sets `CalcFormula` |
| 1500 | AL0926 | a table that declares `fieldgroups` before `keys`. BC 29 (AL 18.0); BC 27 and 28: 4887. |
| 1501 | AL0246 | a page extension changes `ApplicationArea` of a base part with `modify` (on a field control it compiles) |
| 1502 | AL0378 | triggers in a page extension of a Role Center page (one diagnostic per trigger) |
| 1503 | AL0322 | a page extension `modify()` sets `Editable` to a procedure call (a constant or a Boolean variable compiles) |
| 1200 | AL0666 | BC 27 only: JsonToken.SelectTokens needs runtime 17. |
| 1340 | AL0122 | BC 28 and 29: the result of Page.Run(FullyQualifiedName, Record, FieldNo) assigned; the overload returns nothing. |
| 1341 | AL0133 | BC 28 and 29: Page.Run with a fully qualified name and a FieldRef (no such overload). |
| 1570 to 1572 | AL0187 (and AL0666 on BC 27 and 28) | [RequiredPending] on an interface method; one case per BC major (corpus #664 item 19). |
| 1573 | AL0625 | #define after the first token of a file (corpus #664 item 29). |
| 1574 to 1576 | AL0629, AL0631 | Preprocessor operators that do not exist: '!', '&&', '== true' (corpus #664 item 29). |
| 1390 | AL0304 | A local variable name of 121 characters (120 compile). |
| 1391 | AL0121 | Two local variables whose names differ only in letter case. |
| 1392 | AL0757 | From BC 28: a global variable `_operator` and a procedure `Operator` in one codeunit: both metadata names clash. |
| 1393 | AL0117 | `continue;` with a local variable named Continue in scope reads as the bare variable. |
| 1394 | AL0309 | A table with 41 keys (40 compile). |
| 1395 | AL0154 | A table field of type Text[2049] (Text[2048] compiles). |
| 1396 | AL0368 | An array with 11 dimensions (10 compile). |
| 1397 | AL0146 | An array of 1,000,001 elements (1,000,000 compile). |
| 1398 | AL0155 | An enum extension declares the same value name and ordinal twice: duplicate name only, no AL0231. |
| 1399 | AL0231 | An enum extension declares one ordinal twice under two names. |
| 1400 | AL0118 | Another procedure names a member of an option parameter through the parameter name. |
| 1401 | AL0405 | `case Enum::"X" of` with the enum type instead of a value. |
| 1402 | AL0311 | `E.FromInteger(1)` on an enum instance. |
| 1403 | AL0156 | A page field whose source expression is the name of an enum object. |
| 1404 | AL0103 | A for loop with an Integer control variable and a literal bound outside the Integer range. |
| 1405 | AL0122 | `Txt := Cond ? '1' : ''`: the Char true branch sets the type and the empty Text literal does not convert. |
| 1406 | AL0122 | `V := Cond ? CurrentDateTime() : Today()` into a Variant: the Date branch does not convert to DateTime. |
| 1407 | AL0666 | BC 27 and 28: a bare IsDirty() in a TableNo codeunit's OnRun binds to Record.IsDirty (runtime 18.0) before the local procedure. |
| 1408 | AL0757 | BC 27: a global variable `_operator` and a procedure `Operator`: error on the variable, only warning AL0758 on the procedure. |
| 1680 | AL0757 | Two event publishers, and two event subscribers, named `Foo Bar` and `Foo_Bar` in one codeunit. |
| 1681 | AL0155 | Two event publishers with one name and different parameter types; an event publisher named `Run` in a codeunit. |
| 1682 | AL0286, AL0283, AL0287 | An event publisher with a statement, a return value, a local variable, a local Label. |
| 1683 | AL0132 | An event subscriber with `ObjectType::TableExtension`. |
| 1684 | AL0118 | A table event subscriber naming the table with `Table::Customer` instead of `Database::Customer`. |
| 1685 | AL0288 | A subscriber declares `var` on a parameter the publisher passes by value. |
| 1686 | AL0284 | Subscriber parameter types: Enum as Integer, Option as Integer or Enum, a GlobalVarAccess global as Text, RunTrigger as Integer. |
| 1687 | AL0282 | Subscriber parameters matching no publisher parameter: RunTrigger on OnAfterValidateEvent, `Record` instead of `Rec`, an unknown global. |
| 1616 | AL0865 | A chartpart control in a page layout: the control type is not supported (an error on every leg, not the AL0864 warning). |
| 1728 | AL0172 | Unary minus on an Option variable (`-Alignment`). |
| 1729 | AL0172 | Unary minus on an Enum variable. |
| 1730 | AL0530 | A `Code[2049]` variable: the maximum for a Code variable is 2048 (Code[1025] compiles). |
| 1731 | AL0154 | A `Code[2049]` table field: the maximum for a Code field is 2048. |
| 1732 | AL0103 | A for loop over an Integer with the end bound literal 100000000000000. |
| 1733 | AL0369 | The same for loop with the BigInteger literal 100000000000000L as end bound. |
| 1734 | AL0427 | An Enum lookup FlowField over a BigInteger field. |
| 1735 | AL0103 | `InitValue = 3000000000` on an Integer field. |
| 1832 | AL0133 | A BigText passed to "Base64 Convert".FromBase64: no overload takes a BigText. |
| 1833 | AL0122 | A BigText assigned to a Text variable: no implicit conversion. |
| 1864 | AL0132 | A TestPage cannot reach a system part, file upload action, custom action, view or user control. |
| 1865 | AL0171 | SubPageLink and SubPageView on a system part. (two diagnostics) |
| 1866 | AL0543 | ContextSensitiveHelpPage on a page extension without the manifest property contextSensitiveHelpUrl. |
| 1888 | AL0779 | ModifyAll on a FlowField with RunTrigger = true. |
| 1430 | AL0528 | API page field control names with a space or a quoted special character (digit inside, leading digit, underscore compile). (two diagnostics) |
| 1431 | AL0666 | Importance = Optional on a page field: not available in the app runtime. |
| 1432 | AL0298 | StyleExpr set to a PageStyle variable. |
| 1433 | AL0155 | A page field and a page action with the same name. (two diagnostics) |
| 1434 | AL0155 | An action group and an action inside it with the same name. (two diagnostics) |
| 1435 | AL0844 | BlankZero on a Guid table field and on a page control bound to it. (two diagnostics) |
| 1436 | AL0843 | DecimalPlaces on page fields whose source is an Integer variable or the literal 0 (0.0 compiles). (two diagnostics) |
| 1437 | AL0114 | AutoFormatType set to a value of the enum "Auto Format" (integer literal expected). |
| 1438 | AL0204 | RunPageLink from a Text field to an Option field and to an Enum field. (two diagnostics) |
| 1439 | AL0255 | A request page action with RunObject = page and RunPageView. |
| 1440 | AL0107 | XMLport FieldValidate = true / false (each also AL0116; Yes, No, Undefined compile). (four diagnostics) |
| 1441 | AL0397 | A report column named like the hidden format column of a Decimal column (AmountFormat). |
| 1442 | AL0196 | System.GetUrl with a Variant record argument: ambiguous between the Table and RecordRef overloads. |
| 1443 | AL0676 | A codeunit with a protected var section. |
| 1444 | AL0371 | BigInteger assigned a product of Integer literals that overflows Integer. |
| 1445 | AL0198 | `internal interface` (access modifier before the keyword). |
| 1446 | AL0118 | A page field whose source is the bare name SystemId, with the feature NoImplicitWith. |
| 1450 | AL0166 | Record.SetRange with one argument that is an enum or option value, not a field. |
| 1451 | AL0118 | Record.SetCurrentKey with the name of a key instead of its fields. |
| 1452 | AL0779 | Record.ModifyAll on a FlowField (own FlowField and Customer."Balance (LCY)"). |
| 1453 | AL0224, AL0104 | Record.Get with an empty argument in the middle of the key values. |
| 1470 | AL0827 | Record.CalcSums with a Sum FlowField as the only argument and as the second argument. (two diagnostics) |
| 1471 | AL0223 | OptimizeForTextSearch = true on a Lookup FlowField of type Text. |
| 1472 | AL0223 | OptimizeForTextSearch = true on a FlowFilter field of type Text. |
| 1473 | AL0124 | TableIDExpr on a TableFilter field of a table. |
| 1510 | AL0175 | An Integer on the left of + with a Date on the right (Date + Integer compiles). (three diagnostics) |
| 1511 | AL0175 | An Integer minus a Date. |
| 1512 | AL0175 | An Integer on the left of + and - with a Time or a DateTime on the right. (four diagnostics) |
| 1600 | AL0245 | A local UI handler procedure (ModalPageHandler, MessageHandler). (two diagnostics) |
| 1601 | AL0192 | TestPage.OK() and Cancel() as plain statements: the TestAction return value must be used. (two diagnostics) |
| 1602 | AL0132 | A TestPage has no Delete or DeleteRow method. (two diagnostics) |
| 1608 | AL0518 | a [ModalPageHandler] and a [MessageHandler] with the same name (overloads) in one test codeunit (a handler plus a plain same-name procedure compiles) |
| 1609 | AL0499 | [HandlerFunctions] names a handler declared in another test codeunit |
| 1610 | AL0378 | an OnAction trigger on an action of a Role Center page (a RunObject action compiles) |
| 1632 | AL0132 | A TestPage of the base page names a procedure that a page extension adds. |
| 1633 | AL0666 | BC 27 only: Page.Run, Page.RunModal and Report.Run with a RecordRef in the place of the record. (three diagnostics) |
| 1634 | AL0133 | BC 28 and 29: Page.Run, Page.RunModal and Report.Run with a RecordRef in the place of the record. (three diagnostics) |
| 1640 | AL0350 | A query OrderBy names the same column twice. |
| 1641 | AL0815, AL0353 | A query column whose source is a FlowFilter field. |
| 1648 | AL0347 | A query column with Method = Min over a Code field. |
| 1649 | AL0347 | A query column with Method = Max over a Date field. |
| 1656 | AL0161 | A report trigger calls a procedure of a part of its request page (from the request page OnOpenPage it compiles). |
| 1672 | AL0162 | A report extension modify() of a base data item declares OnAfterGetRecord. |
| 1736 | AL0133 | Text[100] field passed to a var Code[20] parameter |
| 1744 | AL0107, AL0104 | Dictionary of [Guid, Option]: Option is not a type argument, the parser wants option members. |
| 1745 | AL0104 | Dictionary of [Guid, Option "a","b"] does not parse either. (two diagnostics) |
| 1746 | AL0107, AL0104 | List of [Option] does not parse. |
| 1747 | AL0408 | Dictionary of [Text, Variant] and List of [Variant]. (two diagnostics) |
| 1748 | AL0408 | Dictionary of [Integer, Record ...] and List of [Record ...] (List of [RecordRef] compiles). (two diagnostics) |
| 1749 | AL0408 | List of [Blob]. |
| 1750 | AL0133 | A Dictionary or a List passed to a var Variant parameter. (two diagnostics) |
| 1752 | AL0831 | A [TryFunction] procedure as the implementation of an interface method. |
| 1784 | AL0133 | A Record passed to a var Variant parameter. |
| 1785 | AL0777 | A Guid (variable or SystemId) assigned to a Code[20]. (two diagnostics) |
| 1786 | AL0133 | BC 28 and 29: Codeunit.Run(Id, RecordRef): no overload takes a RecordRef. |
| 1787 | AL0666 | BC 27 only: Codeunit.Run(Id, RecordRef) matches an overload that needs runtime 17.0. |
| 1788 | AL0157 | A variable of type Blob. |
| 1792 | AL0175 | `FieldRef.Value = Text`: '=' between Joker and Text. |
| 1793 | AL0175 | `FieldRef.Value = 2`: '=' between Joker and Integer. |
| 1794 | AL0175 | A Variant compared with a Text using '='. |
| 1800 | AL0884 | TestHttpResponseMessage status codes 300 and 304: redirect codes are not permitted. (two diagnostics) |
| 1801 | AL0883 | TestHttpResponseMessage status codes 399, 99, 600, 599 and 0: not valid HTTP status codes. (five diagnostics) |
| 1816 | AL0132 | JsonObject has no RemoveAll method. |
| 1817 | AL0132 | JsonArray has no RemoveAll method. |
| 1818 | AL0132 | JsonObject has no Clear method (Clear(variable) empties it). |
| 1819 | AL0132 | JsonArray has no Clear method (Clear(variable) empties it). |
| 1824 | AL0666 | BC 27 only: JsonToken.SelectTokens needs runtime 17. |
| 1776 | AL0612 | An interface that declares a trigger: an interface member must be a procedure. |
| 1777 | AL0675 | DefaultImplementation that lists the same interface twice. |
| 1778 | AL0675 | An enum value's Implementation that lists the same interface twice. |
| 1779 | AL0187, AL0919 | [Scope('Cloud')] on an interface member. |
| 1780 | AL0132 | BC 29: a default interface method called on a codeunit variable whose codeunit does not declare it. |
| 1781 | AL0922 | BC 29: a [Scope('OnPrem')] procedure overrides a default interface method. |
| 1782 | AL0231 | An enumextension of Base Application "Sales Line Type" reuses an ordinal of the base enum (ordinal 6 compiles). |
| 1872 | AL0122 | `V := Cond ? D : DT` (Date true, DateTime false): the DateTime branch does not convert to Date. |
| 1873 | AL0122 | `'K' in [TLo .. THi]` and `'K' in ['a' .. THi]`: a one-character literal is a Char and the Text range ends do not convert. |
| 1874 | AL0122 | `'K' in [CLo .. CHi]` with Code range ends: the Code ends do not convert to Char. |
| 1875 | AL0135 | `continue;` in a codeunit whose only procedure Continue takes a parameter (read as a call without its argument). |
| 1280 | AL0220 | A page extension sets InsertAllowed to a variable instead of a literal. |
| 1281 | AL0220 | A page sets InsertAllowed to an expression instead of a literal. |
| 1410 | AL0440 | Overloads that differ only in the length of a Text parameter, or only in the return type. |
| 1411 | AL0243, AL0245, AL0240 | Handler attributes outside a test codeunit, on a local procedure, and with wrong signatures. |
| 1412 | AL0161 | A local procedure called through a handle of its own object (codeunit variable, Rec./xRec., CurrPage.). |
| 1413 | AL0161, AL0118 | An internal procedure of Base Application ("Assembly Line".ShowAssemblyDocument) called from this app. |
| 1414 | AL0440 | Two extensions of one page (and of one table) in one app declare the same procedure. |
| 1415 | AL0404 | A table extension field with AutoIncrement = true. |
| 1416 | AL0124 | The Owner property on a Blob field and on an Integer field. (two diagnostics) |
| 1417 | AL0450 | A field with ObsoleteState = Removed in an active key (table extension and table). (two diagnostics) |
| 1418 | AL0166 | Record.FieldCaption with an enum value instead of a field. |
| 1419 | AL0525 | A table extension of the system table "Record Link". |
| 1420 | AL0757 | A table extension field named Timestamp: clashes with SystemRowVersion. |
| 1421 | AL0163 | A table extension modify() trigger declares a local variable without var. |
| 1422 | AL0365 | A codeunit with Subtype = Upgrade and TableNo. |
| 1423 | AL0185 | A TableRelation to a misspelled table name. |
| 1424 | AL0800, AL0844 | ExtendedDatatype = RichContent on a Text and on a Blob table field. (three diagnostics) |
| 1425 | AL0433 | A field with ObsoleteState = Removed kept in a fieldgroup (Pending compiles). |
| 1426 | AL0433 | A field of Base Application with ObsoleteState = Removed named by a dependent app. |
| 1427 | AL0118, AL0132 | CurrFieldNo outside table and table extension code. |
| 1428 | AL0104, AL0107 | An attribute on a parameter. |
| 1429 | AL0296 | A Cloud app calls the OnPrem File Management / Excel Buffer methods UploadFile, ServerCreateDirectory, OpenBook, CreateBook. |
| 1560 | AL0196 | An Integer argument to overloads that differ only by the enum type is ambiguous. |
| 1712 | AL0296 | A permission set in a Cloud app names tabledata of the Scope = OnPrem table `User Property`. |
| 1713 | AL0296 | A permission set in a Cloud app names the table object of the Scope = OnPrem table `User Property`. |
| 1714 | AL0161 | A permission set names a codeunit that is Access = Internal in a dependency (System Application `Agent Impl.`). |
| 1715 | AL0195 | AccessByPermission on a page field names a page with R (only X is allowed). |
| 1716 | AL0195 | AccessByPermission on a page field names a codeunit with RIMD (only X is allowed). |
| 1717 | AL0195 | AccessByPermission on page actions names a report with M, a query with R and an xmlport with R. |
| 1718 | AL0195 | AccessByPermission on a page action names a table object with D (tabledata takes RIMD). |
| 1720 | AL0124 | ExcludedPermissionSets in a permissionsetextension (only a permissionset may exclude sets). |
| 1760 | AL0774 | `exit(false)` / `exit(true)` in a `[TryFunction]` without a return value (a bare `exit;` compiles) |
| 1768 | AL0582 | An interface implementation omits `temporary` on a `var` record parameter. |
| 1769 | AL0122 | An interface variable assigned from a field of an enum that does not implement the interface. |
| 1770 | AL0698 | A `case` statement over a Record value. |
| 1290 | AL0220 | A page sets its own Editable property to a page variable (controls accept an expression). |
| 1688 | AL0284 | Subscriber parameter types: Record Vendor for Record Customer, a Codeunit for a Record, Decimal for Integer. |
| 1689 | AL0271 | An action subscriber names the action by its caption (with and without the ampersand) or by an unknown name. |
| 1690 | AL0155 | A page has an action group and an action with the same name. |
| 1691 | AL0132, AL0161 | A table event subscriber reads `Rec.CurrFieldNo` (a table of another app, a table of the same app). |
| 1856 | AL0107 | An XmlPort Namespaces entry with the empty prefix written as `''` (the quoted identifier `""` compiles). |
| 1857 | AL0107 | An XmlPort Namespaces property written as one string `'soap=http://...'`. |
| 1960, 1961 | AL0501 | An event subscriber in a test codeunit without `EventSubscriberInstance = Manual` (the default, and StaticAutomatic written out). |
| 1992 | AL0193 | `Validate` of an Enum field with a Variant (writer QO). |
| 1993 | AL0122 | A Variant assigned to an Enum field of a record (writer QO; 0263 is the Enum variable). |
| 2000 | AL0322 | A field control of a page binds `Visible`, `Enabled` or `Editable` to a procedure call (writer QQ, AL Runner issue 3762; on an action it compiles with warning AL0573). |
| 2008 | AL0398 | A Decimal constant as a case label of an Option (writer QS; =, <>, <, > of Option and Decimal compile: types/PROptionInteger.al). |
| 2009 | AL0398 | Decimal constants in the `in` list of an Option (writer QS). |
| 2010 | AL0385 | IncludeCaption on a report column whose source is a global variable (writer QS; 0015 is an expression). |
| 2016 to 2039 | AL0104 / AL0105, AL0107 | A keyword as an unquoted parameter name, by value and after `var` (one file per word, both forms): `begin`, `procedure`, `trigger` give AL0104 ')' expected; `end`, `of`, `true`, `false`, `event`, `key`, `area`, `actions`, `chartpart`, `cuegroup`, `extends`, `fieldattribute`, `fieldelement`, `fieldgroups`, `pageextension`, `profileextension`, `tableelement`, `tableextension`, `textattribute`, `textelement` give AL0105; `var` gives AL0107; after `var` every word gives AL0107 first. The other diagnostics are the compiler's recovery (writer QT, AL Runner PR 5656). |
| 2040 | AL0224 | A variable named by a keyword (`"If": Integer`) used unquoted in a statement (writer QT, AL Runner PR 5642; quoted use compiles: misc/lt-bn3-identifiers/Bn3Labels.al). |
| 2048 | AL0132 | JsonArray has no Remove(JsonToken) method; RemoveAt removes by index (writer QV, AL Runner issue 5680). |
| 2061 | AL0122 | Ternary with a Boolean and an Integer branch, both orders, also into a Variant (writer QW, corpus issue 685). |
| 2062 | AL0777 | Ternary `Cond ? 'abc' : Guid`: the literal true branch sets a short Text type (writer QW). |
| 2063 | AL0369 | Ternary with a Byte or Char true branch and an Integer constant out of its range (writer QW). |
| 2064 | AL0122 | Ternary with a SecretText and a Text branch, both orders (writer QW). |
| 2065 | AL0122 | Ternary with two record types, a codeunit and an interface, two List types (writer QW). |
| 2066 | AL0130 | Ternary passed for a var parameter (writer QW). |
| 2067 | AL0122 | Ternary with an Integer condition (writer QW). |
| 2068 | AL0117 | Ternary used as a statement (writer QW). |
| 2069 | AL0122 | Ternary with a Date and an Integer branch, both orders (writer QW). |
| 2070 | AL0322 | Ternary in a page control's Visible or Editable property (writer QW). |
| 2071 | AL0196 | Bare and Rec. calls of a method that a table (cross-app fixture A) and a table extension of another app (fixture B) both declare, from a table extension in a third app (writer QY). |
| 2081 | AL0185 | A Record of the platform table Integer in a codeunit inside a namespace, without `using System.Utilities;` (writer RI). |
| 2082 | AL0185 | A report dataitem over the platform table Integer inside a namespace, without `using System.Utilities;` (writer RI). |
| 2110 | AL0118 | `Rec` in the OnOpenPage trigger of a report request page that declares no SourceTable (with SourceTable it compiles: report/lt-y-request-page/RsRequestPageRec.al) (writer RS). |
| 2111 | AL0118 | `Rec` in the OnOpenPage trigger of an xmlport request page that declares no SourceTable (with SourceTable it compiles: xmlport 88570 in xmlport/lt-y-xmlport-props/YXmlPortProps.al) (writer RS). |
| 2112 | AL0118 | `Rec` in the OnPreXmlPort trigger of an xmlport without a request page (with a request page SourceTable it compiles: xmlport 88570) (writer RS). |
| 2113 | AL0118 | `Rec` in the OnPreReport trigger of a report whose request page declares no SourceTable (with SourceTable it compiles: report 88562) (writer RS). |
| 2114 | AL0118 | `CurrPage` in the OnOpenPage trigger of an xmlport request page with SourceTable (`Rec` compiles there) (writer RS). |
| 2120, 2121 | AL0305 | A plain codeunit (no `Subtype = Test`) whose name has 31 / 36 characters (30 compiles: codeunit/TestScopeIsolationContracts.al) (writer SH). |
| 2122 to 2129 | AL0305 | A table, page, report, query, xmlport, table extension, page extension and report extension whose name has 31 characters (30 compiles for each; enum and enum extension names are not limited to 30: misc/lt-cv-odd-leads/CvEnumLongNames.al) (writer SH). |
| 2130 | AL0305 | A profile whose name has 31 characters (writer SH). |
| 2131 | AL0305 | A permission set whose name has 21 characters: "cannot exceed 20 characters" (20 compiles) (writer SH). |
| 2132 | AL0304 | An enum name of 119 characters in quotes: identifiers stop at 120 characters and the two quotes count (118 in quotes compile) (writer SH). |
| 2133 to 2135 | AL0304 | A field, procedure and local variable name of 121 characters (120 compiles; field names have no 30 character limit) (writer SH). |
| 2136 to 2146 | AL0264 | Two pages, reports, queries, xmlports, enums, table extensions, page extensions, enum extensions, report extensions, permission sets and permission set extensions with one id: both declarations are reported (writer SH). |
| 2147 | AL0264 | Three codeunits with one id: three diagnostics (writer SH). |
| 2148, 2149 | AL0264 | Cross-app: a codeunit / table with the id of an object of the app it depends on (XApp A): one diagnostic that names the other app; without the dependency it compiles (writer SH). |
| 2150 to 2166 | AL0139 | `exit(value)` in a table trigger, field trigger and procedure; page trigger, procedure and action; report trigger, data item trigger and procedure; xmlport trigger and procedure; query trigger and procedure; an event subscriber; a table extension trigger; a page extension procedure; an interface implementation without a return type (writer SH). |
| 2167 to 2170 | AL0135 | Too few arguments through a codeunit variable, a record variable, `Rec.`/bare inside the table, and `this.` (writer SH). |
| 2171 to 2173 | AL0126 | An overloaded procedure called with too few, no, or too many arguments: "No overload for method ... takes N arguments" with every candidate, not AL0135 (writer SH). |
| 2174 to 2188 | AL0135 | The signature text of AL0135 for Record, var Record, var temporary Record, Code[20], Option, Enum, Decimal, Date, var Integer, other scalar and complex parameter types, many parameters, return values and no arguments (writer SH). |
| 2214 | AL0157 | A variable of type TableFilter (writer SI, al-runner issue 5998). |
| 2238 to 2240, 2244 | AL0196 | In one app, a page extension procedure (local, or internal) with the name of a protected, public or internal base page procedure compiles, but a bare call of it is ambiguous (writer TI, al-runner issue 6043). A cross-app extension is accepted: pageext/lt-ext-local-same-name. |
| 2241 to 2243 | AL0440 | In one app, a protected or public page extension procedure with the name and parameters of a protected or public base page procedure (writer TI). A local base procedure never clashes. |
| 2262 to 2267 | AL0132 | `X::Value` where the table has a field X (enum A) and an enum type X exists: a member only A has in a procedure of a TableNo codeunit, a member only type X has in its OnRun trigger, a member only type X has in the table, in a page on it, and with a global or local variable X (writer UB, issue 6129). |
| 2300 | AL0223 | BC 29 and later: `TestHandlers` on a codeunit without `Subtype = Test` (the handler value itself is valid). |
| 2301 | AL0383 | BC 29 and later: `TestHandlers` names an enum value that the system enum TestHandler does not have. |
| 2302 | AL0189 | BC 29 and later: `[Test]` together with `[TestDataSource]` on one procedure. |
| 2303 | AL0240 | BC 29 and later: a `[TestDataSource]` procedure whose parameter is an Integer instead of `Interface ITestContext`. |
| 2305 | AL0261 | BC 29 and later: `TestHandlers` lists the same enum value twice (two different values are accepted: tests/al-language-testlibraries/testing/general/BiTestHandlerBehavior.al). |
| 4700 to 4716, 4760, 4761, 4765, 4772, 4775 | AL0124 | A property that a page layout member does not take (al-runner issue 10397). The texts stop after `in this context`: for these members the AL 16.4 compiler of BC 27 gives no more. One matrix case per member kind (area, group, repeater, cuegroup, fixed, grid, field, part, systempart, label, usercontrol): every property name some page layout member takes, except the ones the member takes itself, one diagnostic each. FileUploadAction and SubPageLink are left out: alc does not parse their values in some members (AL0104 and AL0198 instead). Area, group, repeater and field have a separate context case (4701, 4703, 4705, 4710) that puts two of the names, one in lower case, in the member under other parents (a nested group, a group without members, a fixed group, a cuegroup, FactBoxes, a Role Center, a Prompt area) and on other page types (Card, List, ListPart, CardPart, Worksheet, Document, RoleCenter, PromptDialog, API). The other kinds carry their contexts in the matrix case itself: two of the names, one in lower case, in the member inside a group (cuegroup, fixed, grid, label, usercontrol) or in Content (systempart); for part, in FactBoxes (one in lower case), a group and a Role Center. 4715 puts Caption on the area, ToolTip on a group and on a repeater, and ShowAsTree on a field, on a page of every PageType and on a page without PageType (without the names the PromptDialog, ConfigurationDialog and UserControlHost pages give AL0817, AL0506 and AL0874 instead); 4716 puts Caption on the PromptOptions area of a PromptDialog page and ShowAsTree on a field in it; 4760 puts one name the member lacks on each member kind the FactBoxes, RoleCenter, Prompt and PromptOptions areas take, and the file compiles without the names; 4761 puts such names on the members those areas do not take, and alc reports the AL0124 alone (without the names the file gives AL0216, AL0217, AL0429, AL0812 and AL0817 instead); the case headers list the placements. 4765 puts AssistEdit on a cuegroup, fixed, grid, part and usercontrol, ShowAsTree on a systempart and AboutText on a label, all directly in the Content area of a page of every PageType and of a page without PageType (without the names the part on the ListPart, CardPart, HeadlinePart and API pages gives AL0215 or AL0657, the members on the ConfigurationDialog page AL0506 and the UserControlHost page AL0874 instead). 4772 sets names an area, a group and a usercontrol do not take to expressions instead of literals (a page variable, a Rec field comparison, a name and a Rec field that do not exist, a negation, a procedure call; the usercontrol all six, the area all but the negation, the group a page variable, a comparison, a name that does not exist, a Rec field and a procedure call): AL0124 at each and nothing else. 4775 sets such names to the same six expressions on a repeater, a cuegroup, a fixed, a grid, a field, a label, a part and a systempart, and on a group sets SubPageView, TableRelation, DrillDownPageId, OptionCaption, DecimalPlaces, Importance, Image, BlankNumbers and ExtendedDatatype, whose literal values have a syntax of their own, to a page variable, a Rec field, a name that does not exist, a comparison or a procedure call: AL0124 at each and nothing else. |
| 4717, 4718, 4720 to 4729 | AL0577 | A view whose `layout` section is not allowed because SharedLayout is not set to false (al-runner issue 10398), one diagnostic per such view, at its `layout` keyword: SharedLayout absent or true, an empty `layout { }`, Filters plus a layout, movefirst and moveafter, the name and value in other case, and a view that a page extension or a page customization adds, with addfirst (4726, 4727), addlast (4717, 4718), addafter or addbefore (4728, 4729, 4718). |
| 4730 to 4749, 4751 to 4754, 4762 to 4764 | AL0537 | Views on a page that is not a List (al-runner issue 10399), one diagnostic at the `views` keyword: every other PageType (4730 to 4747), no PageType (4748), two views (4749), and the `views` section of a page extension or a page customization of a Card page or a page without PageType, an empty `addlast { }` included (4751 to 4754), a page extension of a page of every other PageType whose pages can be extended (4762), a page customization of those, of a page without PageType and, with an empty `addlast { }`, of a Card page (4763), and PageType `card` and `WORKSHEET`, a page extension of the `card` page included, while a page whose PageType is `LIST` declares a view and compiles (4764). |
| 4750 | AL0537, AL0577 | A Card page declares a view that changes the layout without SharedLayout: both diagnostics. |
| 4719, 4757 | AL0537 | A page extension (4719) or a page customization (4757) of a Card page adds a view with addlast: AL0537 at the `views` keyword. |
| 4755, 4756, 4758, 4759 | AL0533, AL0537 | A page extension (4755, 4756) or a page customization (4758, 4759) of a Card page adds a view with addafter (4755, 4758) or addbefore (4756, 4759): AL0537 at the `views` keyword, and AL0533 at the anchor, since the Card page has no view to anchor on. |
| 4766 | AL0454, AL0537, AL0564 | A page extension and a page customization each add a view to an API, ConfigurationDialog, PromptDialog and UserControlHost page: AL0537 at each `views` keyword, and the page cannot be extended: AL0454 at both for API, AL0564 at the extension for the other three. The ConfigurationDialog and PromptDialog pages set `Extensible = false`, which these types require (AL0223 without it, 0847); the UserControlHost page does not set it. |
| 4767, 4768 | AL0537, AL0577 | Three views that change the layout (modify), with SharedLayout absent, `false` and `true`: AL0537 at each `views` keyword and AL0577 at the `layout` of the views without SharedLayout and with `true`, not with `false`. 4767 declares them on a page of every PageType other than List and on a page without PageType (its Card page repeats 4750 so that the case covers every type); 4768 adds them with a page extension and a page customization to a page of every such PageType whose pages can be extended and to a page without PageType (4769 holds the four whose pages cannot). The RoleCenter page has no control, so its layouts are empty `layout { }`. |
| 4769 | AL0454, AL0537, AL0564, AL0577 | 4766 with the three views of 4768: AL0537 at each `views` keyword and AL0577 at the `layout` of the views without SharedLayout and with `true`, besides AL0454 and AL0564 as in 4766. |
| 4770 | AL0577 | The page extension and page customization views of 4768 on page Languages, a List page of the System Application app (`@depends System Application`; AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29 and AL 30 on BC 27, 28 and 29, against the Microsoft symbol packages 27.3, 28.5 and 29.0): AL0577 at the `layout` of the views without SharedLayout and with `true`, not with `false`, as on a page of the same app; no AL0537. A page of any other app than the System Application, the Base Application (4773) and cross-app fixture A (4774) is not measured. |
| 4771 | AL0577 | Views that a page extension and a page customization add to page Languages, a List page of the System Application app, with addlast, addafter and addbefore, the last two anchored on a view of their own with filters only (`@depends System Application`; AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29 and AL 30 on BC 27, 28 and 29, against the Microsoft symbol packages 27.3, 28.5 and 29.0): AL0577 at the `layout` of the views without SharedLayout, with an empty layout, with a quoted name (the message names the view without its quotes), with `SharedLayout = true` and with `sharedlayout = TRUE`, not with `SharedLayout = false` or `sharedlayout = FALSE`; no AL0537 and no AL0533. |
| 4773 | AL0577 | The page extension and page customization views of 4770 on page "Customer List", a List page of the Base Application app (the default dependencies; AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29 and AL 30 on BC 27, 28 and 29, against the Microsoft symbol packages 27.3, 28.5 and 29.0): AL0577 at the `layout` of the views without SharedLayout and with `true`, not with `false`, as on page Languages of the System Application; no AL0537. |
| 4774 | AL0577 | The same views on page "LT WD XA Apply", a List page of cross-app fixture A, an app that is not Microsoft's (`@depends AL Language XApp A`; the same compilers and symbol packages, with fixture A compiled by each at its major's runtime): AL0577 at the `layout` of the views without SharedLayout and with `true`, not with `false`, as on the List pages of the System Application and the Base Application; no AL0537. |

Accepted by the compiler, so not cases: an overload in a page extension (the name of a base procedure with other parameter types: tests/al-language/objects/pageextension/general/POLog.Codeunit.al), and a bare `exit;` in a procedure with a return value. Also accepted (writer SH, AL 30 on BC 27, 28 and 29): enum, enum extension, enum value, interface and control add-in names longer than 30 characters, a permission set name of 20 characters, field, procedure and variable names of 31 to 120 characters (misc/lt-cv-odd-leads/CvEnumLongNames.al, `LongNamesThatCompile`), objects of different types with one id, an id that an app it does not depend on also uses, and `exit(value)` in the page triggers that return a value (OnQueryClosePage, OnFindRecord, OnNextRecord, OnInsertRecord, OnModifyRecord, OnDeleteRecord, a field OnLookup). Measured for al-runner issues 10397 to 10399 (AL 30 on BC 27, 28 and 29), two kinds of evidence. No AL0124, which is not the same as compiling: each property name the language lists for a member kind, written in a member of that kind, gives no AL0124. None of those files compiles: the area probes fail with AL0666 ('ObsoleteState' is not available in runtime 18.0), the one on an API page also with AL0528 and the ones in a Prompt and a PromptOptions area also with AL0223, the others for other reasons (mostly values the probe left out or that do not fit its page, such as AL0186), and some names are rejected there with another code, for example AL0591 (0906, 0909) and AL0314 (0912); that list is not complete. Compiles, pinned by two compile checks: a view layout with SharedLayout = false in any case of the name and the value, with modify and with movefirst (tests/al-language/pages/view-layout/ViewLayoutSharedLayoutFalse.al), and a view with Filters and no layout, a view on a page with `PageType = list` in lower case, an empty `views { }` on a Card page and in a page extension of one, and a page extension of a List page that adds views with addfirst, addlast, addafter and addbefore, one with a layout and SharedLayout = false (tests/al-language/pages/view-layout/ViewsThatCompile.al).

## CI

The reusable workflow compiles apps that must build, so it cannot run these. A job of its own is needed per BC major: install the AL compiler of
that major (`bc-linux/scripts/install-al-compiler.sh <bc_version>`), stage the symbols of that major (the step that fills `symbols/` in
`bc-test-from-source.yml`), then run `check-must-not-compile.py --al AL --symbols symbols --bc-major <major> --al-major <AL major>`. The job needs no
BC container. Run locally with the tools in `~/.al-tool-cache` it passes today with AL 16.2, 17.0.34, 18.0.43 and 30.0.42 on the 27.0 symbols.
| 2260 | AL0416 | A control add-in procedure declares a return value (writer TZ). |
| 2261 | AL0783 | A page extension calls a procedure of the base page's usercontrol (writer TZ). |
| 2310 | AL1039 | app.json `"runtime": "14"` (writer Y10). |
| 2311 | AL1039 | app.json `"runtime": 14` (writer Y10). |
| 2312 | AL1039 | app.json `"runtime": 14.0` (writer Y10). |
| 2313 | AL1039 | app.json `"runtime": "abc"` (writer Y10). |
| 2314 | AL1039 | app.json `"runtime": "14.0.0"` (writer Y10). |
| 2315 | AL1039 | app.json `"runtime": "15.0.0.0"` (writer Y10). |
| 2316 | AL1039 | app.json `"runtime": "14."` (writer Y10). |
| 2317 | AL1039 | app.json `"runtime": ".0"` (writer Y10). |
| 2318 | AL1039 | app.json `"runtime": "-1.0"` (writer Y10). |
| 2319 | AL1043 | app.json `"runtime": "0.0"` (writer Y10). |
| 2320 | AL1043 | app.json `"runtime": "19.0"` (writer Y10). |
| 2321 | AL1043 | app.json `"runtime": "99.0"` (writer Y10). |
| 2330, 2331 | AL0301 | a Label declaration with a trailing comma after a property (`Locked = true,;`, `Comment = 'c',;`); a comma right after the text compiles: tests/al-language/datatypes/label/data-type/TxCLabel.al (writer Y12). |
| 2332 | AL0107 | a Label declaration with two commas after the text (`'T',,;`) (writer Y12). |
| 2333, 2334 | AL0305 | a permission set with `Assignable = false` / no `Assignable` and a 31-character name: "cannot exceed 30 characters" (21 to 30 compile: tests/al-language/objects/permissionset/properties/assignable/Y12PermSetNames.al; `Assignable = true` is limited to 20, case 2131) (writer Y12). |
| 2335 | AL0460 | a [RunOnClient] [WithEvents] DotNet variable in a codeunit (OnPrem app): client-side events are allowed only on pages and page extensions; the same declaration on a page compiles: tests/al-language-onprem-dotnet/language/attributes/runonclient/Y16RunOnClientShapes.al (writer Y16). |
| 2350 | AL0427 | an Enum lookup FlowField over an Option field (the Option lookup FlowField over an Enum field compiles: tests/al-language/objects/table/properties/calcformula/LTY20FLOptLookup.Codeunit.al) (writer Y20). |
| 2351 to 2354 | AL0270 | a page extension adds to area(FactBoxes) of a ListPart, CardPart, RoleCenter or HeadlinePart page that declares none; Card, List, Worksheet, Document, ListPlus, StandardDialog, ConfirmationDialog and NavigatePage pages accept it: tests/al-language/pages/extensions (writer Y20). |
| 2355 | AL0791 | a DotNet variable named A.B.C is namespace + alias: a name with namespaces no app declares (OnPrem app) (writer Y20). |
| 2356 | AL0161 | a table extension uses a plain `var` global of another extension of the same table in the same app; with `protected var` it compiles: tests/al-language/objects/tableextension/general/LTY20TableExtSibGlobals.Codeunit.al (writer Y20). |
| 2357, 2358 | AL0185 | a DotNet variable naming the .NET full type name of a type the app declares under another alias, quoted / unquoted (OnPrem app); `DotNet System.DateTime` compiles because System Application declares alias DateTime in namespace System: tests/al-language-onprem-dotnet/dotnet/dotnet-fullname/Y20DotNetFullTypeName.al (writer Y20). |
| 2359 | AL0275 | an app declares outside a namespace a dotnet alias with the name of a System Application alias (String): the bare alias is ambiguous (OnPrem app) (writer Y20). |
| 2365 to 2372 | AL0129, AL0126, AL0135, AL0133 | the assignment form `X.M := v` of a method-like member where M has no single one-parameter overload: only a getter (`XmlDocument.NameTable`, `XmlElement.InnerText`), a compound assignment (`HttpClient.Timeout += 1`), two one-parameter overloads (`JsonObject.ReadFrom`, AL0126 "takes 0 arguments"), two parameters (`XmlNamespaceManager.AddNamespace`, AL0135), only optional parameters (`Record.LockTable`), no parameter (`XmlNamespaceManager.PushScope`), a right side of the wrong type (`XmlDocument.SetDeclaration`, AL0133). The forms that compile are tested in tests/al-language/datatypes/record/data-type/ProbePropertyAssignmentForms.al and xml/XmlXPathNamespaces.al (writer Y29). |
| 2500 | AL0133 | a table procedure `Insert(Integer; Text; Boolean)` and the call `Insert(true, true, true)`: the three-argument call is checked against the own procedure, not taken as the built-in. The same-arity calls that compile (`Get(1, 2)`, `Delete(true)`, `Validate(Field, Value)`, `Get(Code)`) are tested in tests/al-language/datatypes/record/data-type/Y36BuiltinNameSameArity.al (writer Y36). |
| 2501 to 2504 | AL0129, AL0135 | the assignment form on a RecordRef or FieldRef where the member has no single required parameter: `RecordRef.LockTable :=` (only optional parameters), `RecordRef.ReadConsistency :=` (a getter), `FieldRef.SetRange :=` (only optional parameters) AL0129; `FieldRef.SetFilter :=` (two parameters) AL0135. The forms that compile are tested in tests/al-language/datatypes/record/data-type/ProbePropertyAssignmentForms.al (writer Y36). |
| 2505 to 2509 | AL0161 | a bare call (no `CurrReport.`) in a report procedure of a member that only `CurrReport` reaches: `Preview()`, `Skip()`, `Quit()`, `PageNo()`, `TotalsCausedBy()`, `ShowOutput()`, `NewPage()`, `CreateTotals()` ("is inaccessible due to its protection level"). Bare `UseRequestPage()`, `ObjectId()`, `IsReadOnly()`, `Language()`, `FormatRegion()`, `PrintOnlyIfDetail()`, `SetTableView()` compile: tests/al-language/datatypes/report/userequestpage/LTY36BRMLog.Codeunit.al (writer Y36). |
| 2510 to 2512 | AL0186, AL0107, AL0104 | a SubPageLink `= field(filter(F))` naming a field the host table does not have (AL0186), with `const(A)` inside `filter()` (AL0107 + AL0104), and the nesting reversed `= filter(field(F))` (AL0104). The form that compiles is tested in tests/al-language/objects/page/properties/provider/Y37LinkFilterTests.al (writer Y37). |
| 2525 | AL0270 | a reportextension's `addlast(Content)` on the request page of a report in the same app whose request page declares an empty `layout { }` (no Content area); across apps it compiles (writer Y42) |
| 2526 | AL0270 | the same as 2525 with `addfirst(Content)` |
| 2540 to 2542 | AL0294, AL0522 | InitValue of an Option field written single-quoted (`'G/L Account'`, `'Item'`: AL0294), and an Enum InitValue naming no member in the bare form (AL0522). An Enum field accepts the single-quoted form, also with a name that is no member: tests/al-language/objects/table/properties/initvalue/LTY47EnumInitQuoted.Codeunit.al (writer Y47). |
| 2543 to 2547 | AL0126, AL0118, AL0122 | a bare `Run(Page::X, Rec)` in a codeunit, report or xmlport (AL0126: their own `Run()`), in a table (AL0118), and its result used as a Boolean in a page (AL0122: it returns nothing). Inside a page it compiles and runs as Page.Run: tests/al-language/datatypes/page/run/LTY47RunState.Codeunit.al (writer Y47). |
| 2548, 2549 | AL0193, AL0122 | a FieldRef passed as the value to `Rec.Validate(Field, ...)` and assigned to a record field. `FieldRef.Validate(<FieldRef>)` and `FieldRef.Value := <FieldRef>` compile: tests/al-language/recordref-fieldref/recordref/Y47ValidateFieldRef.al (writer Y47). |
| - | - | app.json `"runtime"` values the AL 30.0.43 compiler accepts (no case possible here): `" 14.0"`, `"14.0 "`, `"16.01"`, `""` and `"30.0"` (writer Y10). |
| 2400 to 2431 | AL0133, AL0777, AL0175, AL0174, AL0122 | one case per kind of rejected cell of the implicit conversion matrix (scripts/conversion-matrix/compile-matrix.csv, generator gen.py): var arguments of a wider or related type (Integer to var Decimal, Code[10] to var Text, Char to var Integer), a one-character literal or a Boolean to an Integer parameter, exit(Guid) as Text[10], `+=` on Text/Date/Boolean/Integer with the wrong right side, `=` Date/DateTime and Code/Integer, `<` on DateFormula, RecordId and Boolean/Integer, Date + Date, 'a' + Byte (ambiguous, AL0174), Text - Text, Guid - Guid, `in` Code[10]/[Guid], Date/[DateTime], Char/[Text], Text[10]/[Guid], case Char/Text label and Decimal/Enum label, conditional branches Code[10]/Guid, Integer/Text, Date/DateTime, Text[10]/Guid, Option and Duration into Text, Char into Guid. The accepted cells run in tests/al-language/types/operators-expressions/ (writer Y31). |
| 2580 to 2584 | AL0161 | `CurrReport.RequestOptionsPage` outside the request page: OnInitReport, OnPreReport, OnPostReport, OnPreDataItem and OnAfterGetRecord of a data item (a report procedure is 2514). Inside the request page (control, action and request page triggers, a request page procedure) it compiles: tests/al-language/objects/report/request-pages/RequestOptionsPageAccess.al. |
| 2610 | AL0296 | a Cloud app calls GetAzureKeyVaultSecret and GetAzureKeyVaultCertificate of the System Application codeunit "Azure Key Vault" (every procedure has Scope OnPrem). The OnPrem behavior: tests/al-language-onprem-dotnet/dotnet/general/Y58AzureKeyVault.al. |
| 2620, 2621 | AL0124 | ObsoleteState, ObsoleteReason and ObsoleteTag on an XmlPort textelement, tableelement, fieldelement and fieldattribute, and on a query data item (al-runner 6652). Report data items, columns, request page elements, report extension elements, query columns and filters and XmlPort request page fields take them: tests/al-language/language/properties/obsoletestate/LTY64ObsLog.Codeunit.al. |
| 2622 to 2624 | AL0161, AL0196 | report extension: its request page calls a base local procedure it does not declare; a request page local procedure is not visible from the extension's data item and report triggers; an extension local procedure with the name of a public base procedure makes the call ambiguous (al-runner 6651). The compiling forms: tests/al-language/objects/reportextension/general/LTY64LPLog.Codeunit.al. |
| 2625 to 2627 | AL0271, AL0124 | page extension: Category_Category3 and Category_Category21 do not exist (4 to 20 do); an action without Promoted = true has no implicit <Action>_Promoted; modify() of the implicit <Action>_Promoted does not take Caption (al-runner 6646, 6647). The compiling forms: tests/al-language/objects/page/actions/LTY64PILog.Codeunit.al. |
| 2628, 2629 | AL0130, AL0126 | Clear of a Label, a TextConst, a literal, a procedure result and an expression; Clear(), Clear(a, b) and ClearAll(a) (al-runner 6656). Clear of every variable type: tests/al-language/datatypes/system/clear/Y64ClearTypes.al. |
| 2680 | AL0293 | an Option field's `InitValue = 0` is refused (the number names no member); `InitValue = 1` and `= 2` compile and run: tests/al-language/datatypes/system/data-type/Y70Probes.al. |
| 2681 | AL0193 | a Date as the value argument of Validate, SetRange or SetFilter for a DateTime field, and a Text as the value argument of SetRange or SetFilter for a DateFormula field. |
| 2690 | AL0193, AL0122 | an Option or Enum value as the value argument of SetRange or SetFilter for a Code field, and assigned or validated into it (Record.Get accepts them): tests/al-language/datatypes/recordref/data-type/Y71ValueConversions.al. |
| 2691 | AL0155 | a report global variable with the name of one of the report's data items. |
| 2692 | AL0275 | `this.Gateway` in a table that has a global variable and a field of that name (the unqualified name and Rec.Gateway compile). |
| 2710 | AL0129 | `this := 5` with a variable "this" declared: unquoted this is always the keyword. |
| 2711 | AL0129 | `this := this`. |
| 2712 | AL0175 | `"this" = "this"` on two Codeunit variables. |
| 2713 | AL0161 | a global variable of a codeunit through a Codeunit variable named "this". |
| 2714 | AL0133 | `BindSubscription(this)` in a table. |
| 2715 | AL0133 | `BindSubscription(this)` in an xmlport. |
| 2716 | AL0133 | `BindSubscription(this)` in a query. |
| 2717 | AL0133 | `BindSubscription("this")` with an Integer variable named "this". |
| 2718 | AL0130 | `Clear(this)` with a Codeunit variable "this" declared. |
| 2719 | AL0132 | `this.Init()` in a codeunit with a Record variable named "this". |
| 2952 | AL0118 | a table extension names a protected variable of another app's extension of the same table without depending on that app; with the dependency it compiles: tests/al-language/objects/tableextension/general/TBLProtVarCrossApp.Codeunit.al. |
| 2953 | AL0161 | a codeunit names a protected variable of a table through a record variable; in an extension of the table the member form compiles (same file). |
| 3120 to 3123 | AL0152 | two Option members named "" (or two named " ") in an Option variable and in an Option table field: tests/al-language/format-evaluate/format-matrix/FMOptionBlankVar.al |
| 3124, 3125 | AL0155 | two Enum values named "" (or two named " ") |
| 3126 to 3131 | AL0132 | the name forms O::"" and O::" ": an Option member "" or an unquoted empty member has no name, " " is not "" and "" is not " ", also for a table field and for an Enum value |
| 3134, 3135 | AL0185 | an enum named by its plain name from a file in another namespace without a `using` of the enum's namespace: a Base Application enum, an enum of AL Language XApp A (al-runner issue 7921) |
| 3140 to 3152 | AL0118 | a procedure of a TableNo codeunit has no implicit Rec: Rec, xRec, a bare field and a bare Record method (Find, Modify, Rec.Find) do not resolve in a global, local or internal procedure, an event subscriber or a [Test] procedure, and a bare field not next to a parameter named Rec; a global variable named Rec or xRec compiles |
| 3153 | AL0161 | xRec in OnRun of a TableNo codeunit is inaccessible (Rec and a bare field compile there) |
| 3154, 3155 | AL0132 | `Version.ToUpper()` names the Version type: in a TableNo procedure whose table has a field Version, and in a codeunit without TableNo |
| 3156 | AL0310 | `Text.Contains('a')` in a TableNo procedure whose table has a field Text: Text is the type there |
| 3157 | AL0133 | `StrLen(Text)` in a TableNo procedure whose table has a field Text: Text is the type there |
| 3158 to 3160 | AL0107 (AL0104, AL0224, AL0111) | an unquoted `::In` after an option field, an Option variable and an enum type (`::"In"` compiles); AL 16 stops the texts after the first sentence |
| 3161 to 3163 | AL0118 | an unknown quoted name in a table trigger, a page trigger and a codeunit: the text keeps the quotes (`'"Entry No."'`) |
| 3171 to 3173 | AL0275, AL0118 | an event subscriber names a codeunit by its plain name that two dependency apps declare in two namespaces (XApp A and B): no namespace and no `using`, and a `using` of both namespaces, are AL0275; a namespace without a `using` is AL0118 |
| 3180 | AL0288 | an event subscriber declares its Record parameter var when the publisher's parameter is by value (the other direction compiles: tests/al-language/events/general/BVSLog.Codeunit.al) |
| 3210 | AL0129 | the bare `Caption := 'X'` in a page that declares its own Caption(): Text (CurrPage.Caption := 'X' compiles there: tests/al-language/datatypes/page/caption/CPCOwnPublicTests.Codeunit.al) |
| 3211, 3212 | AL0122 | `I := CurrPage.Caption` and `I := CurrPage.Caption()` (I: Integer) in a page that declares its own Caption(): Integer: both reads are the platform caption (Text) |
| 3213, 3214 | AL0122 | the unqualified Caption() (and the bare Caption) in a page with its own Caption() without a return value / Caption(): Integer calls the own procedure |
| 3215 | AL0122 | `S := P.Caption()` on a Page variable whose page declares its own Caption() without a return value (inside the page CurrPage.Caption() reads the platform caption) |
| 3216 to 3218 | AL0104 | an event subscriber names its publisher as `Codeunit::<id>`, `Database::<id>` or `Page::<id>`: a syntax error; the bare id compiles (tests/al-language/events/eventsubscriber/SbiSubscriberByIdTests.al) |
| 3219, 3220 | AL0185 | an event subscriber names a codeunit or a table by a bare id that no object has |
| 3221 | AL0284 | a table event subscriber by bare id is type-checked against that table: Rec of another table |
| 3222 to 3239 | AL0519, AL0104, AL0107 | a codeunit procedure variable named, unquoted, by one of 18 words, as the first declaration of its var section (one file per word): Area, Extends, False, FieldGroups, Key and True give AL0519; Actions, ChartPart, CueGroup, FieldAttribute, FieldElement, PageExtension, ProfileExtension, TableElement, TableExtension, TextAttribute and TextElement give AL0104 '}' expected; Event gives AL0107. Each name compiles quoted (`"Key": Integer;`) (al-runner issue 8539) |
| 3240 to 3245 | AL0519, AL0107, AL0104 | the same words after another declaration of a procedure var section: PageExtension, ProfileExtension, TableExtension and Key give AL0519, Event AL0107, Actions AL0104 |
| 3246 to 3250 | AL0104, AL0107, AL0519 | a codeunit global variable: Key (AL0104) and Event (AL0107) as the first declaration; PageExtension (AL0519), Event (AL0107) and Actions (AL0104) after another declaration. Case 0334 is a page global named area |
| 3251 to 3255 | AL0104, AL0519 | an OnRun trigger variable: Key and Event as the first declaration (AL0104 'begin' expected); Key and PageExtension (AL0519) and Event (AL0104) after another declaration |
| 3256 to 3259 | AL0107 | the second name of a list: `Other, Key: Integer;` in a procedure, a global and a trigger var section, and `Other, Begin: Integer;` in a procedure. `Other, Local: Integer;` compiles: tests/al-language/language/attributes/nondebuggable/LTBN3LabelsHelper.Codeunit.al |
| 3260 to 3263 | AL0107, AL0104, AL0303 | an attributed declaration: `[NonDebuggable] Event: Text;` (AL0107) and `[NonDebuggable] True: Text;` (AL0104) in a global var section, `[NonDebuggable] Event` in a procedure and `[NonDebuggable] True` in a trigger var section (AL0303). With the attribute, Key, Area and TextElement compile, in a procedure and as a global: tests/al-language/language/attributes/nondebuggable/LTBN3LabelsHelper.Codeunit.al |
| 3264 to 3277 | AL0519, AL0104 | Key in a procedure var section of a table, table extension, page, page extension, report, report extension, xmlport and query (AL0519); in the var section of the request page of a report (3272), a report extension (3276) and an xmlport (3277) (AL0104 '}' expected); in the trigger var section of a table field OnValidate, a page action OnAction and an xmlport textelement OnBeforePassVariable (AL0104 'begin' expected) |
| 3290 to 3293 | AL0132, AL0122, AL0133, AL0122 | in a namespace with its own enum named like the enum of an Enum field of another app, `Rec.Field` is of the field's enum: a member only the file's enum has, the field into a variable or a parameter of the file's enum, a member of the file's enum into the field (tests/al-language/types/enum-option/EnumMemberFieldType_Twin.al compiles `Line.Kind := Line.Kind::Production` there) |
| 3294 to 3299 | AL0104 | an event subscriber names its publisher as `<word>::<id>` in the forms 3216 to 3218 leave out: `Report::`, `XmlPort::`, `Query::`, `Page::` and `Database::` for a codeunit publisher, and `Codeunit::` with an id no codeunit has (the only diagnostic, no AL0185) (al-runner 8771) |
| 3300 to 3323 | AL0107, AL0104, AL0105, AL0198 | a table field named, unquoted, by one of 24 words (one file per word, in this order): Actions, Area, Begin, ChartPart, CueGroup, End, Event, Extends, False, FieldAttribute, FieldElement, FieldGroups, Key, Of, PageExtension, Procedure, ProfileExtension, TableElement, TableExtension, TextAttribute, TextElement, Trigger, True, Var. Each gives AL0107 at the name first, then AL0104 `';' expected` and AL0105 `'<word>' is a keyword`; the recovery adds more for Event, Procedure, FieldGroups, Var, PageExtension, ProfileExtension, TableExtension (AL0114, AL0124) and Trigger (AL0162, no AL0198). Quoted, each name compiles; Local, If, Exit, Keys, Fields and Layout compile unquoted: tests/al-language/datatypes/record/insert/KeywordFieldNames.al (al-runner issue 8630) |
| 3324 to 3326 | AL0107, AL0104, AL0105, AL0198 | the same in a table extension of Customer: a field named, unquoted, Area, Key or Event |
| 3327 | AL0107, AL0104, AL0105, AL0198 | Key as the second field of a table, after the primary key field: the diagnostics of 3312 (the same holds for all 24 words) |
| 3328 to 3330 | AL0107, AL0111, AL0224, AL0104 | a field named If or Exit, unquoted, compiles, but the unquoted member does not: `Row.If := 1;`, `Row.Exit := 1;` and `Row.SetRange(If, 1);` (AL0224 only). `Row."If"` compiles, and Local, Keys, Fields and Layout work unquoted as members: tests/al-language/datatypes/record/insert/KeywordFieldNames.al |
| 3340 to 3363 | AL0107, AL0104, AL0224, AL0124 | a page field control named, unquoted, by one of 24 words (one file per word, in this order): Actions, Area, Begin, ChartPart, CueGroup, End, Event, Extends, False, FieldAttribute, FieldElement, FieldGroups, Key, Of, PageExtension, Procedure, ProfileExtension, TableElement, TableExtension, TextAttribute, TextElement, Trigger, True, Var. Each gives AL0107 at the name first; the recovery after it depends on the word. Quoted, each name compiles; If, Exit, Local and Keys compile unquoted: tests/al-language/datatypes/testpage/data-type/KeywordControlNames.al (al-runner issue 8634) |
| 3364 to 3406 | AL0107, AL0104, AL0198, AL0124, AL0224, AL0114, AL0162, AL0105 | the same words as the name of other sections, one file per section, each with one of the 24 words: 3364 a page action (Actions); 3365 a page layout group (Area); 3366 a page action group (Begin); 3367 a page repeater (ChartPart); 3368 a page part (CueGroup); 3369 a page system part (End); 3370 a page cue group (Event); 3371 a page grid (Extends); 3372 a page fixed layout (False); 3373 a page label (FieldAttribute); 3374 a page action reference (FieldElement); 3375 a page action separator (FieldGroups); 3376 a page view (Key); 3377 a page extension field control (Of); 3378 a page extension layout group (PageExtension); 3379 a page extension action (Procedure); 3380 a page extension action group (ProfileExtension); 3381 a page extension part (TableElement); 3382 a page extension system part (TableExtension); 3383 a page extension grid (TextAttribute); 3384 a page extension fixed layout (TextElement); 3385 a page extension action reference (Trigger); 3386 a page extension action separator (True); 3387 an enum value (Var); 3388 an enum extension value (Actions); 3389 a report column (Area); 3390 a report data item (Begin); 3391 a report request page field control (ChartPart); 3392 a report extension column (CueGroup); 3393 a report extension data item (End); 3394 a report extension request page field control (Event); 3395 a query column (Extends); 3396 a query data item (False); 3397 a query filter (FieldAttribute); 3398 an xmlport field element (FieldElement); 3399 an xmlport table element (TableElement); 3400 an xmlport text element (TableElement); 3401 an xmlport field attribute (TableElement); 3402 an xmlport text attribute (TableElement); 3403 an xmlport request page field control (Procedure); 3404 a table key (ProfileExtension); 3405 a table field group (TableElement); 3406 a table extension key (TableExtension). Each gives AL0107 at the name first, for each of the 24 words |
| 3407, 3408 | AL0107, AL0104, AL0198 | cases 3390 and 3393 on BC 29: the AL 18 compiler adds one AL0104 to the recovery after the AL0107 of a report or report extension data item named by such a word (3390 and 3393 hold BC 27 and 28) |
| 3410 to 3441 | AL0107, AL0224, AL0104, AL0111, AL0110, AL0106, AL0162, AL0198 | a record field written through a record variable, `Row.<Word> := 1;`, the member unquoted, one file per word, in this order: And, AssertError, Begin, Case, Div, Do, DownTo, Else, End, Event, Exit, False, For, ForEach, If, In, Mod, Not, Of, Or, Procedure, Repeat, Then, This, To, Trigger, True, Until, Var, While, With, Xor. Each gives AL0107 at the member first. Quoted (`Row."If"`) each member compiles; Key, Area, Local, Value and Column compile unquoted as members: tests/al-language/datatypes/record/insert/KeywordMemberNames.al (al-runner issue 8635) |
| 3442 to 3455 | AL0107, AL0224, AL0104, AL0111, AL0162, AL0198 | the same rule in other places, one word each: 3442 a record field read through a record variable (And); 3443 a codeunit method called through a codeunit variable (Do); 3444 a codeunit method called as a statement (Exit); 3445 a record field as an argument (In); 3446 a record field written in OnRun (Procedure); 3447 Rec's field written in the table's own OnInsert (Trigger); 3448 Rec's field written in a page's OnAfterGetRecord (With); 3449 Rec's field written in a page action's OnAction (Case); 3450 a data item's field written in its OnAfterGetRecord (End); 3451 a TestPage control (ForEach); 3452 an interface method (Of); 3453 a query column read (This); 3454 Rec's field in a control's Visible expression (Var); 3455 a namespace segment in code (AssertError). 3455: a namespace segment that is such a word compiles in the namespace declaration and in a variable's type, but not in code |
| 3460 to 3491 | AL0107, AL0224, AL0111, AL0104, AL0110, AL0106, AL0162, AL0198 | an enum value through an enum variable, `K := K::<Word>;`, the name unquoted, one file per word, in this order: And, AssertError, Begin, Case, Div, Do, DownTo, Else, End, Event, Exit, False, For, ForEach, If, In, Mod, Not, Of, Or, Procedure, Repeat, Then, This, To, Trigger, True, Until, Var, While, With, Xor. Each gives AL0107 at the name first (3475 is the same shape as 3158 to 3160 for In). Quoted (`K::"Exit"`) each name compiles; Local and Key compile unquoted after `::`: tests/al-language/datatypes/option/data-type/KeywordScopeNames.al (al-runner issue 8649) |
| 3492 to 3496 | AL0107, AL0104, AL0111, AL0224 | the same rule in other places after `::`, one word each: 3492 an enum value through the enum type (Case); 3493 an option field's member (Exit); 3494 an option variable's member (Not); 3495 an enum value as a case label (To); 3496 a table's id (Xor) |
| 3500 to 3531 | AL0107, AL0224, AL0104, AL0198, AL0162 | a page control's Visible expression naming a field unquoted after `.`, `Visible = Rec.<Word> > 0;`, one file per word, in this order: And, AssertError, Begin, Case, Div, Do, DownTo, Else, End, Event, Exit, False, For, ForEach, If, In, Mod, Not, Of, Or, Procedure, Repeat, Then, This, To, Trigger, True, Until, Var, While, With, Xor. Each gives AL0107 at the name first. Quoted (`Rec."If"`) each name compiles; Key and Local compile unquoted: tests/al-language/objects/page/properties/visible/PGCKeywordMemberTests.Codeunit.al (al-runner issue 8650) |
| 3532 to 3548 | AL0107, AL0104, AL0224, AL0198 | the same after `.` in other expressions of properties and section arguments, one word each: 3532 control-editable (Begin); 3533 control-enabled (Else); 3534 control-captionclass (For); 3535 control-hidevalue (Not); 3536 control-showmandatory (Then); 3537 control-quickentry (Until); 3538 control-source (And); 3539 action-visible (Do); 3540 action-enabled (Exit); 3541 group-visible (In); 3542 part-visible (Procedure); 3543 page-datacaptionexpression (Trigger); 3544 pageextension-control-visible (With); 3545 pageextension-control-source (Case); 3546 pageextension-action-visible (End); 3547 report-column-source (ForEach); 3548 reportextension-column-source (Of) |
| 3549 to 3551 | AL0107, AL0224, AL0104, AL0198 | the same after `::`, an option field's member (`Rec.Opt::<Word>`): 3549 control-visible (Div); 3550 control-source (ForEach); 3551 report-column-source (Then) |
| 3552 to 3555 | AL0107, AL0224 | the same after `.` in a Visible of other page elements (al-runner PR 8655 review), one word each; each of the 32 words gives AL0107 at the name first on the AL compilers of BC 27, 28 and 29: 3552 action-area-group (Repeat); 3553 pageextension-modify-action (Until); 3554 pageextension-modify-group (While); 3555 pageextension-modify-part (Xor) |
| 3556 | AL0107, AL0224 | the same in the Visible of a page extension's `modify` of eight other targets, one word each, in one file: a systempart, a repeater, a cuegroup, a grid, a fixed, an actionref, a group in the actions area and a control the page does not have; the parser rejects the word before the target is bound |

| 3560 to 3583 | AL0105, AL0104, AL0198 | an option variable's member list with a member named, unquoted, by one of 24 words, `O: Option Zero,<Word>;`, one file per word, in this order: Actions, Area, Begin, ChartPart, CueGroup, End, Event, Extends, False, FieldAttribute, FieldElement, FieldGroups, Key, Of, PageExtension, Procedure, ProfileExtension, TableElement, TableExtension, TextAttribute, TextElement, Trigger, True, Var. AL0105 (`'<word>' is a keyword`) at the name first; Begin, End and Var give AL0104 there. Quoted each member compiles; Local and Exit compile unquoted: tests/al-language/objects/enum/general/KeywordOptionMembers.al (al-runner issue 8657) |
| 3584 to 3589 | AL0105, AL0104, AL0519 | the same in the other places an option type is written, one word each: 3584 first-member (False); 3585 parameter (Procedure); 3586 global-variable (True); 3587 table-global-variable (End); 3588 return-type (Key); 3589 return-type (End) (End in a return type is AL0519) |
| 3590 to 3598 | AL0105 | a table field's OptionMembers takes another list: If, Else, True, False, PageExtension, ProfileExtension and TableExtension are AL0105 there (Key and the rest of the 24 compile): 3590 optionmembers (If); 3591 optionmembers (Else); 3592 optionmembers (True); 3593 optionmembers (False); 3594 optionmembers (PageExtension); 3595 optionmembers (ProfileExtension); 3596 optionmembers (TableExtension); 3597 optionmembers-first (True); 3598 tableextension-optionmembers (Else) |
| 3599 to 3609 | AL0104, AL0519, AL0111, AL0198 | Begin and Var as a member before a comma, where this differs from the last member: Begin is AL0104 at the name (`';' expected` in a variable, `')' expected` in a parameter) and `'end' expected` at the comma in a return type; Var is AL0104 `';' expected` at the name in a variable and a later member of a parameter, and AL0519 `',' is not valid value in this context` at the comma in a return type (Var as the first member of a parameter is an AL compiler internal error, AL0999, and has no case): 3599 local-variable-first (Begin); 3600 local-variable-middle (Begin); 3601 global-variable-middle (Begin); 3602 parameter-first (Begin); 3603 parameter-middle (Begin); 3604 return-type-first (Begin); 3605 local-variable-first (Var); 3606 global-variable-middle (Var); 3607 parameter-middle (Var); 3608 return-type-first (Var); 3609 return-type-middle (Var) |
| 3610 to 3627 | AL0104, AL0198, AL0111, AL0107, AL0519 | The other cells of Begin, End and Var in an option type the runtime judges (al-runner PR 8663 review), each the same on the AL compilers of BC 27, 28 and 29: Begin and End are AL0104 `';' expected` at the name in a variable; End is AL0104 `';' expected` at the name in a later member of a parameter and AL0519 `'End' is not valid value in this context` at the name in a later member of a return type; Begin is `'end' expected` at the comma in a return type; Var is AL0104 `';' expected` at the name in a variable (End as the first member of a parameter or a return type is an AL compiler internal error, AL0999, and has no case): 3610 global-variable-first (Begin); 3611 table-global-variable-first (Begin); 3612 table-global-variable-middle (Begin); 3613 return-type-middle (Begin); 3614 local-variable-first (End); 3615 local-variable-middle (End); 3616 global-variable-first (End); 3617 global-variable-middle (End); 3618 global-variable-last (End); 3619 table-global-variable-first (End); 3620 table-global-variable-middle (End); 3621 parameter-middle (End); 3622 parameter-last (End); 3623 return-type-middle (End); 3624 local-variable-middle (Var); 3625 global-variable-first (Var); 3626 table-global-variable-first (Var); 3627 table-global-variable-middle (Var) |
| 3700 to 3749 | AL0107, AL0104, AL0198, AL0162, AL0114, AL0267, AL0124, AL0111, AL0224, AL0105 | each of the 24 words as the name of each section of 3364 to 3406 (al-runner PR 8640 review), one file per section holding one object set per word; each word gives AL0107 at its name on the AL compilers of BC 27, 28 and 29: 3700 page-action; 3701 page-group; 3702 page-action-group; 3703 page-repeater; 3704 page-part; 3705 page-systempart; 3706 page-cuegroup; 3707 page-grid; 3708 page-fixed; 3709 page-label; 3710 page-actionref; 3711 page-separator; 3712 page-view; 3713 pageextension-field; 3714 pageextension-group; 3715 pageextension-action; 3716 pageextension-action-group; 3717 pageextension-part; 3718 pageextension-systempart; 3719 pageextension-grid; 3720 pageextension-fixed; 3721 pageextension-actionref; 3722 pageextension-separator; 3723 enum-value; 3724 enumextension-value; 3725 report-column; 3727 report-requestpage-field; 3728 reportextension-column; 3730 reportextension-requestpage-field; 3731 query-column; 3732 query-dataitem; 3733 query-filter; 3739 xmlport-requestpage-field; 3740 table-key; 3741 table-fieldgroup; 3742 tableextension-key. The compilers of BC 27 and 28 recover differently from those of BC 29 for seven sections, so each has a case per range (3726 and 3743 report-dataitem; 3729 and 3744 reportextension-dataitem; 3734 and 3745 xmlport-fieldelement; 3735 and 3746 xmlport-tableelement; 3736 and 3747 xmlport-textelement; 3737 and 3748 xmlport-fieldattribute; 3738 and 3749 xmlport-textattribute) |
| 3830 to 3832 | AL0129, AL0130, AL0133 | a global Label of a codeunit assigned to, cleared with Clear, and given as the argument of a var Text parameter (al-runner 8912; cases 0350 and 2628 are the local Label) |
| 3833 | AL0133 | a codeunit that implements an interface given as the argument of a var Interface parameter (al-runner 8912; tests/al-language/datatypes/system/clearall/CLIRegFStore.Codeunit.al passes it to a by-value Interface parameter) |
| 3834, 3835 | AL0175 | an Integer `+=` and `-=` the `Value()` of a FieldRef, which is typed Joker (al-runner issue 9283); a plain assignment from a FieldRef value compiles (tests/al-language/datatypes/record/find/PZFindDirections.al:76, `AfterId := RecRef.Field(1).Value;` into a var Integer) |
| 3840 | AL0132 | a report column source with a third part after a field qualified with a quoted data item name that holds a dot and a space (`"Dq. Row".Qty.Foo`; corpus issue 1648) |
| 3841 | AL0385 | `IncludeCaption` on a method call over such a field (`"Dq. Row".Name.ToUpper()`); without IncludeCaption it compiles: tests/al-language/objects/report/properties/includecaption/LTDQDottedQualifierTests.Codeunit.al |
| 6200 to 6215 | AL0132 | A report column source with a member the field's type does not have, one fact of 3840 changed per case: undotted item (6200), dot only (6201), blank only (6202), field Caption (6203), column Caption (6204), quoted field (6205), quoted member (6206), other letter case (6207), blanks around the dots (6208), call form (6209), Integer field (6210), nested item naming itself (6211) or its parent (6212), reportextension (6213), namespace-qualified table (6214), column IncludeCaption (6215). |
| 6216 | AL0133 | A RecordRef (local variable, parameter, var parameter, global, array element) passed to a var Variant parameter, also of an interface method; the Record form is 1784. |
| 3850 to 3861 | AL0175 | On the AL compilers of BC 27, 28 and 29: an Integer parameter, a var Integer parameter and a global Integer `+=` FieldRef.Value() (3850 to 3852); an Integer `+=` RecRef.Field(2).Value(), an element of an `array[2] of FieldRef` and a FieldRef parameter (3853 to 3855); and the contrasts, which the compiler rejects as well: a Decimal, a BigInteger and a Text `+=` FieldRef.Value(), `I += FR.Value` without parentheses, `*=` and `/=` (3856 to 3861). No compound assignment takes a Joker (al-runner issue 9283) |
| 3862 to 3868 | AL0133 | BC 28 and later, as 1634 (on the BC 27 leg, runtime 16.1, AL 17 and 18 give AL0666 for the overloads by name), except 3867, Xmlport.Run, which has no overload by name and holds for every major: a RecordRef parameter, var parameter and global as the record of Page.Run, Page.RunModal and Report.Run (3862 to 3864; case 1634 is a local variable), and Page.Run with a field number, Report.RunModal, Xmlport.Run and Codeunit.Run with a RecordRef as the record (3865 to 3868; al-runner issue 9280) |
| 3869 to 3873 | AL0175 | On the AL compilers of BC 27, 28 and 29: an Integer `+=` RecRef.FieldIndex(1).Value(), KeyRef.FieldIndex(1).Value(), the Value() of a FieldRef a procedure returns and of a global FieldRef, and a named Integer return value `+=` FieldRef.Value() (al-runner issue 9283) |
| 3874, 3875 | AL0175 | On the AL compilers of BC 27, 28 and 29: an Integer `+=` the Value() of a named FieldRef return value and of a var FieldRef parameter (al-runner issue 9283) |
| 3876 | AL0133 | BC 28 and later, as 1634 (on the BC 27 leg AL 17 and 18 give AL0666, as 1633): a named RecordRef return value as the record of Page.Run, Page.RunModal and Report.Run (al-runner issue 9280) |
| 3877 to 3879 | AL0192, AL0133, AL0371 | 3877 `KR.FieldCount();` as a statement on a local KeyRef (al-runner 9585); 3878 `B := XmlDocument.ReadFrom(OutS, XD);` with a local OutStream (al-runner 9586); 3879 the largest Decimal literal times 10 assigned to a Decimal (al-runner 9520; tests/al-language/datatypes/decimal/data-type/LTDOXProbe.Codeunit.al compiles the literal times 1) |
| 3880 to 3895 | AL0582, AL0868, AL0587, AL0852, AL0301, AL0122, AL0132, AL0867 | An interface that extends a list of interfaces (al-runner 9865): 3880, 3881 a codeunit lacks a member of a base (AL0582 names the derived interface); 3882 to 3885 two bases declare the same procedure (AL0868 at each base name; other return type or one or two parameters change nothing); 3886 a base listed twice (AL0587); 3887, 3888 a cycle or self extension (AL0852); 3889 trailing comma (AL0301); 3890, 3891 a base assigned to the derived or the other base (AL0122); 3892 a member of the other base (AL0132); 3893 a codeunit of one base assigned to the derived interface (AL0122); 3894, 3895 the derived interface declares a base member again (AL0867, also with one base). AL0185 for an unknown base is not a case: AL 18 reports it once or twice from run to run. |
| 3896 to 3921 | AL0122, AL0133, AL0185, AL0196, AL0440, AL0582, AL0867, AL0868, AL0831, AL0922 | Interface that extends a list of interfaces, second round (al-runner 9865): 3896 a codeunit of two bases assigned or passed as the derived interface; 3897 to 3899 a base that is a codeunit or unknown (AL0185; a list with one bad base is not a case, the count varies from run to run); 3900, 3901 a call of a member both bases of bases declare, or a literal that fits Code and Text, is ambiguous (AL0196); 3902 implementations of var-only and value-only bases (AL0582, both give AL0440); 3903 to 3910 the same member from several bases of bases, three levels deep, another return type, another case, another parameter name, with default bodies (AL0868 at the bases that declare it; a member both inherited from different bases of bases gives no diagnostic); 3911 to 3915 the derived interface declares a member of a base or of a base of a base again (AL0867; another parameter type or count is an overload and compiles); 3916 to 3919 an implementation of two bases that differs in parameter count, var, return, type, length, local, temporary or TryFunction (AL0582 names the derived interface); 3920 TryFunction implementation of a Boolean member (AL0831); 3921 `Scope('OnPrem')` implementation (AL0922, AL 18 and later) |
| 3922 to 3925 | AL0122, AL0582, AL0867, AL0868 | Interface that extends a list, bases of another app (al-runner 9946; with the internals fixture app): 3922 a codeunit lacks the member of a root of the other app (AL0582); 3923 a root of the other app and a local base declare the same member (AL0868 twice); 3924 a list declares a member of a root of the other app again (AL0867); 3925 a root of the other app assigned to its list and to the other root (AL0122) |
| 4020, 4021 | AL0408, AL0133 | An array of `List of [..]` or `Dictionary of [..]` (global, local, parameter) / `Clear` on an array of `SecretText` (al-runner 10653; `CopyArray` of two SecretText arrays compiles). |
| 4022 | AL0155 | A codeunit declares a procedure and a global variable of the same name (two diagnostics; found by PR 2168's CI). |
| 4023 | AL0145 | An array assigned with `:=` from a global array: to a named result, to another global array, to a local array (three diagnostics; al-runner 10642). |
| 5410 to 5412 | AL0162, AL0162, AL0132 | Request page of a reportextension (al-runner 10580): `OnInit` is not a valid trigger; `OnAfterLookup` in `modify(control)` is not valid; a `TestRequestPage` of the base report has no member for an action the extension adds. |
| 3926 to 3929 | AL0595, AL0596 | Enum whose `implements` list names a base interface and an interface that extends it (al-runner 10162, 10156): 3926 a value names only the derived implementation, no default (AL0596 for the base; the derived codeunit does not cover it); 3927 no values, a DefaultImplementation of the derived interface only, an enumextension value without Implementation (AL0596 for the base, the Email Connector shape); 3928 a list that names only the derived interface and a value that names a base implementation (AL0595, the enum does not implement the base); 3929 a value names only the base implementation (AL0596 for the derived interface) |
| 4121 to 4123 | AL0797, AL0132 | Moved table stub of cross-app fixture B (al-runner PR 10276), beside 5583 (a Record variable): 4121 `Database::` of the Moved table in an app that depends on fixture B and not on fixture A, which holds the live table (AL0797); 4122 a Record variable of a stub with its own OnInsert trigger (AL0797); 4123 an app on both fixtures names a field only the stub declares (AL0132: the name resolves to the live table) |
| 4131 to 4143 | AL0797, AL0132, AL0118 | Moved table stubs, review round 2 of al-runner PR 10276. An app on fixture B and not on A gets AL0797 for `Database::` with the plain name under `using` (4131) and for a Record variable by that name (4132). A Record variable with the namespace-qualified name compiles and binds the stub (4133 local, 4134 global), and so does `RecordRef.Open(61178)` (4135): the undefined name `Missing` is their only diagnostic. A stub without ObsoleteReason (4136) or without ObsoleteTag (4137) drops that part of the text; a stub with its own procedure (4139) gets AL0797. Fixture U sets `propagateDependencies`: an app on U alone (4140, 4141) or on B and U (4142, 4143) sees A's live table, gets no AL0797, and binds the live table (AL0132 for the stub's own field). |
| 4144, 4145 | AL0797 | Moved table stubs, review round 3 of al-runner PR 10276. Fixture V depends on B and sets `propagateDependencies`; an app on V sees B's stub and not A: a local Record variable by name (4144) and `Database::` by name (4145) get AL0797. |
| 5300, 5301 | AL0175 | `div` and `mod` with an Enum operand and a BigInteger, Decimal or Duration operand, as variable or literal, on either side (al-runner issue 10643; the compiling pairs are in tests/al-language/types/operators-expressions/div-mod-result-type) |
| 5302 | AL0370 | a constant divisor of zero when the dividend is a constant too, all nine literal pairs, `div` and `mod` (a variable dividend compiles and raises at run time) |
| 5303 | AL0408 | a List or Dictionary with a Variant type argument (al-runner issue 10643) |
| 5304, 5305 | AL0175 | `div` (5304) and `mod` (5305) with an Enum operand from a table field, a parameter, a var parameter, a global, a call result or an array element and a BigInteger, Decimal or Duration operand, on either side (36 diagnostics each; al-runner issue 10643) |
| 5306 | AL0156 | a table field of type Byte or Char (al-runner issue 10643) |
| 5307 | AL0175 | a Variant beside an Integer, an Enum field, an Enum variable or an Integer field as operand of `div` and `mod`: a Variant is no operand at all (al-runner issue 10643) |
| 5308 | AL0196 | a Variant as the standard number (third argument) of `Format`: ambiguous between the number and the format string overload; a Variant as the length compiles (al-runner issue 10643) |
| 5400 to 5406 | AL0192 | A method whose result must be used, called as a plain statement (found by corpus pull request 2179; al-runner 9784 is the TestPage.Edit member): 5400 TestField, 16 of its 25 methods (AsBoolean, AsDate, AsDateTime, AsDecimal, AsInteger, AsTime, Caption, Editable, Enabled, GetOption, GetValidationError, HideValue, OptionCount, ShowMandatory, ValidationErrorCount, Visible); 5401 TestPart, 7 of 18; 5402 TestPage, 10 of 26 (OK and Cancel: 1601); 5403 TestAction and TestFilter, 4 of 8; 5404 TestRequestPage in a RequestPageHandler, 10 of 25; 5405 TestField.GetOption on a TestPage parameter, var parameter, global, part field and ModalPageHandler parameter, under asserterror, in then, else, case and loop bodies, and Caption, Visible, OK and Edit without parentheses; 5406 KeyRef.FieldCount on a parameter, without parentheses and under asserterror (3877 is a local with parentheses). The other methods of each file compile as statements, and the value assigned, tested or passed compiles. |
| 4040 to 4042 | AL0133, AL0126 | Array shape at the call (al-runner 10634): 4040 a rank 4 array and an array of rank 3 or 1 do not convert to each other's parameter, var or value (AL0133 x 8); 4041 `ArrayLen` of an Integer or a Text (AL0133), with 3 arguments (AL0126), and an Integer element for an array parameter (AL0133); 4042 a row of a 2D array for a 3D parameter, a 1D row for a 2D parameter, and the reverse (AL0133 x 6) |
| 4200 to 4320 | AL0926, AL0104, AL0198, AL0124 | Metadata section order (al-runner 10370). The sections of an object come before its var sections, triggers and procedures, each kind's sections at most once and in its order (page, page extension and page customization: layout, actions, views, analysisviews; report and report extension: dataset, requestpage, rendering, labels; request page: layout, actions; table and table extension: fields, keys, fieldgroups; xmlport: schema, requestpage; query: elements). The first section out of order, repeated, or after a var section, trigger or procedure ends the metadata part, and every section after it gets AL0926, also one that would be in order. 4200 to 4218 page (4255 and 4256: 4203 and 4204 on BC 27); 4219 to 4222 page extension; 4223 page customization; 4224 to 4228 report; 4229 to 4232 report request page (4232: the report and its request page are checked apart); 4233 to 4235 report extension; 4236 to 4238 xmlport; 4239, 4240 query; 4241 to 4250 table: a table needs fields as its first section, else three AL0104 (`'fields' expected`, `'{' expected`, `'}' expected`) at the first member after the properties, also for an empty body; 4251 to 4254 table extension, which needs no fields section; 4257 to 4305 every other pair of a kind's list in the wrong order and every section twice, for each kind and request page (4311 to 4320: the analysisviews cases on BC 27); 4306 and 4308 to 4310 a request page out of its place (after var, after rendering, twice, after a procedure) gets AL0926 and its own layout and actions are not checked; 4307 an empty table body before another object gives the third AL0104 at that object's keyword. AL0926 is the verdict of BC 29's compiler (AL 18.0): on BC 27 and 28 every case but 4245, 4246 and 4307 has its twin in 4780 to 4885. On BC 27 (AL 16.4), which does not know the analysisviews section, an analysisviews section first in the body is read as a property: AL0124 at it, AL0104 at its braces, then AL0198 at the next section; after another section, AL0104 and AL0198 at it. |
| 4330 to 4658 | AL0104, AL0107, AL0198, AL0926 | A property where its body does not take one (al-runner 10375). In an object body, nested bodies included, a property after a section, var section, trigger, procedure, control add-in event or enum value ends the object for the compiler: AL0104 `'}' expected` and AL0198 at the property's name, and nothing more in that object, nested or not; the next object is judged as usual (4330-4380, 4420; 4343 and 4344 hide later errors; 4356 after a table's missing-fields AL0104). A property right after a var section is read as a variable declaration: AL0104 `':' expected`, AL0107 and AL0104 `';' expected` at its `=`, for each such property, and the compiler reads on (4396-4419; 4408 AL0926 after it, 4409 the AL0198 pair at a later property, 4411 a var-family property after the pair gives nothing). After an AL0926 in a body, a property in the rest of that body gives nothing, nested bodies and a property right after var included; an AL0926 inside a request page does not reach the report's own members (4381-4395). Every nested body the compiler takes a member in, per object kind: a body of sections or of controls, actions, views, keys, field groups, fields, elements or extension anchors takes no property, first or late; a body of a control, action, view, data item, element or `modify` takes properties before its other members; either way the pair is at the property (4421-4513). Other values right after var: a name, an option word, a quoted name, a list of names, the word `All` give the three at `=` and then AL0104 `':' expected` and AL0107 at the `;`; a text with a `Comment` or `Locked` gives the three at each `=` (4514-4521); a later property is read the same way (4522-4526). After the pair, a text or a comment holding an object keyword, or a Record variable, changes nothing: the pair is the whole list (4527-4529). The same per object kind and per place, inside a request page or not: the anchors of page extensions, page customizations and report extensions and the controls, actions, views and data items in them, and the request pages of report extensions and xmlports (4530-4595). Right after var, a keyword the compiler reads as a name there (`if`, `this`, `downto`, `layout`, `public`, `integer`, alone or last in a list; `temporary`, `not`, `array` alone, in the middle and first) gives what a name gives (4596-4603, 4617-4619); so does every other word of the compiler's keyword table but the access modifiers and the 24 words it reads otherwise as a parameter name, alone, first, in the middle and last in a list (4620-4623), and a text with `Locked = false` gives what one with `Locked = true` gives (4604, 4605). An anchor, modify, group, cue group or actions under a second parent gives what it gives under the first: a report extension request page's actions, a page customization's layout and actions, a page extension's new cue group (4606-4616). Every value class a page measures right after var gives the same in a codeunit, table, report, query, table extension, page extension, report extension and xmlport (4624-4631). In the object body of each kind, a property after each of its sections, a trigger and a procedure is the pair; a property right after var is read as a variable declaration after any of them before the var section and after a second var section, and a trigger or a procedure between the var section and the property makes it the pair (4632-4640, 4645-4653). A property read as a variable declaration, or skipped after the pair, is no property: a codeunit's `Caption`, a table's or a report's `Editable`, a page's `TableNo` give no AL0124 there, and `Permissions = ReadOnlyMode` no `'tabledata' expected` (4641-4644); nor does an xmlport table element's `AutoCalcField` or a query data item's `OrderBy` after its first member give AL0124, or a cross-joined data item's `DataItemLink` after its column AL0365 (4654, 4655); nor does a value that is none of the property's values give AL0169, read as a variable declaration or skipped after an action's trigger, or a text attribute skipped after a text element AL0335 (4656, 4657); the same AL0169 holds in every other object kind, nested bodies skipped after the pair included (4658). The compilers of BC 27, 28 and 29 (AL 16.4, AL 17.0, AL 18.0) give the same, but where AL 18.0 gives AL0926 (4381-4395, 4408): those have their BC 27 and 28 twins in 4900 to 4915. On BC 27, AL0107's text ends at `identifier expected`; the files expect that prefix |
| 4780 to 4887 | AL0104, AL0198, AL0107 | Cases 4200 to 4310 on BC 27 and 28 (AL 16.4 and AL 17.0), in the same order, then 1376 and 1500 (4886, 4887); each file names its case. The analysisviews twins (4783, 4784, 4835, 4836, 4840 to 4843, 4847, 4850 to 4852) hold BC 28 only. Where AL 18.0 gives AL0926, these compilers end the object at the section out of its place: AL0104 (`'}' expected`) and AL0198 at its keyword, also inside a request page. A table without fields first keeps the three AL0104 before it. A section right after a var section is read as a variable name: AL0104 and AL0107 at its `{`, then AL0104 and AL0198 at the next section keyword inside it (4817, 4882), or AL0104 and AL0107 through the rest of the body and AL0198 at its closing brace (4788, 4791, 4823). |
| 4900 to 4915 | AL0104, AL0107, AL0198 | Cases 4381 to 4395 and 4408 on BC 27 and 28 (AL 16.4 and AL 17.0), in the same order; each file names its case. Where AL 18.0 gives AL0926, these compilers end the object at the section out of its place: AL0104 (`'}' expected`) and AL0198 at its keyword, also inside a request page (4912, 4913), and nothing after it; a property read as a variable declaration before it keeps its three diagnostics (4915). |
| 4916 to 4918 | AL0169, AL0335 | The controls of 4658, 4656 and 4657 (al-runner 10375): the same objects with each late property moved before its first member. Each value that is none of its property's values gives AL0169 at the value, 19 times in 4916 (every kind but the page) and twice in 4917 (a page and an action); the text attribute after a text element gives AL0335 in 4918. AL 16.4's AL0169 text ends at `is not valid`; the files expect that prefix. |
| 4930 to 5013 | AL0926, AL0104, AL0107, AL0198, AL0519 | Each section of each object kind right after a var or a protected var section (al-runner 10466), one pair per shape but the four `fieldgroups` files below: the lower number of a pair holds BC 29 (AL 18.0: AL0926 at the section), the higher one, `-bc27-28`, BC 27 and 28 (AL 16.4 and AL 17.0), whose compilers read the section as a variable name and the rest of the body as more declarations: AL0104 `':' expected`, AL0107 and AL0104 `';' expected` at each token they cannot read after a name, the first two only at a `;` after a name, and the first closing brace they meet ends the object, with AL0198 at the token after it. `actions` (4933, 4945, 4947) and `textelement` (5005) end the var section instead: AL0104 `'}' expected` and AL0198 there. `fieldgroups` is no section there on any of the three: AL0519 at it, then the same reading (4992, 4993, 5002, 5003, one file each). The shapes 4208, 4211, 4216, 4237, 4243 and 4306 already hold are not repeated. AL 16.4's AL0107 text ends at `identifier expected`; the files expect that prefix. |
| 5014 to 5016 | AL0124, AL0104, AL0198, AL0926 | A page whose analysisviews section, with an analysisview in it, comes before its layout section (al-runner 10466): on BC 27 (5014) AL 16.4 reads analysisviews as a property, AL0124 at it and AL0104 `'=' expected` at its `{`, the value runs to the first `;`, the next `}` ends the object and AL0198 is at the token after it; on BC 28 (5015) layout is out of its place, AL0104 and AL0198 at it; on BC 29 (5016) AL0926 at layout. 5015 and 5016 give what 4784 and 4204 give with the section empty. |
| 5017 to 5020 | AL0104, AL0107, AL0198, AL0519 | The words and tokens of the reading of 4930 to 5013, measured inside a fieldgroups section after var, which AL 16.4, 17.0 and 18.0 all read as declarations (al-runner 10466): after a declaration with an error `area`, `end`, `extends`, `false`, `fieldgroups`, `key`, `of` and `true` are skipped with no diagnostic of their own (5017); `actions`, `begin`, `chartpart`, `cuegroup`, `fieldattribute`, `fieldelement`, `tableelement`, `textattribute` and `textelement` end the var section with AL0104 `'}' expected` and AL0198 (5018, one table each); the tokens of 5019 give the three after a name; those of 5020 are skipped after an error. |
| 5021 to 5046 | AL0926, AL0104, AL0107, AL0198 | A request page's own var section, plain or protected, right before its layout or actions section, in a report, a report extension and an xmlport, and the plain var twin of 4960 (5021, 5022), one pair per shape (al-runner 10466): the lower number holds BC 29 (AL 18.0: AL0926 at the section), the higher one, `-bc27-28`, BC 27 and 28 (AL 16.4 and AL 17.0). There `layout` reads as a variable name and the rest of the request page as more declarations, as in 4930 to 5013, but the first closing brace the compiler meets ends the request page, the next one the object, and AL0198 is at the token after that; `actions` ends the var section with AL0104 `'}' expected` and AL0198. AL 16.4's AL0107 text ends at `identifier expected`; the files expect that prefix. |
| 5047 to 5049 | AL0124, AL0104, AL0198 | A page, a page extension and a page customization whose analysisviews section holds an analysisview with an empty body, before its layout section, on BC 27 (`@until 27`, al-runner 10466): AL 16.4 reads analysisviews as a property, AL0124 at it and AL0104 `'=' expected` at its `{`; the value runs to the first `}`, the analysisview's own, AL0104 `';' expected` there, that `}` ends the object and AL0198 is at the token after it. |
| 5413 to 5415 | AL0404 | `Clustered` and `Unique` on a key (5413), `AutoIncrement` and `SqlTimestamp` on a field (5414) that a table extension adds, in the forms 1415, 1491 and 1498 do not hold: the value `false`, another letter case, a disabled or Removed key, a key on base or system fields, a Text, FlowFilter or Removed field, a temporary base table; and all four on a table of another app (5415). |
| 5416 | AL0104, AL0198 | `Unique` and `AutoIncrement` as in 1491 and 1415, with an object property after the keys section: only the two errors of that property, no AL0404. |
| 5417 | AL0220 | `Unique` and `AutoIncrement` as in 1491 and 1415, set to `1` or `'true'`: AL0220 per property, no AL0404. |
| 5418, 5419 | AL0124 | The four properties with the name in quotes on an added key or field (5418), `AutoIncrement` and `SqlTimestamp` so in a `modify` (5419): the quotes stay in the name of the message, the value is not read. |
| 5420 | AL0124 | Quoted names next to plain ones, in one table extension and in several: only the AL0124 of the quoted names. |
| 5421, 5422 | AL0246 | `AutoIncrement` and `SqlTimestamp` in a `modify`: `true` and `false`, letter case, FlowFilter, Pending, PendingMove, system field, a field this or a lower table extension adds, a temporary table (5421), and a table of another app and a field that app's table extension adds (5422, with AL0844 for a Text field). |
| 5423 | AL0246, AL0843, AL0844 | As 5421, on a field whose type does not take the property. |
| 5424 | AL0404 | `Unique` on an added key and `AutoIncrement` in the `modify` of another table extension: only the AL0404. |
| 5425 | AL0104, AL0198 | `AutoIncrement` in a `modify`, with an object property after the fields section: no AL0246. |
| 5426 | AL0220 | `AutoIncrement` and `SqlTimestamp` in a `modify`, set to `1` or `'true'`: no AL0246. |
| 5427 | AL0295, AL0356, AL0433, AL0699, AL0797 | `AutoIncrement` in a `modify` of an unknown, Removed, Moved or twice modified field, or of a field a higher table extension adds: the error of the field, no AL0246. |
| 5428 | AL0247 | The properties on a key, a field and a `modify` of a table extension whose base table does not exist: no AL0404 and no AL0246. |
| 5429 | AL0246 | `AutoIncrement` in a `modify` of a field that a third app (XApp B, a dependency) adds to a table of XApp A. |
| 5430 | AL0295 | As 5429, with XApp B reached only through XApp C: the field is not found, no AL0246. |
| 5431, 5433 | AL0124 | `AutoIncrement` in quotes in a `modify` of the fields of 5427 and 5430: only the AL0124, no error of the field and no AL0404 of an added key. |
| 5432 | AL0295, AL0356, AL0404, AL0433, AL0699, AL0797 | The same fields with the plain name: the errors of the fields and the AL0404 of an added key stand together. |
| 5434 | AL0124 | A quoted name in one table extension between others with plain names: only the AL0124. |
| 5435 | AL0404 | `Unique` on an added key in one table extension between two with `AutoIncrement` in a `modify`: only the AL0404. |
| 5436 | AL0104, AL0198 | Plain names in table extensions before and after a table with a property after its keys section: only the errors of that property. |
| 5437 | AL0104, AL0124, AL0198 | Quoted names next to a property after the keys section: AL0124 too, except for the name the compiler skips. |
| 5438, 5439 | AL0926; AL0104 and AL0198 on BC 27 and 28 | Plain names next to a table extension with its keys section twice: only the error of the section. |
| 5440, 5441 | AL0124 with AL0926; with AL0104 and AL0198 on BC 27 and 28 | The same with quoted names: AL0124 too, except in the second keys section. |
| 5442, 5444 | AL0246 | `AutoIncrement` in a `modify` of a field that is reached through an app with `propagateDependencies`: added by that app's dependency (5442), or of a table of it (5444). |
| 5443 | AL0247 | The base table itself is not propagated: no AL0246. |
| 5445, 5446 | AL0246, AL0844 | `AutoIncrement` in a `modify` of a field that one app declares as Moved and another as live (5445), and of fields the app sees only through the application version of app.json (5446). |
| 5447, 5448, 5449, 5459 | AL0104 and AL0107; AL0926, on BC 27 and 28 AL0104, AL0107 and AL0198; AL0104, AL0107, AL0198 and AL0519 | Plain names in and next to a table extension with a property (5447), its keys section (5448, 5449) or its fieldgroups section (5459) after a var section: no AL0404 and no AL0246. |
| 5460, 5461, 5462 | AL0104; AL0104 and AL0198; AL0104, AL0124 and AL0198 | Plain names next to a table without a fields section, a page with a property in its layout section, or a page with analysisviews on BC 27: no AL0404 and no AL0246. |
| 5463 to 5468 | AL0124 with the codes of 5447 to 5462 | The same with quoted names: AL0124 too, except in the keys section after the var section (5464, 5465). |
| 5450 to 5458 | AL0104, AL0107, AL0198 (and others) | A name with a period (`No.`), a percent sign (`Qty%`) or a hyphen (`Unit-Price`) written without double quotes where an identifier is expected: table field (5450, 5457, 5458), local variable (5451), procedure parameter (5452), key name (5453), page field control (5454), enum value (5455), action (5456). Found by PR 2186's CI; al-runner compiles 5450, 5453 to 5458 and refuses 5451 and 5452. |
| 5500 to 5504 | AL0162 | A trigger the object type does not have, one case per type: OnInit in a table (5500) and in a table extension (5501); OnRun in a report extension (5502), a query (5503) and an xmlport (5504). The AL0162 cases of the other types: 0004, 0017, 0018 and 1241 (page extension), 0316 to 0321, 0948, 0949 and 1672 (al-runner 10941). |
| 5505, 5506, 5508 and 5509 | AL0104 and AL0198 | A trigger in an object type that has none: an enum (5505), an enum extension (5506), a permission set (5508) and a permission set extension (5509) stop the parser (AL0104, then AL0198). An interface with a trigger is 1776 (AL0612). No AL0162 for these types (al-runner 10941). |
| 5510 to 5522 | AL0114 | An object without its id, one case per object type that has one: table, table extension, page, page extension, codeunit, report, report extension, query, xmlport, enum, enum extension, permission set, permission set extension (al-runner 10944). |
| 5764 to 5766 | AL0383 | A TableRelation `if` condition whose `const()` names an option value the Option field does not have (al-runner 10864): `const(" ")` on a field with no blank member (5764), a named value the field lacks (5765), and the same value in `filter(A | C)` (5766). 2277 and 3109 pin the same code for `SubPageLink` and `CalcFormula`. |
| 6090 to 6095 | AL0937 and AL0166 | `Record.ModifyAll` with several pairs (BC 30, `@from 30`, so no CI leg runs them yet; measured with AL compiler 30.0.47.38153-beta): a field named twice (6090), a variable (6091) or a literal (6092) where a field is named, a field of another variable of the same table in the second (6093) or first pair (6094), a field of another table (6095). |
| 6096 | AL0118 | `Record.ModifyAll` with two field and value pairs up to BC 29 (`@until 29`): the second field name is not resolved as a field. |
| 6097 to 6099 | AL0166 | `Record.ModifyAll` with two pairs (BC 30, `@from 30`): the second field named through a variable when the receiver is a function result (6097), through a function result (6098), and a bare name only the enclosing table has (6099). |
| 6220 | AL0133 | `[HandlerFunctions]` with a one-character literal: it is a Char, not a Text (seven shapes). (7 diagnostics) |
| 6221 | AL0133 | The same on a test method with TransactionModel or TestPermissions, a local and an internal method. (4 diagnostics) |
| 6222 | AL0133 (AL0187, AL0238, AL0239, AL0243, AL0245, AL0313, AL0501) | The same where the compiler also refuses the attribute: triggers, two attributes, two arguments (only the first is converted), event subscriber, other object kinds, upgrade and test runner codeunits. (48 diagnostics) |
| 6300 to 6302 | AL0104, AL0107, AL0105, AL0198, AL0519, AL0301, AL0303, AL0114, AL0162 | a variable named, unquoted, by a keyword (al-runner 8539): every word in the global, procedure and trigger var section of a codeunit, as the first declaration, a later one, after a comma and after an attribute. One object per word and place, 189 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6303 to 6305 | AL0104, AL0107, AL0301, AL0198, AL0303, AL0105, AL0519, AL0114 | the same in every other object kind, `protected var`, request page and trigger place, one word for each diagnostic of the position. One object per word and place, 520 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6306 to 6310 | AL0104, AL0107, AL0224, AL0111, AL0106, AL0198, AL0110, AL0162, AL0301, AL0105 | one of 32 words, unquoted, after `.` in code (al-runner 8635): every word on 24 kinds of receiver and expression. One object per word and place, 768 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6311 | AL0104, AL0107, AL0111, AL0224, AL0110, AL0106, AL0162, AL0198 | the same in every other trigger place and in a procedure of every other object kind, three words each. One object per word and place, 90 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6312 to 6316 | AL0104, AL0107, AL0111, AL0224, AL0198, AL0110, AL0106, AL0162 | one of 32 words, unquoted, after `::` in code (al-runner 8649): every word on an enum, an option, an object id, and an enum in page, table and report triggers. One object per word and place, 544 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6317 to 6324 | AL0104, AL0107, AL0198, AL0224, AL0162, AL0124 | one of 32 words, unquoted, after `.` and after `::` in a property or source expression (al-runner 8650): every word in each of 23 places. One object per word and place, 1472 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6325 | AL0104, AL0107, AL0105, AL0198, AL0124, AL0114, AL0162 | a table extension field named, unquoted, by one of 24 words (al-runner 8630): every word as the first and as a later field. One object per word and place, 48 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6326 | AL0104, AL0107, AL0111, AL0224, AL0110, AL0106, AL0162, AL0198 | an enum value, unquoted, after `::` (al-runner 8649) in every other trigger place and in a procedure of every other object kind, three words each. One object per word and place, 90 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6327 | AL0107, AL0104, AL0224, AL0198, AL0162 | a member after `.` and a name after `::`, unquoted, in the Visible of a page extension's `modify` of a systempart, a repeater, a cuegroup, a grid, a fixed, an actionref and a control the page does not have (al-runner 8650), three words each. One object per word and place, 42 in all; measured with AL 16.2, 17.0 and 18.1. |
| 6328 to 6330 | AL0162 | A trigger name that no page has, in the request page of a reportextension (6328), a report (6329) and an XMLport (6330). |
| 6530 | AL0440 | A codeunit procedure named `Run` without parameters: local, public, internal, with a return value, other case (al-runner 11754). |
| 6531 | AL0155 | A codeunit global variable named `Run`, also in a test codeunit (al-runner 11754). |

Legacy Statistics compatibility: cases 2971 (extension anchor, AL0271) and 2972 (TestPage member, AL0132) apply from BC29. The public replacements are SalesOrderStatistics and SalesStatistics.
