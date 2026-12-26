# collections

List, Dictionary and the array functions (CopyArray, ArrayLen, CompressArray).

## Topics

- (area folder itself): 36 AL files that are about the area as a whole or were not given a topic yet.
- `../datatypes/system/copyarray/`: CopyArray with a procedure result as source or target (1 AL file).
- `array-result-element/`: reading one element of the array a procedure returns, `P.GetInts()[2]`: receivers, index positions and errors, call order, writes through the result, an index call that changes the source array, three and ten dimensions, and the same access for each element type (3 AL files).
- `../language/variables/arrays/`: arrays whose elements are objects (streams, HTTP, JSON, XML, TextBuilder, Notification, ErrorInfo, codeunit, interface, query): which writes, `Clear`, `:=` and CopyArray one element shares with the others; `ArraySharedObject*.al` measures the five types that share one object further: by-value and `var` arguments, returned arrays, rows, ClearAll per object kind, a page that saves, and `ArraySharedObjectHolders.al` resets that reach the array through a codeunit, interface, record, page or report (al-runner issue 10653).
- `../language/variables/arrays/`: rows of multi-dimensional arrays: clear, pass by value and var, CopyArray (1 AL file).
- `../datatypes/list/getrange/`, `../datatypes/list/set/`, `../datatypes/dictionary/set/`: List.Set and Dictionary.Set inside a foreach (over the same list, another list, Keys and Values) and List.GetRange on empty and short lists for every Index and Count, result and error, for ten item types (13 AL files; al-runner issue 10206).

A new topic gets a line here in the same pull request (standing rule 8 in CONTRIBUTING.md).

## Shared fixtures used here

- codeunit 69160 "Probe Observer": 27 files
- table 60000 "ALT Universal": 2 files

## Other apps

- Same area in other apps (only what cannot compile in the Cloud app): none.
- Must-not-compile cases (29, in `tests/must-not-compile/cases/`, listed by `tests/must-not-compile/areas.tsv`): `0225-list-no-length`, `0226-dictionary-no-size`, `0246-list-add-no-args`, `0247-list-add-wrong-type`, `0248-dictionary-add-one-arg`, `0249-dictionary-add-wrong-value`, `0291-assign-scalar-to-array`, `0294-array-too-many-indices`, `0295-array-size-zero`, `0966-navapp-list-resources-appid`, `1162-copyarray-one-dimension-into-two-dimensions`, `1254-group-freezecolumn`, `1255-group-gridlayout`, `1256-group-indentationcolumn`, `1257-group-indentationcontrols`, `1258-group-treeinitialstate`, `1396-array-with-11-dimensions`, `1397-array-with-1000001-elements`, `1744-dictionary-option-value-type`, `1745-dictionary-option-members-value-type`, `1746-list-of-option`, `1748-dictionary-of-record`, `2009-option-in-decimal-list`, `2302-testdatasource-with-test-attribute`, `2631-field-visible-array-element`, `2640-clear-of-array-procedure-result`, `2641-assign-array-from-procedure-result`, `2770-list-of-variant`, `2771-dictionary-of-variant-value`.

## Adding a test

1. Search this area for a test that already pins the behavior. If one does, cite it and write nothing.
2. Add `[Test]` procedures at the end of the existing codeunit of the topic. Make a new codeunit only for a new topic.
3. Use the shared fixtures. A local object needs a `// local object: <reason>` line.
4. Name the folder after the topic, never after a writer, an issue or a batch.
5. Renaming a test or a codeunit, or renumbering a codeunit, needs a line in `tests/rename-map.tsv`. Read the standing rules in `CONTRIBUTING.md` first.
