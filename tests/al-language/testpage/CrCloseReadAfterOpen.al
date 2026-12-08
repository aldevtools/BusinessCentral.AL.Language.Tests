// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 89310 "LT SF Day Row" of testpage/PnF06FindListMoves.al; codeunit 89350
//   (this file) and local copies of the log, day walker and day list of writer WD in that file: codeunits 89351 and 89352, page
//   89353 (a SingleInstance codeunit is not shared between test codeunits)
// Probe: each test asserts what TestPage.Close() reads of a list served by OnFindRecord, OnNextRecord and OnAfterGetRecord (a
//   copy of the day list of writer WD), after the open and after a few moves. Observed on BC 27.5, 28.5 and 29.0 by the CI of the
//   first round, then asserted. Close reads the row the cursor stands on (R<day>), except on a list that opened on its first row
//   and stands there again.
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
        CR_VerifyClose(30, '', '30', '', 'R30;');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayTwentyOne_NoMove_Close()
    begin
        CR_VerifyClose(21, '', '21', '', 'R21;');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayFifteen_NoMove_Close()
    begin
        CR_VerifyClose(15, '', '15', '', 'R15;');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayOne_NoMove_Close()
    begin
        CR_VerifyClose(1, '', '1', '', '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_Next_Close()
    begin
        CR_VerifyClose(30, 'N', '31', 'NYes:31[],', 'R31;');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_Previous_Close()
    begin
        CR_VerifyClose(30, 'P', '29', 'PYes:29[],', 'R29;');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_NextAndPrevious_Close()
    begin
        CR_VerifyClose(30, 'NP', '30', 'NYes:31[],PYes:30[],', 'R30;');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayOne_NextAndPrevious_Close()
    begin
        CR_VerifyClose(1, 'NP', '1', 'NYes:2[],PYes:1[],', '');
    end;

    local procedure Initialize(StartDayNo: Integer)
    var
        Log: Codeunit "LT CR Log";
        Walker: Codeunit "LT CR Day Walker";
    begin
        Log.Take();
        Walker.SetDays(60, StartDayNo);
    end;

    // Opens the day list on day StartDayNo of 60 by OpenView, moves by Moves (N: Next, P: Previous), then closes it. Verifies the
    // day the list shows before the close (ExpectedDay), the log of the moves (ExpectedWalk) and the log of the close (ExpectedClose).
    local procedure CR_VerifyClose(StartDayNo: Integer; Moves: Text; ExpectedDay: Text; ExpectedWalk: Text; ExpectedClose: Text)
    var
        List: TestPage "LT CR Day List";
        Log: Codeunit "LT CR Log";
        Walker: Codeunit "LT CR Day Walker";
        Observer: Codeunit "Probe Observer";
        I: Integer;
        Walk: Text;
    begin
        Observer.Expect('day', ExpectedDay);
        Observer.Expect('walk', ExpectedWalk);
        Observer.Expect('close', ExpectedClose);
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
        Observer.Verify();
    end;
}

// local object: a copy of codeunit 73869 "LT PnF FL Log", SingleInstance, so not shared with codeunit 73874.
codeunit 89351 "LT CR Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

// local object: a copy of codeunit 89316 "TP FL Wide Day Walker", SingleInstance, so not shared with codeunit 73874.
codeunit 89352 "LT CR Day Walker"
{
    // SingleInstance: the list and the test share the range a test sets with SetDays (rows on every day 1 to LastDayNo,
    // the first read on StartDayNo); 60 and 30 until a test sets it. The position stays in each page's own Pos.
    SingleInstance = true;

    var
        Log: Codeunit "LT CR Log";
        LastDayNo: Integer;
        StartDayNo: Integer;

    procedure SetDays(NewLastDayNo: Integer; NewStartDayNo: Integer)
    begin
        LastDayNo := NewLastDayNo;
        StartDayNo := NewStartDayNo;
    end;

    procedure DayNo(Day: Date): Integer
    begin
        if Day = 0D then
            exit(0);
        exit(Day - 20291231D);
    end;

    local procedure FirstDay(): Date
    begin
        exit(20300101D);
    end;

    local procedure LastDay(): Date
    begin
        if LastDayNo = 0 then
            exit(20300301D);
        exit(20291231D + LastDayNo);
    end;

    local procedure StartDay(): Date
    begin
        if StartDayNo = 0 then
            exit(20300130D);
        exit(20291231D + StartDayNo);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := StartDay();
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (Pos >= FirstDay()) and (Pos <= LastDay());
                    '>':
                        if Pos < LastDay() then begin
                            Pos := Pos + 1;
                            Found := true;
                        end;
                    '<':
                        if Pos > FirstDay() then begin
                            Pos := Pos - 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            Pos := FirstDay();
                            Found := true;
                        end;
                    '+':
                        begin
                            Pos := LastDay();
                            Found := true;
                        end;
                end;
        if Found then
            Fill(Row, Pos);
        Log.Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        Target: Date;
        Result: Integer;
    begin
        if Row.Day <> Pos then
            Pos := Row.Day;
        Target := Pos + Steps;
        if Target < FirstDay() then
            Target := FirstDay();
        if Target > LastDay() then
            Target := LastDay();
        Result := Target - Pos;
        if Result <> 0 then begin
            Pos := Target;
            Fill(Row, Pos);
        end;
        Log.Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(DayNo(Pos)));
        exit(Result);
    end;

    procedure Read(var Row: Record "LT SF Day Row" temporary; var Pos: Date)
    begin
        Pos := Row.Day;
        Log.Add('R' + Format(DayNo(Row.Day)));
    end;

    local procedure Fill(var Row: Record "LT SF Day Row" temporary; Day: Date)
    begin
        if not Row.Get(Day) then begin
            Row.Init();
            Row.Day := Day;
            Row."Day No." := DayNo(Day);
            Row.Insert();
        end;
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}

// local object: a copy of page 89317 "TP FL Wide Day List" over the walker above; the list the tests close.
page 89353 "LT CR Day List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "LT CR Day Walker";
        Pos: Date;
}
