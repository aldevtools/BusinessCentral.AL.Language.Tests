// @expect AL0379 | The name '"Foo"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Foo Bar"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Key"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Local"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Bar"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Bar"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Bar"' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0379 | The name '"Baz"' cannot be used as an identifier because it does not comply with the Common Language Specification
// al-runner issue 13049: a quoted namespace segment in a using line; every quoted segment is rejected, with its quotes in the text.
using "Foo";
using "Foo Bar";
using "Key";
using "Local".Foo;
using Foo."Bar";
using Foo."Bar".Baz;
using Foo."Bar"."Baz";
codeunit 50000 "MNC NS Using" { }
