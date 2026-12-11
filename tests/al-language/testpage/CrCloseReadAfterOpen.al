// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 89310 "LT SF Day Row" of testpage/PnF06FindListMoves.al; codeunit 89350
//   (this file) and local copies of the log, day walker and day list of writer WD in that file: codeunits 89351 and 89352, page
//   89353 (a SingleInstance codeunit is not shared between test codeunits); pages 89355 and 89356, the day list made editable
//   and the day list positioned by its OnOpenPage
// Probe: each test asserts what TestPage.Close() reads of a list served by OnFindRecord, OnNextRecord and OnAfterGetRecord (a
//   copy of the day list of writer WD), after the open and after a few moves. Observed on BC 27.5, 28.5 and 29.0 by the CI of the
//   first round, then asserted. Close reads the row the cursor stands on (R<day>), except on a list that opened on its first row
//   and stands there again.
//   Second round (al-runner issue 10494), observed on BC 27.5, 28.5 and 29.0 by the CI of its first look, then asserted: on the
//   top row the list holds Close reads nothing, after 20 Previous from day 30 (day 10, 9 rows below day 1) and from day 21
//   (day 1), after 20 Previous, Next and Previous from day 30, and after 14 Previous from day 15 (day 1, which the step back
//   reached). With no move, the day list made editable and the day list its OnOpenPage positions on day 30 read the row the
//   cursor stands on (R30), as the day list does.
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

    [Test]
    procedure CR_DayList_OpensOnDayThirty_TwentyPrevious_Close()
    begin
        CR_VerifyClose(30, PadStr('', 20, 'P'), '10',
            'PYes:29[],PYes:28[],PYes:27[],PYes:26[],PYes:25[],PYes:24[],PYes:23[],PYes:22[],PYes:21[],' +
            'PYes:20[],PYes:19[],PYes:18[],PYes:17[],PYes:16[],PYes:15[],PYes:14[],PYes:13[],PYes:12[],' +
            'PYes:11[],PYes:10[],',
            '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayTwentyOne_TwentyPrevious_Close()
    begin
        CR_VerifyClose(21, PadStr('', 20, 'P'), '1',
            'PYes:20[],PYes:19[],PYes:18[],PYes:17[],PYes:16[],PYes:15[],PYes:14[],PYes:13[],PYes:12[],' +
            'PYes:11[],PYes:10[],PYes:9[],PYes:8[],PYes:7[],PYes:6[],PYes:5[],PYes:4[],PYes:3[],' +
            'PYes:2[],PYes:1[],',
            '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayThirty_TwentyPrevious_NextAndPrevious_Close()
    begin
        CR_VerifyClose(30, PadStr('', 20, 'P') + 'NP', '10',
            'PYes:29[],PYes:28[],PYes:27[],PYes:26[],PYes:25[],PYes:24[],PYes:23[],PYes:22[],PYes:21[],' +
            'PYes:20[],PYes:19[],PYes:18[],PYes:17[],PYes:16[],PYes:15[],PYes:14[],PYes:13[],PYes:12[],' +
            'PYes:11[],PYes:10[],NYes:11[],PYes:10[],',
            '');
    end;

    [Test]
    procedure CR_DayList_OpensOnDayFifteen_FourteenPrevious_Close()
    begin
        CR_VerifyClose(15, PadStr('', 14, 'P'), '1',
            'PYes:14[],PYes:13[],PYes:12[],PYes:11[],PYes:10[],PYes:9[],PYes:8[],PYes:7[],PYes:6[],' +
            'PYes:5[],PYes:4[],PYes:3[],PYes:2[],PYes:1[],',
            '');
    end;

    [Test]
    procedure CR_EditableDayList_OpensOnDayThirty_NoMove_Close()
    var
        List: TestPage "LT CR Editable Day List";
        Log: Codeunit "LT CR Log";
        Walker: Codeunit "LT CR Day Walker";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(30);
        Observer.Expect('day', '30');
        Observer.Expect('close', 'R30;');
        List.OpenView();
        Log.Take();
        Observer.Observe('day', List."Day No.".Value());
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Verify();
    end;

    [Test]
    procedure CR_OpenPageDayList_OpensOnDayThirty_NoMove_Close()
    var
        List: TestPage "LT CR Open Day List";
        Log: Codeunit "LT CR Log";
        Walker: Codeunit "LT CR Day Walker";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(1);
        Observer.Expect('open',
            'O;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;' +
            'N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;' +
            'N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;' +
            'N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;' +
            'N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;' +
            'N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;' +
            'N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;' +
            'N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('day', '30');
        Observer.Expect('close', 'R30;');
        List.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('day', List."Day No.".Value());
        List.Close();
        Observer.Observe('close', Log.Take());
        Walker.SetDays(0, 0);
        Observer.Verify();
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
        Initialize(StartDayNo);
        Observer.Expect('day', ExpectedDay);
        Observer.Expect('walk', ExpectedWalk);
        Observer.Expect('close', ExpectedClose);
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

// local object: the day list above, made editable (no Editable property); opened by OpenView.
page 89355 "LT CR Editable Day List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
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

// local object: the day list above, positioned by its OnOpenPage on day 30 (the walker's start day is 1 in the test).
page 89356 "LT CR Open Day List"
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

    trigger OnOpenPage()
    begin
        Pos := 20300130D;
        Log.Add('O');
    end;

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
        Log: Codeunit "LT CR Log";
        Pos: Date;
}
