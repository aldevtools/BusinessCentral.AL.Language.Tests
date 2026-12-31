// Fixture of the company-open app order probe (tests/al-language/events/subscriber-order/CompanyOpenAppOrderTests.Codeunit.al,
// al-runner issue 12125). The order of the calls, in memory: one list per event, per session.
// BC versions: 27 - 29

// Run by id with an Integer record. Number = event * 100 + tag notes one call (only the first call per tag and event counts).
// Number = -(event * 100 + position) answers the tag at that position in Number, 0 when there is none.
codeunit 50293 "LT CO Order Log"
{
    SingleInstance = true;
    TableNo = Integer;
    InherentPermissions = X;
    InherentEntitlements = X;

    var
        Opened: List of [Integer];
        Completed: List of [Integer];

    trigger OnRun()
    var
        Value: Integer;
    begin
        Value := Abs(Rec.Number);
        if Rec.Number < 0 then begin
            if Value div 100 = 1 then
                Rec.Number := At(Opened, Value mod 100)
            else
                Rec.Number := At(Completed, Value mod 100);
            exit;
        end;
        if Value div 100 = 1 then
            Add(Opened, Value mod 100)
        else
            Add(Completed, Value mod 100);
    end;

    local procedure Add(var Tags: List of [Integer]; Tag: Integer)
    begin
        if not Tags.Contains(Tag) then
            Tags.Add(Tag);
    end;

    local procedure At(var Tags: List of [Integer]; Position: Integer): Integer
    begin
        if Position <= Tags.Count() then
            exit(Tags.Get(Position));
        exit(0);
    end;
}
