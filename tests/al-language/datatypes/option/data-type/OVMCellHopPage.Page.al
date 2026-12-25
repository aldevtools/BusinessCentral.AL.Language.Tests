// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: own objects only
page 89122 "OVM Cell Hop Page"
{
    procedure HopOwnLocal(Mode: Integer; var Seen: Text) Res: Text
    var
        V: Option;
    begin
        V := 1;
        Hop(V, Mode, Seen);
        Res := Format(V) + '/' + Format(V, 0, 2);
    end;

    local procedure Hop(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
        PageEvent(Value, Mode, Seen);
    end;

    [IntegrationEvent(false, false)]
    local procedure PageEvent(var Value: Option First,Second,Third; Mode: Integer; var Seen: Text)
    begin
    end;
}
