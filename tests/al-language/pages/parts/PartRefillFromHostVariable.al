// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69430 (walker and log), pages 69431 to 69433, test codeunit 69434
// local object: the trigger shape of the part (OnFindRecord, OnNextRecord, OnAfterGetRecord over a temporary table, a procedure that
//   empties it and calls CurrPage.Update(false)) and the host's variable control whose OnValidate calls that procedure are what the
//   tests measure.
// Probe (al-runner issue 10401): page 99000887 "Work Center Load" of Base Application is a ListPlus host whose control
//   `field(PeriodType; PeriodType)` over a page variable calls, in its OnValidate, a procedure of its ListPart (page 99000888
//   "Work Center Load Lines"): the procedure empties the part's temporary table, takes the new period type and calls
//   CurrPage.Update(false); the part serves its rows from the virtual Date table in OnFindRecord and OnNextRecord. The host's
//   OnAfterGetRecord calls the same procedure. Here the stand-in walker serves one row per period of Length days (a period starts
//   on day 1, 1 + Length, 1 + 2 * Length, ...; Length 0 or 1 is a day per row) over days 1 to LastDayNo (day 1 = 2030-01-01), the
//   first read on StartDayNo. Like the Date table it finds '=' only on the start of a period, '>' the next start and '<' the
//   previous one.
//   Log: U(<who>/<length>):<day of the row the part read last> for the procedure (who: G from the host's OnAfterGetRecord, V from
//   the variable control's OnValidate; the day is the part's Pos, so 10 after the open read, which ends on its step back), F(<which>)=<Y|N>:<day> for OnFindRecord, N(<steps>)=<moved>:<day> for OnNextRecord, R<day> for
//   OnAfterGetRecord. Each step of a test is observed apart: open, set<Length>, the move, and after (the log of OK and the close).
//   Cells: the host run by Page.RunModal(Id, Rec) under a ModalPageHandler (the reported route) and opened by OpenEdit; Length set
//   to 10 on day 30 of 60 (not the start of a period: 21 and 31 are) and on day 31 (a start), back to 1 after 10; Length 2 on day
//   100 of 200 (a window of rows after the new row and more than a window before it), on day 100 of 120 (fewer rows after) and on
//   day 20 of 200 (fewer rows before); Next, Previous and First after the change, from few rows and from full windows; the
//   procedure keeping the rows (no DeleteAll); the host without OnAfterGetRecord.
//   Results, the same on BC 27.5, 28.5 and 29.0: after the OnValidate the part reads the row it stands on (the one its Rec still
//   holds after the DeleteAll), asks OnFindRecord('=>') and reads its rows from the row found as its open read does after its
//   own Find: on with OnNextRecord(1) up to 20 rows or the end of the view, the first row again, back with OnNextRecord(-1) up to
//   20 rows before it (also after fewer rows forward), nothing more (no OnFindRecord('='), the part has no OnAfterGetCurrRecord).
//   It shows the period that starts on or after the day it stood on. Next and Previous then move in the rows read and ask nothing;
//   First moves to the top row read, or steps up from there to day 1 when the step back stopped. OK and Close read the row the
//   part stands on when it read another row last. Keeping the rows, or a host without OnAfterGetRecord, changes nothing. OpenEdit
//   reads the part twice at the open (the second time as after the SetValue: R30;F(=>)=Y:30;...), Page.RunModal once.
//   Not measured: CurrPage.Update(true) and two updates in the OnValidate; a part with OnAfterGetCurrRecord; an editable part or
//   one that allows insert or delete; a linked part (SubPageLink); a host control bound to a field of Rec, and other host page
//   types; the host moving to another row after the change; the part moved before the change; OnFindRecord('=>') that finds no
//   row; Last, a second move or a read of a host control after the change; a host with OnQueryClosePage or OnClosePage.
// BC versions: 27-29

codeunit 69430 "PAG RH Period Walker"
{
    // SingleInstance: the part and the test share the range a test sets with SetDays and the log. The position and the length
    // stay in the part's own variables.
    SingleInstance = true;

    var
        Entries: Text;
        LastDayNo: Integer;
        StartDayNo: Integer;
        KeepRows: Boolean;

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

    procedure SetDays(NewLastDayNo: Integer; NewStartDayNo: Integer)
    begin
        LastDayNo := NewLastDayNo;
        StartDayNo := NewStartDayNo;
        KeepRows := false;
    end;

    // The part's procedure leaves the rows of its temporary table as they are (no DeleteAll) until SetDays runs again.
    procedure SetKeepRows()
    begin
        KeepRows := true;
    end;

    procedure KeepsRows(): Boolean
    begin
        exit(KeepRows);
    end;

    procedure DayNo(Day: Date): Integer
    begin
        if Day = 0D then
            exit(0);
        exit(Day - 20291231D);
    end;

    local procedure DayOf(No: Integer): Date
    begin
        exit(20291231D + No);
    end;

    local procedure Len(Length: Integer): Integer
    begin
        if Length < 1 then
            exit(1);
        exit(Length);
    end;

    local procedure IsStart(No: Integer; Length: Integer): Boolean
    begin
        exit((No >= 1) and (No <= LastDayNo) and ((No - 1) mod Len(Length) = 0));
    end;

    // The start of the period that holds day No.
    local procedure StartOf(No: Integer; Length: Integer): Integer
    begin
        exit(No - ((No - 1) mod Len(Length)));
    end;

    local procedure LastStart(Length: Integer): Integer
    begin
        exit(StartOf(LastDayNo, Length));
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Length: Integer; Which: Text): Boolean
    var
        i: Integer;
        No: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := DayOf(StartDayNo);
        No := DayNo(Pos);
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := IsStart(No, Length);
                    '>':
                        if StartOf(No, Length) + Len(Length) <= LastStart(Length) then begin
                            No := StartOf(No, Length) + Len(Length);
                            Found := true;
                        end;
                    '<':
                        if IsStart(No, Length) and (No > 1) then begin
                            No := No - Len(Length);
                            Found := true;
                        end else
                            if (not IsStart(No, Length)) and (StartOf(No, Length) >= 1) then begin
                                No := StartOf(No, Length);
                                Found := true;
                            end;
                    '-':
                        begin
                            No := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            No := LastStart(Length);
                            Found := true;
                        end;
                end;
        if Found then begin
            Pos := DayOf(No);
            Fill(Row, Pos);
        end;
        Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Length: Integer; Steps: Integer): Integer
    var
        No: Integer;
        Target: Integer;
        Result: Integer;
    begin
        if Row.Day <> Pos then
            Pos := Row.Day;
        No := DayNo(Pos);
        Target := No + Steps * Len(Length);
        if Target < 1 then
            Target := 1;
        if Target > LastStart(Length) then
            Target := LastStart(Length);
        Result := (Target - No) div Len(Length);
        if Result <> 0 then begin
            Pos := DayOf(Target);
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(DayNo(Pos)));
        exit(Result);
    end;

    procedure Read(var Row: Record "LT SF Day Row" temporary; var Pos: Date)
    begin
        Pos := Row.Day;
        Add('R' + Format(DayNo(Row.Day)));
    end;

    procedure LogRefill(Who: Text; Length: Integer; Pos: Date)
    begin
        Add('U(' + Who + '/' + Format(Length) + '):' + Format(DayNo(Pos)));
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

page 69431 "PAG RH Period Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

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
        exit(Walker.Find(Rec, Pos, Length, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Length, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "PAG RH Period Walker";
        Pos: Date;
        Length: Integer;

    procedure SetLength(Who: Text; NewLength: Integer)
    begin
        Walker.LogRefill(Who, NewLength, Pos);
        if not Walker.KeepsRows() then
            Rec.DeleteAll();
        Length := NewLength;
        CurrPage.Update(false);
    end;
}

page 69432 "PAG RH Period Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(Length; Length)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.SetLength('V', Length);
                    end;
                }
            }
            part(Lines; "PAG RH Period Part")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.SetLength('G', Length);
    end;

    var
        Length: Integer;
}

// The host above without OnAfterGetRecord: the part is never refilled before the SetValue.
page 69433 "PAG RH Period Plain Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(Length; Length)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        CurrPage.Lines.Page.SetLength('V', Length);
                    end;
                }
            }
            part(Lines; "PAG RH Period Part")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Length: Integer;
}

codeunit 69434 "PAG RH Refill Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Steps: List of [Text];
        Lengths: List of [Integer];
        Move: Text;

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG RH Period Walker";
    begin
        HostRow.DeleteAll();
        Walker.Take();
        Walker.SetDays(60, 30);
        Clear(Steps);
        Clear(Lengths);
        Move := '';
    end;

    // Seeds the host row A, runs the host with A by Page.RunModal; the handler sets Length to each of Lengths in turn and
    // then makes Move on the part. Returns the log after the run (OK and the close).
    local procedure RunHostModal(HostId: Integer) After: Text
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "PAG RH Period Walker";
    begin
        HostRow.Code := 'A';
        HostRow.Insert();
        Log.Take();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(HostId, HostRow);
        After := Log.Take();
        HostRow.DeleteAll();
    end;

    // A step of the handler: its name, then what the part shows and what it logged.
    local procedure AddStep(Name: Text; Value: Text)
    begin
        Steps.Add(Name);
        Steps.Add(Value);
    end;

    local procedure ObserveSteps()
    var
        i: Integer;
    begin
        for i := 1 to Steps.Count() div 2 do
            Observer.Observe(Steps.Get(2 * i - 1), Steps.Get(2 * i));
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "PAG RH Period Host")
    var
        Log: Codeunit "PAG RH Period Walker";
        Length: Integer;
    begin
        AddStep('open', Host.Lines."Day No.".Value() + '|' + Log.Take());
        foreach Length in Lengths do begin
            Host.Length.SetValue(Length);
            AddStep('set' + Format(Length), Host.Lines."Day No.".Value() + '|' + Log.Take());
        end;
        DoMove(Host);
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainHostHandler(var Host: TestPage "PAG RH Period Plain Host")
    var
        Log: Codeunit "PAG RH Period Walker";
        Length: Integer;
    begin
        AddStep('open', Host.Lines."Day No.".Value() + '|' + Log.Take());
        foreach Length in Lengths do begin
            Host.Length.SetValue(Length);
            AddStep('set' + Format(Length), Host.Lines."Day No.".Value() + '|' + Log.Take());
        end;
        Host.OK().Invoke();
    end;

    local procedure DoMove(var Host: TestPage "PAG RH Period Host")
    var
        Log: Codeunit "PAG RH Period Walker";
        Result: Boolean;
    begin
        case Move of
            '':
                exit;
            'Next':
                Result := Host.Lines.Next();
            'Previous':
                Result := Host.Lines.Previous();
            'First':
                Result := Host.Lines.First();
        end;
        AddStep(Move, Format(Result) + '|' + Host.Lines."Day No.".Value() + '|' + Log.Take());
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenOnDayThirty_PartShowsNextStart()
    var
        After: Text;
    begin
        Initialize();
        Lengths.Add(10);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('after', 'R31;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenOnDayThirtyOne_PartStaysOnStart()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(60, 31);
        Lengths.Add(10);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '31|U(G/0):0;F(=><)=Y:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;N(1)=1:50;R50;R31;N(-1)=-1:30;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;');
        Observer.Expect('set10', '31|U(V/10):11;R31;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('after', 'R31;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenOne_PartShowsDayOfStart()
    var
        After: Text;
    begin
        Initialize();
        Lengths.Add(10);
        Lengths.Add(1);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('set1', '31|U(V/1):1;R31;F(=>)=Y:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;N(1)=1:50;R50;R31;N(-1)=-1:30;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;');
        Observer.Expect('after', 'R31;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenNext()
    var
        After: Text;
    begin
        Initialize();
        Lengths.Add(10);
        Move := 'Next';
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('Next', 'Yes|41|');
        Observer.Expect('after', 'R41;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenPrevious()
    var
        After: Text;
    begin
        Initialize();
        Lengths.Add(10);
        Move := 'Previous';
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('Previous', 'Yes|21|');
        Observer.Expect('after', 'R21;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenFirst()
    var
        After: Text;
    begin
        Initialize();
        Lengths.Add(10);
        Move := 'First';
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('First', 'Yes|1|');
        Observer.Expect('after', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainHostHandler')]
    procedure RunModal_PlainHost_LengthTenOnDayThirty()
    var
        After: Text;
    begin
        Initialize();
        Lengths.Add(10);
        After := RunHostModal(Page::"PAG RH Period Plain Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('after', 'R31;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_RowsKept_LengthTenOnDayThirty()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetKeepRows();
        Lengths.Add(10);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Expect('set10', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('after', 'R31;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTwoOnDayHundredOfTwoHundred_FullWindows()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '100|U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('set2', '101|U(V/2):80;R100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=1:121;R121;N(1)=1:123;R123;N(1)=1:125;R125;N(1)=1:127;R127;N(1)=1:129;R129;N(1)=1:131;R131;N(1)=1:133;R133;N(1)=1:135;R135;N(1)=1:137;R137;N(1)=1:139;R139;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('after', 'R101;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTwoOnDayHundredOf120_FewRowsAfterFullWindowBefore()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(120, 100);
        Lengths.Add(2);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '100|U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('set2', '101|U(V/2):80;R100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=0:119;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('after', 'R101;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTwoOnDayTwentyOf200_FullWindowAfterFewRowsBefore()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(200, 20);
        Lengths.Add(2);
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '20|U(G/0):0;F(=><)=Y:20;R20;N(1)=1:21;R21;N(1)=1:22;R22;N(1)=1:23;R23;N(1)=1:24;R24;N(1)=1:25;R25;N(1)=1:26;R26;N(1)=1:27;R27;N(1)=1:28;R28;N(1)=1:29;R29;N(1)=1:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('set2', '21|U(V/2):1;R20;F(=>)=Y:21;R21;N(1)=1:23;R23;N(1)=1:25;R25;N(1)=1:27;R27;N(1)=1:29;R29;N(1)=1:31;R31;N(1)=1:33;R33;N(1)=1:35;R35;N(1)=1:37;R37;N(1)=1:39;R39;N(1)=1:41;R41;N(1)=1:43;R43;N(1)=1:45;R45;N(1)=1:47;R47;N(1)=1:49;R49;N(1)=1:51;R51;N(1)=1:53;R53;N(1)=1:55;R55;N(1)=1:57;R57;N(1)=1:59;R59;R21;N(-1)=-1:19;R19;N(-1)=-1:17;R17;N(-1)=-1:15;R15;N(-1)=-1:13;R13;N(-1)=-1:11;R11;N(-1)=-1:9;R9;N(-1)=-1:7;R7;N(-1)=-1:5;R5;N(-1)=-1:3;R3;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('after', 'R21;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_FullWindows_ThenNext()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Move := 'Next';
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '100|U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('set2', '101|U(V/2):80;R100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=1:121;R121;N(1)=1:123;R123;N(1)=1:125;R125;N(1)=1:127;R127;N(1)=1:129;R129;N(1)=1:131;R131;N(1)=1:133;R133;N(1)=1:135;R135;N(1)=1:137;R137;N(1)=1:139;R139;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('Next', 'Yes|103|');
        Observer.Expect('after', 'R103;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_FullWindows_ThenPrevious()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Move := 'Previous';
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '100|U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('set2', '101|U(V/2):80;R100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=1:121;R121;N(1)=1:123;R123;N(1)=1:125;R125;N(1)=1:127;R127;N(1)=1:129;R129;N(1)=1:131;R131;N(1)=1:133;R133;N(1)=1:135;R135;N(1)=1:137;R137;N(1)=1:139;R139;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('Previous', 'Yes|99|');
        Observer.Expect('after', 'R99;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_FullWindows_ThenFirst()
    var
        Walker: Codeunit "PAG RH Period Walker";
        After: Text;
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Move := 'First';
        After := RunHostModal(Page::"PAG RH Period Host");
        ObserveSteps();
        Observer.Observe('after', After);
        Observer.Expect('open', '100|U(G/0):0;F(=><)=Y:100;R100;N(1)=1:101;R101;N(1)=1:102;R102;N(1)=1:103;R103;N(1)=1:104;R104;N(1)=1:105;R105;N(1)=1:106;R106;N(1)=1:107;R107;N(1)=1:108;R108;N(1)=1:109;R109;N(1)=1:110;R110;N(1)=1:111;R111;N(1)=1:112;R112;N(1)=1:113;R113;N(1)=1:114;R114;N(1)=1:115;R115;N(1)=1:116;R116;N(1)=1:117;R117;N(1)=1:118;R118;N(1)=1:119;R119;R100;N(-1)=-1:99;R99;N(-1)=-1:98;R98;N(-1)=-1:97;R97;N(-1)=-1:96;R96;N(-1)=-1:95;R95;N(-1)=-1:94;R94;N(-1)=-1:93;R93;N(-1)=-1:92;R92;N(-1)=-1:91;R91;N(-1)=-1:90;R90;N(-1)=-1:89;R89;N(-1)=-1:88;R88;N(-1)=-1:87;R87;N(-1)=-1:86;R86;N(-1)=-1:85;R85;N(-1)=-1:84;R84;N(-1)=-1:83;R83;N(-1)=-1:82;R82;N(-1)=-1:81;R81;N(-1)=-1:80;R80;');
        Observer.Expect('set2', '101|U(V/2):80;R100;F(=>)=Y:101;R101;N(1)=1:103;R103;N(1)=1:105;R105;N(1)=1:107;R107;N(1)=1:109;R109;N(1)=1:111;R111;N(1)=1:113;R113;N(1)=1:115;R115;N(1)=1:117;R117;N(1)=1:119;R119;N(1)=1:121;R121;N(1)=1:123;R123;N(1)=1:125;R125;N(1)=1:127;R127;N(1)=1:129;R129;N(1)=1:131;R131;N(1)=1:133;R133;N(1)=1:135;R135;N(1)=1:137;R137;N(1)=1:139;R139;R101;N(-1)=-1:99;R99;N(-1)=-1:97;R97;N(-1)=-1:95;R95;N(-1)=-1:93;R93;N(-1)=-1:91;R91;N(-1)=-1:89;R89;N(-1)=-1:87;R87;N(-1)=-1:85;R85;N(-1)=-1:83;R83;N(-1)=-1:81;R81;N(-1)=-1:79;R79;N(-1)=-1:77;R77;N(-1)=-1:75;R75;N(-1)=-1:73;R73;N(-1)=-1:71;R71;N(-1)=-1:69;R69;N(-1)=-1:67;R67;N(-1)=-1:65;R65;N(-1)=-1:63;R63;N(-1)=-1:61;R61;');
        Observer.Expect('First', 'Yes|1|R101;R61;N(-1)=-1:59;R59;N(-1)=-1:57;R57;N(-1)=-1:55;R55;N(-1)=-1:53;R53;N(-1)=-1:51;R51;N(-1)=-1:49;R49;N(-1)=-1:47;R47;N(-1)=-1:45;R45;N(-1)=-1:43;R43;N(-1)=-1:41;R41;N(-1)=-1:39;R39;N(-1)=-1:37;R37;N(-1)=-1:35;R35;N(-1)=-1:33;R33;N(-1)=-1:31;R31;N(-1)=-1:29;R29;N(-1)=-1:27;R27;N(-1)=-1:25;R25;N(-1)=-1:23;R23;N(-1)=-1:21;R21;N(-1)=-1:19;R19;N(-1)=-1:17;R17;N(-1)=-1:15;R15;N(-1)=-1:13;R13;N(-1)=-1:11;R11;N(-1)=-1:9;R9;N(-1)=-1:7;R7;N(-1)=-1:5;R5;N(-1)=-1:3;R3;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('after', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Open_PartReadsTwice()
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "PAG RH Period Walker";
        Host: TestPage "PAG RH Period Host";
    begin
        Initialize();
        HostRow.Code := 'A';
        HostRow.Insert();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Log.Take());
        Host.Close();
        HostRow.DeleteAll();
        Observer.Expect('open', '30|U(G/0):0;F(=><)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;R30;F(=>)=Y:30;R30;N(1)=1:31;R31;N(1)=1:32;R32;N(1)=1:33;R33;N(1)=1:34;R34;N(1)=1:35;R35;N(1)=1:36;R36;N(1)=1:37;R37;N(1)=1:38;R38;N(1)=1:39;R39;N(1)=1:40;R40;N(1)=1:41;R41;N(1)=1:42;R42;N(1)=1:43;R43;N(1)=1:44;R44;N(1)=1:45;R45;N(1)=1:46;R46;N(1)=1:47;R47;N(1)=1:48;R48;N(1)=1:49;R49;R30;N(-1)=-1:29;R29;N(-1)=-1:28;R28;N(-1)=-1:27;R27;N(-1)=-1:26;R26;N(-1)=-1:25;R25;N(-1)=-1:24;R24;N(-1)=-1:23;R23;N(-1)=-1:22;R22;N(-1)=-1:21;R21;N(-1)=-1:20;R20;N(-1)=-1:19;R19;N(-1)=-1:18;R18;N(-1)=-1:17;R17;N(-1)=-1:16;R16;N(-1)=-1:15;R15;N(-1)=-1:14;R14;N(-1)=-1:13;R13;N(-1)=-1:12;R12;N(-1)=-1:11;R11;N(-1)=-1:10;R10;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_LengthTenOnDayThirty_PartShowsNextStart()
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "PAG RH Period Walker";
        Host: TestPage "PAG RH Period Host";
    begin
        Initialize();
        HostRow.Code := 'A';
        HostRow.Insert();
        Host.OpenEdit();
        Log.Take();
        Host.Length.SetValue(10);
        Observer.Observe('set', Host.Lines."Day No.".Value() + '|' + Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        HostRow.DeleteAll();
        Observer.Expect('set', '31|U(V/10):10;R30;F(=>)=Y:31;R31;N(1)=1:41;R41;N(1)=1:51;R51;N(1)=0:51;R31;N(-1)=-1:21;R21;N(-1)=-1:11;R11;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;
}
