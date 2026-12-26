// Fixture of the twin table probe (tests/al-language/language/namespaces/general/TwTable*.al): table "LT TW Twin" is declared in the
// apps AL Language Twin Alpha, Beta, Gamma and Delta, each in its own namespace (an app may not declare two objects of one name, AL0197).
namespace TW.ExtGamma;

using TW.Gamma;

tableextension 86112 "LT TW Twin Ext Gamma" extends "LT TW Twin"
{
    fields
    {
        field(86112; "Ext Gamma Flag"; Boolean) { }
    }

    trigger OnInsert()
    begin
        OnExtInserted(Rec.Code);
    end;

    procedure PingExt(var Log: Text)
    begin
        OnExtPing(Log);
    end;

    procedure PingExtBiz(var Log: Text)
    begin
        OnExtBiz(Log);
    end;

    procedure PingExtInt(var Log: Text)
    begin
        OnExtInt(Log);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnExtPing(var Log: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnExtInserted(Code: Code[10])
    begin
    end;

    [BusinessEvent(false)]
    local procedure OnExtBiz(var Log: Text)
    begin
    end;

    [InternalEvent(false)]
    local procedure OnExtInt(var Log: Text)
    begin
    end;
}
