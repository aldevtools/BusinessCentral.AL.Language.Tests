// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the pages and walker of pages/parts/PartOpenReadsTwiceOpenPage.al and its tables; test
//   codeunit 67771
// local object: none of its own.
// Probe (al-runner issue 10741, review of runner PR 11654): the first page open of a session. CI runs a pull request's own test
//   codeunits alone and in ID order, so in that run this codeunit, the lowest ID of the pull request, opens the FindFirst part on a Card host before any
//   other test. A full run (all codeunits) runs other codeunits first, so what it observes holds for the pull request's run.
// BC versions: 27-29
codeunit 67771 "PAG AM Cold Session Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetAsk(1, false, false);
        Walker.Take();
        Once.Reset();
    end;

    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    local procedure MovesWindow(Day: Integer) Result: Text
    var
        i: Integer;
    begin
        Result := 'R' + Format(Day) + ';';
        for i := Day + 1 to Day + 19 do
            Result += 'N(1)=1:' + Format(i) + ';R' + Format(i) + ';';
        Result += 'R' + Format(Day) + ';';
        for i := Day - 1 downto Day - 20 do
            Result += 'N(-1)=-1:' + Format(i) + ';R' + Format(i) + ';';
    end;

    local procedure MovesSqueeze(Log: Text) Result: Text
    var
        Day: Integer;
    begin
        Result := Log;
        for Day := 21 to 40 do
            Result := Result.Replace(MovesWindow(Day), 'W' + Format(Day) + ';');
    end;

    [Test]
    procedure FirstPageOfTheSession()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
    begin
        Initialize();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;
}
