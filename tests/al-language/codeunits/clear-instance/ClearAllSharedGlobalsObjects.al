// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Objects of ClearAllSharedGlobalsTests.al: a store with one Integer that implements an interface, and a codeunit that
// holds such a store.

interface "CTZ Shared Face"
{
    procedure Prime(NewNum: Integer);
    procedure State(): Text;
}

codeunit 62010 "CTZ Shared Store" implements "CTZ Shared Face"
{
    var
        Num: Integer;

    procedure Prime(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('num=%1', Num));
    end;
}

codeunit 62011 "CTZ Shared Root"
{
    var
        Node: Codeunit "CTZ Shared Store";
        Num: Integer;

    procedure Link(var NewNode: Codeunit "CTZ Shared Store")
    begin
        Node := NewNode;
    end;

    procedure Prime(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('root=%1 node[%2]', Num, Node.State()));
    end;
}
