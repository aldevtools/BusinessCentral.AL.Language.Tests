// @expect AL0595 | 'MNC EB DerOnly' does not implement Interface "MNC EB IBase".
// Enum whose implements list names only a derived interface (al-runner issue 10162): a value that also names an
// implementation of the base interface. The base is not in the list.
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

enum 50002 "MNC EB DerOnly" implements "MNC EB IDer"
{
    value(0; V) { Implementation = "MNC EB IDer" = "MNC EB CDer", "MNC EB IBase" = "MNC EB CBase"; }
}
