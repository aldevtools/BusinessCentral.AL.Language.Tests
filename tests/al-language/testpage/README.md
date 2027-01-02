# testpage

The TestPage and TestPart API: opening, navigating, fields and actions, filters, lifecycle and teardown.

## Topics

- (area folder itself): 289 AL files that are about the area as a whole or were not given a topic yet.
- `filters/`: SetRange, SetFilter, filter syntax and GetFilter(s); where a Worksheet or List stands, and which read triggers run, after SetFilter with a dropped `=` text on a Boolean or Enum field (13 AL files).
- `lifecycle/`: opening, closing and page variables (6 AL files).
- `notifications-and-control-values/`: notification handlers, control values read as decimal or text, role center TestPage (3 AL files).
- `../datatypes/testpage/new/`: writes between TestPage.New and SetValue, and when the new row is stored (1 AL file).
- `new-header-control-setvalue/`: SetValue and Value after TestPage.New on a List or Worksheet header control bound to a page variable or a global record field (2 AL files).
- `new-setvalue-insert/`: whether SetValue after TestPage.New inserts the new row, per host page type, part, route and typed field (1 AL file).
- `parts/`: page parts and subpages (49 AL files).
- `../datatypes/testpage/data-type/`: Value() of a text control (field, Text variable, MultiLine, RichContent) holding line breaks and markup, and the SetValue round trip (2 AL files).
- `saved-row-shown/`: what a list row shows after a move saved the edit and a later move came back to it (1 AL file).
- `../datatypes/testfield/data-type/`, `../datatypes/testfield/setvalue/`: SetValue and Value on controls of a page with no source table bound to global record fields (1 AL file).
- `../datatypes/testpage/close/`: what each way of closing a page (Close, OK, Yes, No, Cancel, CurrPage.Close, modal handler) does when saving the pending row fails, per page type, source and open mode (10 AL files).
- `bgtask-query-cache/`: what a page background task worker's Get and FindFirst see after earlier reads and table changes, committed or not (21 AL files).
- `currpage-update-header-field/`: CurrPage.Update from a header field of a List or Worksheet page, per page property, trigger, extension and subscriber shape, also the Base Application pages Sales Prices and Sales Line Discounts; `SqoTests.al`: which rows a list holds after a header OnValidate filters and updates, by the calls before it, the source of an earlier filter and the earlier header OnValidate (50 AL files).
- `view-mode-setvalue/`: SetValue on controls of a page opened with OpenView or OpenEdit, key fields and others (1 AL file).
- `currpage-update-header-field/`: CurrPage.Update from a header field of a List or Worksheet page, per page property, trigger, extension and subscriber shape (15 AL files).
- `../datatypes/testfield/setvalue/`: SetValue on controls of a page opened with OpenView or OpenEdit, key fields and others (4 AL files).
- `../datatypes/testfield/data-type/`: what TestPage field AsInteger(), AsDecimal(), AsBoolean(), AsDate(), AsTime() and AsDateTime() answer or raise per control type, value and binding (8 AL files).
- `close-after-gotokey/`: what a list reads at Close after GoToKey went away and back to the row read last, with an action, a failed action, a write, a filter or a sort in between (2 AL files).
- `close-after-move/`: CurrPage.Close() in a list action that leaves another row in Rec (control cells: actions that keep the shown row), per page type, read and close triggers, move and open route (4 AL files). Also code after the call, an error in `OnQueryClosePage`, `SourceTableView`, FlowFields and `Page.Run`.
- `list-read-order/`: the rows a list reads for a TestPage on open, after a sort set by the test, after Last(), First() and GoToKey, on 2, 5, 19, 20 and 25 rows, around failing, SaveRecord and Update actions, and after a Page.RunModal; OnClosePage raising after a second OnQueryClosePage, and a page variable's RunModal after a second OnQueryClosePage (2 AL files).
- `typed-date-text/`: texts typed into DateTime and Date controls: two-digit years, times, ISO dates, date words, refused texts (3 AL files).
- `find-field-deleted-row/`: Find...Field, GoToKey and GoToRecord after the row the page stands on was deleted or renamed, on lists and cards, and GoToKey and GoToRecord misses on a card (7 AL files).
- `worksheet-refill/`: a Worksheet over a temporary table whose header field or action empties and refills its rows, from an empty page or with held rows gone, and what an action reads around its trigger, per page trigger, row count, open mode, Find and CurrPage.Update (5 AL files).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 125 files
- table 60000 "ALT Universal": 7 files
- page 60016 "ALT List Page": 3 files
- enum 60009 "ALT Status": 2 files
- page 60821 "ALT Source Table View List": 2 files
- table 60006 "ALT Keyed": 2 files
- table 60003 "ALT Trigger Log": 2 files
- report 60018 "ALT Simple Report": 1 file
- page 60017 "ALT Card Page": 1 file
- codeunit 60634 "ALT Page Evt Manual Sub": 1 file
- codeunit 60635 "ALT Page Evt Veto Sub": 1 file
- page 60632 "ALT Page Evt Rows": 1 file

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (17, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0561-testpage-prev`, `0562-testpart-prev`, `1120-testrequestpage-dataitem-setrange`, `1211-modalpagehandler-testpage-with-response`, `1212-testpage-delete-action`, `1601-testpage-ok-cancel-unused`, `1602-testpage-delete`, `1632-testpage-pageext-procedure`, `1864-testpage-cannot-reach-pending-special-controls`, `2570-testpage-getrecord`, `2571-testpart-getrecord`, `5400-testfield-value-methods-unused`, `5401-testpart-value-methods-unused`, `5402-testpage-value-methods-unused`, `5403-testaction-testfilter-value-methods-unused`, `5404-testrequestpage-value-methods-unused`, `5405-testfield-getoption-unused-shapes`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.

- `../datatypes/testpage/openview/`: neutral public-API and page contracts reproduced from AL Runner reports.
- `open-modes/`: what a page shows and allows per open mode (OpenNew, OpenEdit, OpenView, Run, RunPageMode), page type, page properties and `Editable` on the page variable; also a dialog over a view without a row or with `ModifyAllowed = false`, and a Page variable run modally twice; table tests, one `Assert` per row.
- `typed-decimal-places/`: SetValue on a decimal control with more decimal places than the control takes, per format property, argument type, page type and language, and calculations, blanks, bounds and Integer controls (6 AL files). TypedNumberShapes: the field places by page type and source, the words under 1036, 1030, 1031 and 1043, the empty text in a Variant, and a missing value behind an operator.
