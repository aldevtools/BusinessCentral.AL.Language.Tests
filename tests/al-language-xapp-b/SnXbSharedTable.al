// Publisher and return type name resolution across twin tables: table "LT SN Shared Table" is declared twice, in two namespaces of two
// apps. This one is in namespace LT.SN.Beta of AL Language XApp B; its twin 61132 is in namespace LT.SN.Alpha of AL Language XApp A
// (tests/al-language-xapp-a/SnXaSharedTable.al). It has other fields than its twin, so a name that resolves to the wrong twin does
// not compile. Tests: tests/al-language/events/subscriber-namespace/SnTable*.al and tests/al-language/language/namespaces/NsReturnTypeTests.al.
namespace LT.SN.Beta;

table 61112 "LT SN Shared Table"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Beta Note"; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    procedure Ping(var Log: Text)
    begin
        OnPing(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing(var Log: Text)
    begin
    end;
}
