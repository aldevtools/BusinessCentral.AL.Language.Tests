// @expect AL0379 | The name '' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0114 | Syntax error, integer literal expected
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, 'extends' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// al-runner issue 13049: a namespace segment named, unquoted, by a word the AL compiler does not take as a name, in a namespace line.
namespace Kx1.Tableextension.Kz1;

codeunit 50000 "MNC NS Segment" { }
