// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69902 (walker and log), pages 69903 to 69908, test codeunit 69909
//   (corpus PR 2038 changed PnF06FindListMoves.al and kept both tables as they are; a change to them changes this file's cells)
// local object: the part's trigger shape (OnFindRecord, OnNextRecord and OnAfterGetRecord over a temporary table, a procedure
//   that empties it and calls CurrPage.Update) and the host trigger that calls that procedure are what the tests measure.
// Probe (al-runner issue 10489): corpus PR 2007 (datatypes/page/runmodal/PartRefillFromHostVariable.al OpenEdit_Open_PartReadsTwice) showed
//   that when the OnAfterGetRecord of a ListPlus host calls a procedure of its ListPart that ends with CurrPage.Update(false),
//   TestPage.OpenEdit reads the part twice: the open read, then the row it stands on, OnFindRecord('=>') and the same window
//   again. Page.RunModal(Id, Rec) and a host with OnAfterGetCurrRecord read it once. This file measures the shapes next to that
//   cell. The walker serves one row per day over days 1 to 60 (day 1 = 2030-01-01), the first read on day 30.
//   Log: U(<who>) for the part's procedure (G from the host's OnAfterGetRecord, O from the host's OnOpenPage), F(<which>)=<Y|N>:<day>
//   for OnFindRecord, N(<steps>)=<moved>:<day> for OnNextRecord, R<day> for OnAfterGetRecord, P<day> for the plain part's
//   OnAfterGetRecord. Each step of a test is observed apart: what the part shows and the log.
//   Cells: OpenEdit and OpenView of the ListPlus host, then Close; the procedure with no Update, with Update(true), with two
//   Update(false), and keeping its rows; a Card host by OpenEdit and OpenView; the procedure called from the host's OnOpenPage
//   instead of OnAfterGetRecord; a plain part (rows from its OnOpenPage, no OnFindRecord) by OpenEdit and OpenView; after
//   OpenEdit the part's Next, Previous, First and Last; two host rows and the host's Next.
//   Then (al-runner PR 10509, review round 2 of its third pass) the part's Next, Next twice, Previous, First and Last after the
//   second read, then Close, on OpenView, with Update(true), with two Update(false) and on the Card host by OpenEdit and
//   OpenView; and the host's Next over two host rows after the test changed what the procedure asks (Update(true), two
//   Update(false), no Update, rows kept). Their logs write each whole window of 40 rows from day d as W<d>;.
//   On BC 27.5, 28.5 and 29.0 the part's moves read at the Close as on the other cells (Next, Next twice and Previous the row
//   they landed on; First and Last nothing), and each host Next whose procedure asks Update refills the part as one
//   Update(false) does. With no Update asked, BC 29.0 still refills the part on the host's Next and BC 27.5 and 28.5 do not
//   (#if BC29PLUS); all close with R30;.
//   Then (al-runner PR 10509, review round 3 of its third pass) on the same five cells the part's Next 18 to 21 times and
//   Previous 19 to 22 times, then Close: the last rows its window holds and the first moves past them. On BC 27.5, 28.5 and
//   29.0 alike, on each cell, the part's Next 18 times lands on day 48 and reads nothing; the 19th, onto the last row the
//   window holds, reads days 48 and 49 and on to day 60 and past it (R48;R49;N(1)=1:50;...;N(1)=0:60;), and the 20th and
//   21st land on days 50 and 51 reading nothing. Previous 19 and 20 times land on days 11 and 10 reading nothing; the 21st,
//   on the top row the window holds, steps up to day 1 (N(-1)=-1:9;R9;...;N(-1)=0:1;), answers No and stays on day 10, and a
//   22nd lands on day 9. Close reads the row the part stands on (R48; to R51;, R11;, R10;, R9;), nothing after Previous 20
//   times, whose own read ended on day 10.
// Result (BC 27.5, 28.5 and 29.0 alike): the part reads twice (the open read, then R30;F(=>)=Y:30; and the same window again) on
//   OpenEdit and OpenView, on the ListPlus and the Card host, with Update(true), with two Update(false), with its rows kept, and
//   with two host rows; once when the procedure asks no Update or when the host's OnOpenPage calls it. Close then reads the row
//   the part stands on (R30;; R31; after Next, R29; after Previous, nothing after First or Last); Next and Previous read
//   nothing; the host's Next refills the part (U(G);R30;F(=>)=Y:30; and its window). The plain part reads again as it opened,
//   from its first row (U(G);P1;...;P20;P1; twice), and Close reads nothing.
// BC versions: 27-29

codeunit 69902 "PAG OR Walker"
{
    // SingleInstance: the parts and the test share the log and the settings a test makes. The position stays in the part's
    // own variable.
    SingleInstance = true;

    var
        Entries: Text;
        Updates: Integer;
        Saves: Boolean;
        KeepRows: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    // The part's procedure calls CurrPage.Update(NewSaves) NewUpdates times and empties its rows unless NewKeepRows.
    procedure SetAsk(NewUpdates: Integer; NewSaves: Boolean; NewKeepRows: Boolean)
    begin
        Updates := NewUpdates;
        Saves := NewSaves;
        KeepRows := NewKeepRows;
    end;

    procedure AskedUpdates(): Integer
    begin
        exit(Updates);
    end;

    procedure AskedSaves(): Boolean
    begin
        exit(Saves);
    end;

    procedure KeepsRows(): Boolean
    begin
        exit(KeepRows);
    end;

    procedure DayNo(Day: Date): Integer
    begin
        exit(Day - DMY2Date(1, 1, 2030) + 1);
    end;

    procedure DayOf(No: Integer): Date
    begin
        exit(DMY2Date(1, 1, 2030) + No - 1);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        No: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := DayOf(30);
        No := DayNo(Pos);
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (No >= 1) and (No <= 60);
                    '>':
                        if No < 60 then begin
                            No += 1;
                            Found := true;
                        end;
                    '<':
                        if No > 1 then begin
                            No -= 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            No := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            No := 60;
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

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        No: Integer;
        Target: Integer;
    begin
        Pos := Row.Day;
        No := DayNo(Pos);
        Target := No + Steps;
        if Target < 1 then
            Target := 1;
        if Target > 60 then
            Target := 60;
        if Target <> No then begin
            Pos := DayOf(Target);
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Target - No) + ':' + Format(DayNo(Pos)));
        exit(Target - No);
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

// The part that serves its rows from OnFindRecord and OnNextRecord; Ask is the procedure its host calls.
page 69903 "PAG OR Find Part"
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
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OR Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    var
        i: Integer;
    begin
        Walker.Add('U(' + Who + ')');
        if not Walker.KeepsRows() then
            Rec.DeleteAll();
        for i := 1 to Walker.AskedUpdates() do
            CurrPage.Update(Walker.AskedSaves());
    end;
}

// A plain part over the same temporary table: OnOpenPage inserts days 1 to 60, no OnFindRecord or OnNextRecord.
page 69904 "PAG OR Plain Part"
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

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to 60 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Rec."Day No."));
    end;

    var
        Walker: Codeunit "PAG OR Walker";

    procedure Ask(Who: Text)
    var
        i: Integer;
    begin
        Walker.Add('U(' + Who + ')');
        for i := 1 to Walker.AskedUpdates() do
            CurrPage.Update(Walker.AskedSaves());
    end;
}

// The ListPlus host: its OnAfterGetRecord calls the part's procedure.
page 69905 "PAG OR Host"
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
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OR Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// The same on a Card host.
page 69906 "PAG OR Card Host"
{
    PageType = Card;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OR Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// The ListPlus host that calls the part's procedure from its OnOpenPage, without OnAfterGetRecord.
page 69907 "PAG OR Open Host"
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
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OR Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.Ask('O');
    end;
}

// The ListPlus host of the plain part: its OnAfterGetRecord calls the plain part's procedure.
page 69908 "PAG OR Plain Host"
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
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG OR Plain Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 69909 "PAG OR Open Read Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // One host row A (and B when TwoRows); the part's procedure asks one Update(false) and empties its rows.
    local procedure Initialize(TwoRows: Boolean)
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OR Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        if TwoRows then begin
            HostRow.Code := 'B';
            HostRow.Insert();
        end;
        Walker.SetAsk(1, false, false);
        Walker.Take();
    end;

    // The part's Next onto the last row its window holds (day 49) after the second read: it reads days 48 and 49, then on to
    // day 60 and past it.
    local procedure ReadOnToDaySixty() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R48;R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    // The part's Previous on the top row its window holds (day 10) after the second read: each step up to day 1 (Next(-1)).
    local procedure StepUpPastDayTen() Result: Text
    var
        Day: Integer;
    begin
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    // The window the part reads from day 30: day 30, forward to day 49, day 30 again, back to day 10.
    local procedure WindowFromDay30() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;';
        for Day := 31 to 49 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'R30;';
        for Day := 29 downto 10 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
    end;

    // The plain part's read: days 1 to 20, then day 1 again.
    local procedure PlainRead() Result: Text
    var
        Day: Integer;
    begin
        for Day := 1 to 20 do
            Result += 'P' + Format(Day) + ';';
        Result += 'P1;';
    end;

    // Initialize deletes the host rows too; this keeps the table empty for the other files that use it.
    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    // The window the part reads from day Day: day Day, forward 19 days, day Day again, back 20 days.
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

    // The log with each whole window from days 21 to 40 written W<day>; (two whole windows do not fit one observation).
    local procedure MovesSqueeze(Log: Text) Result: Text
    var
        Day: Integer;
    begin
        Result := Log;
        for Day := 21 to 40 do
            Result := Result.Replace(MovesWindow(Day), 'W' + Format(Day) + ';');
    end;

    // The part's First after the second read: its read of day 30, then of day 10, and each step up to day 1 (Next(-1)).
    local procedure MovesStepUp() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R10;';
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    // The part's Last after the second read: its read of day 30, then of day 49, and each step down to day 60 (Next(1)).
    local procedure MovesStepDown() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    [Test]
    procedure OpenEdit_Open_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Open_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoUpdate_PartReadsOnce()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
    begin
        Initialize(false);
        Walker.SetAsk(0, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_UpdateTrue_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_TwoUpdates_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_RowsKept_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
    begin
        Initialize(false);
        Walker.SetAsk(1, false, true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_CardHost_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_PartReadsTwice()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_AskFromOnOpenPage_PartReadsOnce()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Open Host";
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(O);F(=><)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlainPart_ReadsAgainFromFirstRow()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Plain Host";
    begin
        Initialize(false);
        Walker.SetAsk(1, false, true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|U(G);' + PlainRead() + PlainRead());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_PlainPart_ReadsAgainFromFirstRow()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Plain Host";
    begin
        Initialize(false);
        Walker.SetAsk(1, false, true);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '1|U(G);' + PlainRead() + PlainRead());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PartNext_ReadsNothing()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PartPrevious_ReadsNothing()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PartFirst_ReadsBackToDayOne()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('First', 'Yes|1|R30;R10;N(-1)=-1:9;R9;N(-1)=-1:8;R8;N(-1)=-1:7;R7;N(-1)=-1:6;R6;N(-1)=-1:5;R5;N(-1)=-1:4;R4;N(-1)=-1:3;R3;N(-1)=-1:2;R2;N(-1)=-1:1;R1;N(-1)=0:1;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PartLast_ReadsOnToDaySixty()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('Last', 'Yes|60|R30;R49;N(1)=1:50;R50;N(1)=1:51;R51;N(1)=1:52;R52;N(1)=1:53;R53;N(1)=1:54;R54;N(1)=1:55;R55;N(1)=1:56;R56;N(1)=1:57;R57;N(1)=1:58;R58;N(1)=1:59;R59;N(1)=1:60;R60;N(1)=0:60;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_TwoHostRows_HostNextRefillsThePart()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Moved := Host.Next();
        Observer.Observe('hostnext', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('hostnext', 'Yes|B|30|U(G);R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;


    // After the second read on the ListPlus host by OpenView: the part's Next, then Close.
    [Test]
    procedure OpenView_ListPlus_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Next then Next, then Close.
    [Test]
    procedure OpenView_ListPlus_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Previous, then Close.
    [Test]
    procedure OpenView_ListPlus_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's First, then Close.
    [Test]
    procedure OpenView_ListPlus_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Last, then Close.
    [Test]
    procedure OpenView_ListPlus_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Next, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Next then Next, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Previous, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's First, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Last, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Next, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Next then Next, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Previous, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's First, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Last, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Next, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Next then Next, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's First, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Last, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Next, then Close.
    [Test]
    procedure OpenView_CardHost_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Next then Next, then Close.
    [Test]
    procedure OpenView_CardHost_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Previous, then Close.
    [Test]
    procedure OpenView_CardHost_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's First, then Close.
    [Test]
    procedure OpenView_CardHost_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Last, then Close.
    [Test]
    procedure OpenView_CardHost_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Moved: Boolean;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Two host rows by OpenEdit: after the open the procedure asks Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_TwoHostRows_HostNextAsksUpdateTrue()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Moved := Host.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows by OpenEdit: after the open the procedure asks two Update(false); the host's Next, then Close.
    [Test]
    procedure OpenEdit_TwoHostRows_HostNextAsksTwoUpdates()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Moved := Host.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows by OpenEdit: after the open the procedure asks no Update; the host's Next, then Close.
    [Test]
    procedure OpenEdit_TwoHostRows_HostNextAsksNoUpdate()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Moved := Host.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows by OpenEdit: after the open the procedure asks one Update(false) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_TwoHostRows_HostNextKeepsRows()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Moved: Boolean;
    begin
        Initialize(true);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Walker.SetAsk(1, false, true);
        Moved := Host.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;


    // After the second read on the ListPlus host by OpenView: the part's Next 18 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Next 19 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Next 20 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Next 21 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Previous 19 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Previous 20 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Previous 21 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenView: the part's Previous 22 times, then Close.
    [Test]
    procedure OpenView_ListPlus_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking Update(true): the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_UpdateTrue_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(1, true, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit, the procedure asking two Update(false): the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_TwoUpdates_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Walker.SetAsk(2, false, false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenEdit: the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_CardHost_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Next 18 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Next 19 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Next 20 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Next 21 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Previous 19 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Previous 20 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Previous 21 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the Card host by OpenView: the part's Previous 22 times, then Close.
    [Test]
    procedure OpenView_CardHost_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OR Walker";
        Host: TestPage "PAG OR Card Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(false);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

}
