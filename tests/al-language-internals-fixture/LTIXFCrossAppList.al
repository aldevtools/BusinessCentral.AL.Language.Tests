// Interfaces for the cross-app cells of interfaces that extend a list (al-runner issue 9946).
// The test app (codeunits/interfaces/IxMultiExtendsCrossApp.al) declares interfaces that extend these roots, alone or
// in a list with its own interfaces, and implements them. "LT IXF ListAB" and "LT IXF ChainAB" are a list and a chain
// declared in this app; "LT IXF Impl ListAB" and enum "LT IXF Kind" implement the list in this app.
interface "LT IXF RootA"
{
    procedure RootA(): Text;
}

interface "LT IXF RootB"
{
    procedure RootB(): Text;
}

interface "LT IXF RootC"
{
    procedure RootC(): Text;
}

interface "LT IXF RootD"
{
    procedure RootD(): Text;
}

interface "LT IXF RootE"
{
    procedure RootE(): Text;
}

interface "LT IXF RootF"
{
    procedure RootF(): Text;
}

interface "LT IXF ListAB" extends "LT IXF RootA", "LT IXF RootB"
{
    procedure ListAB(): Text;
}

interface "LT IXF ChainAB" extends "LT IXF ListAB"
{
    procedure ChainAB(): Text;
}

codeunit 61060 "LT IXF Impl ListAB" implements "LT IXF ListAB"
{
    procedure RootA(): Text
    begin
        exit('fixture a');
    end;

    procedure RootB(): Text
    begin
        exit('fixture b');
    end;

    procedure ListAB(): Text
    begin
        exit('fixture list');
    end;
}

enum 61061 "LT IXF Kind" implements "LT IXF ListAB"
{
    Extensible = false;

    value(0; Plain)
    {
        Implementation = "LT IXF ListAB" = "LT IXF Impl ListAB";
    }
}
#if BC29PLUS

interface "LT IXF RootDef"
{
    procedure Req(): Text;

    procedure Def(): Text
    begin
        exit('fixture default');
    end;
}
#endif
