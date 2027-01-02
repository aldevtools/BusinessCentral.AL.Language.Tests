// @expect AL0379 | The name '' cannot be used as an identifier because it does not comply with the Common Language Specification
// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ';' expected
// @expect AL0198 | Expected one of the application object keywords (table, tableextension, page, pageextension, pagecustomization, profile, profileextension, codeunit, report, reportextension, xmlport, query, controladdin, dotnet, enum, enumextension, interface, permissionset, permissionsetextension, entitlement)
// al-runner issue 13049: a namespace segment named, unquoted, by a word the AL compiler does not take as a name, in a namespace line.
namespace Kx1.Fieldelement.Kz1;

codeunit 50000 "MNC NS Segment" { }
