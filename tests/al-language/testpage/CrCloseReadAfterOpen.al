// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); from testpage/PnF06FindListMoves.al: codeunit 73869 "LT PnF FL Log", codeunit 89316
//   "TP FL Wide Day Walker", page 89317 "TP FL Wide Day List"; codeunit 89350 (this file)
// Probe: first look. Each test observes what TestPage.Close() reads of a list served by OnFindRecord, OnNextRecord and
//   OnAfterGetRecord (the day list of writer WD), after the open and after a few moves. The values are recorded, not asserted yet.
// Facts: the log of the walker (F: OnFindRecord, N: OnNextRecord, R<day>: OnAfterGetRecord) between the last step and the end of
//   Close. The list holds days 1 to 60 and opens on day 30 (its open read steps back over a full window of 20 rows above, and
//   stops), on day 21 (the step back reaches day 1 with a full window), on day 15 (the step back reaches day 1 before a full
//   window) and on day 1 (no row above).
// BC versions: 27.5, 28.5 and 29.0 by CI

codeunit 89350 "LT CR Close Read After Open"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_NoMove_Close()
    begin
        CR_ObserveClose(30, '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayTwentyOne_NoMove_Close()
    begin
        CR_ObserveClose(21, '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayFifteen_NoMove_Close()
    begin
        CR_ObserveClose(15, '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayOne_NoMove_Close()
    begin
        CR_ObserveClose(1, '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_Next_Close()
    begin
        CR_ObserveClose(30, 'N');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_Previous_Close()
    begin
        CR_ObserveClose(30, 'P');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_NextAndPrevious_Close()
    begin
        CR_ObserveClose(30, 'NP');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayOne_NextAndPrevious_Close()
    begin
        CR_ObserveClose(1, 'NP');
    end;

    local procedure Initialize(StartDayNo: Integer)
    var
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
    begin
        Log.Take();
        Walker.SetDays(60, StartDayNo);
    end;

    // Opens the day list on day StartDayNo of 60 by OpenView, moves by Moves (N: Next, P: Previous), then closes it. Observes the
    // day the list shows before the close, the log of the moves and the log of the close.
    local procedure CR_ObserveClose(StartDayNo: Integer; Moves: Text)
    var
        List: TestPage "TP FL Wide Day List";
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "TP FL Wide Day Walker";
        Observer: Codeunit "Probe Observer";
        I: Integer;
        Walk: Text;
    begin
        Initialize(StartDayNo);
        List.OpenView();
        Log.Take();
        for I := 1 to StrLen(Moves) do
            if Moves[I] = 'N' then
                Walk += 'N' + Format(List.Next()) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],'
            else
                Walk += 'P' + Format(List.Previous()) + ':' + List."Day No.".Value() + '[' + Log.Take() + '],';
        Observer.Observe('day', List."Day No.".Value());
        Observer.Observe('walk', Walk);
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Finish();
    end;
}
