// Scope: in-scope
// Fixtures used: tables of the multi-extension table caption probe (codeunit 76039 "TlForeignExtensionBaseUnit" in
//   tests/al-language), extended by tableextensions in this app, in tests/al-language and in
//   tests/al-language-support. This app ships the de-DE units for the table captions.
// Probe: extension sets beyond one foreign tableextension: three own-app extensions, two and three or more foreign
//   extensions from one app or two apps, and an own-app extension beside a foreign one in both object-id orders.
// Values: measured on a local BC 27 series, minor 6 (build 48260.0/48260.2) under GlobalLanguage 1031 (de-DE); not
//   pinned by a CI run on this pull request.

table 54152 "TlCap Three Own Ext"
{
    Caption = 'TlCap Three Own Ext';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 61126 "TlCap Three Own A" extends "TlCap Three Own Ext"
{
}

tableextension 61128 "TlCap Three Own B" extends "TlCap Three Own Ext"
{
}

tableextension 61129 "TlCap Three Own C" extends "TlCap Three Own Ext"
{
}

table 54153 "TlCap Two Foreign"
{
    Caption = 'TlCap Two Foreign';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 54154 "TlCap Two Apps A"
{
    Caption = 'TlCap Two Apps A';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 54155 "TlCap Two Apps B"
{
    Caption = 'TlCap Two Apps B';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 54156 "TlCap Three Foreign Two Apps"
{
    Caption = 'TlCap Three Foreign Two Apps';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 54157 "TlCap Four Foreign Two Apps"
{
    Caption = 'TlCap Four Foreign Two Apps';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 54158 "TlCap Three Foreign One App"
{
    Caption = 'TlCap Three Foreign One App';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

table 54159 "TlCap Mixed Own First"
{
    Caption = 'TlCap Mixed Own First';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 61362 "TlCap Mixed Own First Own Ext" extends "TlCap Mixed Own First"
{
}

table 79958 "TlCap Mixed Foreign First"
{
    Caption = 'TlCap Mixed Foreign First';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 96301 "TlCap Mixed Frgn First Own Ext" extends "TlCap Mixed Foreign First"
{
}

table 79959 "TlCap Own And Two Foreign"
{
    Caption = 'TlCap Own And Two Foreign';
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

tableextension 96302 "TlCap Own Two Foreign Own Ext" extends "TlCap Own And Two Foreign"
{
}
