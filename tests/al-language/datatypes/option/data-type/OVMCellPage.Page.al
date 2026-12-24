// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
page 83175 "OVM Cell Page"
{
    [IntegrationEvent(false, false)]
    local procedure OnMem(var Value: Option; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnWith(var Value: Option First,Second,Third; var Seen: Text)
    begin
    end;

    procedure RaiseMem(var Value: Option First,Second,Third; var Seen: Text)
    var
        L: Option First,Second,Third;
    begin
        L := Value;
        OnMem(L, Seen);
        Value := L;
    end;

    procedure RaiseWith(var Value: Option First,Second,Third; var Seen: Text)
    var
        L: Option First,Second,Third;
    begin
        L := Value;
        OnWith(L, Seen);
        Value := L;
    end;
}
