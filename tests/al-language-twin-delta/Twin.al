// Fixture of the twin table probe (tests/al-language/language/namespaces/general/TwTable*.al): table "LT TW Twin" is declared in the
// apps AL Language Twin Alpha, Beta, Gamma and Delta, each in its own namespace (an app may not declare two objects of one name, AL0197).
namespace TW.Delta;

table 86104 "LT TW Twin"
{
    Access = Internal;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Delta Note"; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        OnInserted(Rec.Code);
    end;

    procedure Ping(var Log: Text)
    begin
        OnPing(Log);
    end;

    procedure PingBiz(var Log: Text)
    begin
        OnBiz(Log);
    end;

    procedure PingInt(var Log: Text)
    begin
        OnInt(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing(var Log: Text)
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnBiz(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInserted(Code: Code[10])
    begin
    end;

    [InternalEvent(false)]
    local procedure OnInt(var Log: Text)
    begin
    end;
}
