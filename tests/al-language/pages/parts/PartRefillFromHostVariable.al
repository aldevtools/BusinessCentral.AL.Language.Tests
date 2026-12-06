// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the log "LT PnF FL Log" (73869) and the tables
//   "LT SF Day Row" (89310, temporary) and "LT SF Day Host" (89311); own codeunit 69430, pages 69431 to 69433, test codeunit 69434
// local object: the trigger shape of the part (OnFindRecord, OnNextRecord, OnAfterGetRecord over a temporary table, a procedure that
//   empties it and calls CurrPage.Update(false)) and the host's variable control whose OnValidate calls that procedure are what the
//   tests measure.
// Probe (al-runner issue 10401): page 99000887 "Work Center Load" of Base Application is a ListPlus host whose control
//   `field(PeriodType; PeriodType)` over a page variable calls, in its OnValidate, a procedure of its ListPart (page 99000888
//   "Work Center Load Lines"): the procedure empties the part's temporary table, takes the new period type and calls
//   CurrPage.Update(false); the part serves its rows from the virtual Date table in OnFindRecord and OnNextRecord. The host's
//   OnAfterGetRecord calls the same procedure. Here the stand-in walker serves one row per period of Length days (a period starts
//   on day 1, 1 + Length, 1 + 2 * Length, ...; Length 1 is a day per row) over days 1 to LastDayNo (day 1 = 2030-01-01), the first
//   read on StartDayNo. Like the Date table it finds '=' only on the start of a period, '>' the next start and '<' the previous one.
//   Log: U(<who>/<length>):<day the part stood on> for the procedure (who: G from the host's OnAfterGetRecord, V from the variable
//   control's OnValidate), F(<which>)=<Y|N>:<day> for OnFindRecord, N(<steps>)=<moved>:<day> for OnNextRecord, R<day> for
//   OnAfterGetRecord.
//   Cells: the host run by Page.RunModal(Id, Rec) under a ModalPageHandler (the reported route) and opened by OpenEdit; Length set
//   from 1 to 10 on day 30 of 60 (not the start of a period: 21 and 31 are), on day 31 (a start), from 1 to 2 on day 100 of 200 (a
//   window of rows after the new row and more than a window before it), back to 1 after 10; Next, Previous and First after the
//   change; the host without OnAfterGetRecord; what OK reads after the change.
// BC versions: 27-29

codeunit 69430 "PAG RH Period Walker"
{
    // SingleInstance: the part and the test share the range a test sets with SetDays. The position and the length stay in the
    // part's own variables.
    SingleInstance = true;

    var
        Log: Codeunit "LT PnF FL Log";
        LastDayNo: Integer;
        StartDayNo: Integer;
        KeepRows: Boolean;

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
        Log.Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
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
        Log.Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(DayNo(Pos)));
        exit(Result);
    end;

    procedure Read(var Row: Record "LT SF Day Row" temporary; var Pos: Date)
    begin
        Pos := Row.Day;
        Log.Add('R' + Format(DayNo(Row.Day)));
    end;

    procedure LogRefill(Who: Text; Length: Integer; Pos: Date)
    begin
        Log.Add('U(' + Who + '/' + Format(Length) + '):' + Format(DayNo(Pos)));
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
        Seen: Text;
        Lengths: List of [Integer];
        Move: Text;

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "LT PnF FL Log";
        Walker: Codeunit "PAG RH Period Walker";
    begin
        HostRow.DeleteAll();
        Log.Take();
        Walker.SetDays(60, 30);
        Seen := '';
        Clear(Lengths);
        Move := '';
    end;

    // Seeds the host rows A and B, runs the host with A by Page.RunModal; the handler sets Length to each of Lengths in turn and
    // then makes Move on the part. Returns the log after the run.
    local procedure RunHostModal(HostId: Integer) After: Text
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "LT PnF FL Log";
    begin
        HostRow.Code := 'A';
        HostRow.Insert();
        HostRow.Code := 'B';
        HostRow.Insert();
        Log.Take();
        HostRow.SetRange(Code, 'A');
        Page.RunModal(HostId, HostRow);
        After := Log.Take();
        HostRow.Reset();
        HostRow.DeleteAll();
    end;

    [ModalPageHandler]
    procedure HostHandler(var Host: TestPage "PAG RH Period Host")
    var
        Log: Codeunit "LT PnF FL Log";
        Length: Integer;
    begin
        Seen := 'open:' + Host.Lines."Day No.".Value() + '|' + Log.Take();
        foreach Length in Lengths do begin
            Host.Length.SetValue(Length);
            Seen += ' set' + Format(Length) + ':' + Host.Lines."Day No.".Value() + '|' + Log.Take();
        end;
        DoMove(Host.Lines."Day No.".Value(), Host);
        Host.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainHostHandler(var Host: TestPage "PAG RH Period Plain Host")
    var
        Log: Codeunit "LT PnF FL Log";
        Length: Integer;
    begin
        Seen := 'open:' + Host.Lines."Day No.".Value() + '|' + Log.Take();
        foreach Length in Lengths do begin
            Host.Length.SetValue(Length);
            Seen += ' set' + Format(Length) + ':' + Host.Lines."Day No.".Value() + '|' + Log.Take();
        end;
        Host.OK().Invoke();
    end;

    local procedure DoMove(Shown: Text; var Host: TestPage "PAG RH Period Host")
    var
        Log: Codeunit "LT PnF FL Log";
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
        Seen += ' ' + Move + ':' + Format(Result) + '|' + Host.Lines."Day No.".Value() + '|' + Log.Take();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenOnDayThirty_PartShowsNextStart()
    begin
        Initialize();
        Lengths.Add(10);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenOnDayThirtyOne_PartStaysOnStart()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(60, 31);
        Lengths.Add(10);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTwoOnDayHundredOfTwoHundred_FullWindows()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_LengthTwoOnDayHundredOfTwoHundred_FullWindows_More1()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenOne_PartShowsDayOfStart()
    begin
        Initialize();
        Lengths.Add(10);
        Lengths.Add(1);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenNext()
    begin
        Initialize();
        Lengths.Add(10);
        Move := 'Next';
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenPrevious()
    begin
        Initialize();
        Lengths.Add(10);
        Move := 'Previous';
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTenThenFirst()
    begin
        Initialize();
        Lengths.Add(10);
        Move := 'First';
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PlainHostHandler')]
    procedure RunModal_PlainHost_LengthTenOnDayThirty()
    begin
        Initialize();
        Lengths.Add(10);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Plain Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_Open_PartReadsTwice()
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "LT PnF FL Log";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_LengthTenOnDayThirty_PartShowsNextStart()
    var
        HostRow: Record "LT SF Day Host";
        Log: Codeunit "LT PnF FL Log";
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTwoOnDayHundredOf120_FewRowsAfterFullWindowBefore()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(120, 100);
        Lengths.Add(2);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_LengthTwoOnDayHundredOf120_FewRowsAfterFullWindowBefore_More1()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_LengthTwoOnDayTwentyOf200_FullWindowAfterFewRowsBefore()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(200, 20);
        Lengths.Add(2);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_LengthTwoOnDayTwentyOf200_FullWindowAfterFewRowsBefore_More1()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_FullWindows_ThenNext()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Move := 'Next';
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_FullWindows_ThenNext_More1()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_FullWindows_ThenPrevious()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Move := 'Previous';
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_FullWindows_ThenPrevious_More1()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_FullWindows_ThenFirst()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetDays(200, 100);
        Lengths.Add(2);
        Move := 'First';
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;

    [Test]
    procedure RunModal_FullWindows_ThenFirst_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure RunModal_FullWindows_ThenFirst_More2()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure RunModal_RowsKept_LengthTenOnDayThirty()
    var
        Walker: Codeunit "PAG RH Period Walker";
    begin
        Initialize();
        Walker.SetKeepRows();
        Lengths.Add(10);
        Observer.Observe('after', RunHostModal(Page::"PAG RH Period Host"));
        Observer.Observe('seen', Seen);
        Observer.Finish();
    end;
}
