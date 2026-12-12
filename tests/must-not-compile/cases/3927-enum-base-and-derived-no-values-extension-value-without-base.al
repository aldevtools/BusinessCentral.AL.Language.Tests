// @expect AL0596 | Value 'V' does not implement interface 'Interface "MNC EB IBase"' and there is no default implementation for the mentioned interface.
// Enum whose implements list names a base interface and an interface that extends it (al-runner issue 10162): no values and a
// DefaultImplementation of the derived interface only (the shape of System Application's Email Connector); an enumextension value
// with no Implementation. The derived default does not cover the base.
interface "MNC EB IBase"
{
    procedure Base(): Text;
}

interface "MNC EB IDer" extends "MNC EB IBase"
{
    procedure Der(): Text;
}

codeunit 50000 "MNC EB CBase" implements "MNC EB IBase"
{
    procedure Base(): Text
    begin
        exit('base');
    end;
}

codeunit 50001 "MNC EB CDer" implements "MNC EB IDer"
{
    procedure Base(): Text
    begin
        exit('base');
    end;

    procedure Der(): Text
    begin
        exit('der');
    end;
}

enum 50002 "MNC EB NoValues" implements "MNC EB IBase", "MNC EB IDer"
{
    Extensible = true;
    DefaultImplementation = "MNC EB IDer" = "MNC EB CDer";
}

enumextension 50003 "MNC EB NoValues Ext" extends "MNC EB NoValues"
{
    value(50000; V) { }
}
