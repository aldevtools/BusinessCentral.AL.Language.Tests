// Probe: TestPage Value assignment, SetValue of the held value, FindFirstField misses, validation error index,
// BelowxRec in OnInsertRecord.
codeunit 56884 "Probe Test Page FindFirstField"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "Probe Pf Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Txt := 'row' + Format(i);
            Row.Insert();
        end;
    end;

    [Test]
    procedure FindFirstField_Miss_ResultUnused_AndUsed()
    var
        Pg: TestPage "PB Tp List";
        Observer: Codeunit "Probe Observer";
        Found: Boolean;
    begin
        Seed();
        Pg.OpenEdit();
        Found := Pg.GoToKey(1);
        Found := Pg.FindFirstField(Txt, 'nomatch');
        Observer.Observe('findFirstUsed', Format(Found));
        Found := Pg.FindNextField(Txt, 'nomatch');
        Observer.Observe('findNextUsed', Format(Found));
        Found := Pg.FindPreviousField(Txt, 'nomatch');
        Observer.Observe('findPreviousUsed', Format(Found));
        Pg.Close();
        Observer.Expect('findFirstUsed', 'No');
        Observer.Expect('findNextUsed', 'No');
        Observer.Expect('findPreviousUsed', 'No');
        Observer.Verify();
    end;
}
