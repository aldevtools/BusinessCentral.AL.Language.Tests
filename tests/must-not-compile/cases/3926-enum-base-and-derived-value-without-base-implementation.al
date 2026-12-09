// @expect AL0596 | Value 'V' does not implement interface 'Interface "MNC EB IBase"' and there is no default implementation for the mentioned interface.
// Enum whose implements list names a base interface and an interface that extends it (al-runner issue 10162): a value that
// names only the derived implementation, no DefaultImplementation. The derived implementation does not cover the base.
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

enum 50002 "MNC EB Both" implements "MNC EB IBase", "MNC EB IDer"
{
    value(0; V) { Implementation = "MNC EB IDer" = "MNC EB CDer"; }
}
