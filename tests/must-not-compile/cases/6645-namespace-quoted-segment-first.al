// @expect AL0379 | The name '"Foo Bar"' cannot be used as an identifier because it does not comply with the Common Language Specification
// al-runner issue 13049: a quoted segment in a namespace line; every quoted segment is rejected, with its quotes in the text.
namespace "Foo Bar".Baz;

codeunit 50000 "MNC NS Segment" { }
