// Publisher and return type name resolution across twin tables: table "LT SN Shared Table" is declared twice, in two namespaces of two
// apps. This one is in namespace LT.SN.Alpha of AL Language XApp A; its twin 61112 is in namespace LT.SN.Beta of AL Language XApp B
// (tests/al-language-xapp-b/SnXbSharedTable.al). An app may not declare two objects of one name, even in two namespaces (AL0197), so
// the twins live in two apps. Codeunit "LT SN Table Maker" returns a record of this twin.
// Tests: tests/al-language/events/subscriber-namespace/SnTable*.al and tests/al-language/language/namespaces/NsReturnTypeTests.al.
namespace LT.SN.Alpha;

table 61132 "LT SN Shared Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Alpha Note"; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    procedure Ping(var Log: Text)
    begin
        OnPing(Log);
    end;

    procedure AlphaText(): Text
    begin
        exit('alpha:' + "Alpha Note");
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing(var Log: Text)
    begin
    end;
}

codeunit 61132 "LT SN Table Maker"
{
    procedure Make() Result: Record "LT SN Shared Table"
    begin
        Result."Alpha Note" := 'made in alpha';
    end;
}
