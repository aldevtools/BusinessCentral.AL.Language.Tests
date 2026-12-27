// Scope: fixture tableextensions of the multi-extension table caption probe (codeunit 76039
//   "TlForeignExtensionBaseUnit" in tests/al-language). They extend tables of AL Language XApp C and ship no unit for
//   the base captions in this app's translation files.
// Probe: foreign tableextensions of a second app next to those of tests/al-language, for two, three and four foreign
//   extensions and for an own-app extension beside foreign ones.

tableextension 50201 "TlCap Two Apps A Sup Ext" extends "TlCap Two Apps A"
{
}

tableextension 90059 "TlCap Two Apps B Sup Ext" extends "TlCap Two Apps B"
{
}

tableextension 91060 "TlCap Three Two Apps Sup Ext" extends "TlCap Three Foreign Two Apps"
{
}

tableextension 91061 "TlCap Four Two Apps Sup A" extends "TlCap Four Foreign Two Apps"
{
}

tableextension 91062 "TlCap Four Two Apps Sup B" extends "TlCap Four Foreign Two Apps"
{
}

tableextension 91063 "TlCap Own Two Foreign Sup Ext" extends "TlCap Own And Two Foreign"
{
}
