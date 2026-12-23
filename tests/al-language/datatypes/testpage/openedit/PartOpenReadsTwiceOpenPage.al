// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69924 (the walker and log of datatypes/testpage/openedit/PartOpenReadsTwiceShapes.al, copied) and
//   page 69925 (that file's find part), pages 69910 to 69919 and 69923, codeunit 69921 (a once-flag for the host's own
//   Update), test codeunit 69922
// local object: the part's OnOpenPage (where it leaves Rec) and the host's own CurrPage.Update are what the tests measure.
// Probe (al-runner issue 10489, review of runner PR 10509): PartOpenReadsTwiceShapes.al showed that when the OnAfterGetRecord of
//   a ListPlus or Card host calls a procedure of its ListPart that asks CurrPage.Update, the part reads twice at the open. Its
//   find part has no OnOpenPage, and its host asks no Update of its own. This file measures the shapes next to those:
//   - a find part (OnFindRecord, OnNextRecord) whose OnOpenPage fills days 28 to 32 and ends with FindFirst (Rec on day 28),
//     on a Card host by OpenView and a ListPlus host by OpenEdit; the same part ending with Get on day 29, on a Card host by
//     OpenView; a find part with an empty OnOpenPage on a ListPlus host by OpenEdit;
//   - a plain part (no OnFindRecord) whose OnOpenPage fills days 1 to 30 and ends with Get on day 2, on a ListPlus host;
//   - a ListPlus host whose OnAfterGetRecord asks its own CurrPage.Update(false) after the part's procedure, and one that asks
//     it before (once per test).
//   Log as in PartOpenReadsTwiceShapes.al, plus O<day> where the part's OnOpenPage left Rec, H when the host's
//   OnAfterGetRecord runs and HU when it asks its own Update. Each test opens the host once and closes it (a warm open), then
//   observes the part's row and the log of the second open, then the log of Close.
// Then (al-runner PR 10509, review round 2 of its third pass) the part's Next, Next twice, Previous, First and Last after the
//   second read, then Close, on the empty-OnOpenPage part and on both hosts that ask their own Update; their logs write each
//   whole window of 40 rows from day d as W<d>;. BC 27.5, 28.5 and 29.0 give the same: after Next,
//   Next twice and Previous the Close reads the row the part landed on; after First and Last, whose own reads end on that row,
//   it reads nothing.
// Then (al-runner PR 10509, review round 3 of its third pass) on the same three cells the part's Next 18 to 21 times and
//   Previous 19 to 22 times, then Close: the last rows its window holds and the first moves past them. On BC 27.5, 28.5 and
//   29.0 alike, on each cell, the part's Next 18 times lands on day 48 and reads nothing; the 19th, onto the last row the
//   window holds, reads days 48 and 49 and on to day 60 and past it (R48;R49;N(1)=1:50;...;N(1)=0:60;), and the 20th and
//   21st land on days 50 and 51 reading nothing. Previous 19 and 20 times land on days 11 and 10 reading nothing; the 21st,
//   on the top row the window holds, steps up to day 1 (N(-1)=-1:9;R9;...;N(-1)=0:1;), answers No and stays on day 10, and a
//   22nd lands on day 9. Close reads the row the part stands on (R48; to R51;, R11;, R10;, R9;), nothing after Previous 20
//   times, whose own read ended on day 10.
// Result (BC 27.5, 28.5 and 29.0 alike): each find part reads twice whatever its OnOpenPage left (the open read on day 30,
//   then R30;F(=>)=Y:30; and the same window again), as the find part without OnOpenPage does. The open read finds with '=>'
//   after FindFirst or Get, with '=><' after the empty OnOpenPage. Close reads R30;. The plain part reads again as it opened,
//   from the row its OnOpenPage got (U(G);P2;...;P21;P2;P1;, then P2; and the same again), and Close reads P2;. With the
//   host's own Update, after or before the part's procedure, the part reads once, then re-reads its row
//   (R30;F(=)=Y:30;R30;), the host's OnAfterGetRecord runs again (H;U(G);, without its own Update), and the part reads a
//   second time with '=>'.
// BC versions: 27-29

// The walker and log of PartOpenReadsTwiceShapes.al, a copy of this file's own (a SingleInstance codeunit serves one test codeunit).
codeunit 69924 "PAG OP Walker"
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

// PartOpenReadsTwiceShapes.al's find part on this file's walker.
page 69925 "PAG OP Find Part"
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
        Walker: Codeunit "PAG OP Walker";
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

// Once per test: the host's own CurrPage.Update runs only the first time its OnAfterGetRecord asks, so a host read it causes
// does not ask again.
codeunit 69921 "PAG OP Once"
{
    SingleInstance = true;

    var
        Asked: Boolean;

    procedure Reset()
    begin
        Asked := false;
    end;

    procedure First(): Boolean
    begin
        if Asked then
            exit(false);
        Asked := true;
        exit(true);
    end;
}

// A find part whose OnOpenPage fills days 28 to 32 and ends with FindFirst: Rec on day 28.
page 69910 "PAG OP First Part"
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
        for No := 28 to 32 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.FindFirst();
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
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
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OP Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// The same part, its OnOpenPage ending with Get on day 29.
page 69911 "PAG OP Get Part"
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
        for No := 28 to 32 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(29));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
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
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OP Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// A find part with an empty OnOpenPage.
page 69912 "PAG OP Empty Part"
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
    begin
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
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OP Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

// A plain part: OnOpenPage fills days 1 to 30 and ends with Get on day 2; no OnFindRecord or OnNextRecord.
page 69913 "PAG OP Plain Get Part"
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
        for No := 1 to 30 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(2));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('P' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG OP Walker";

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        CurrPage.Update(false);
    end;
}

// Card host of the FindFirst part.
page 69914 "PAG OP First Card Host"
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
            part(Lines; "PAG OP First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// Card host of the Get part.
page 69915 "PAG OP Get Card Host"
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
            part(Lines; "PAG OP Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// ListPlus host of the FindFirst part.
page 69916 "PAG OP First Host"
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
            part(Lines; "PAG OP First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// ListPlus host of the empty-OnOpenPage part.
page 69917 "PAG OP Empty Host"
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
            part(Lines; "PAG OP Empty Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// ListPlus host of the plain Get part.
page 69918 "PAG OP Plain Get Host"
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
            part(Lines; "PAG OP Plain Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// A ListPlus host of PartOpenReadsTwiceShapes.al's find part that asks its own Update after the part's procedure.
page 69919 "PAG OP Own After Host"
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
            part(Lines; "PAG OP Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Walker.Add('H');
        CurrPage.Lines.Page.Ask('G');
        if Once.First() then begin
            Walker.Add('HU');
            CurrPage.Update(false);
        end;
    end;

    var
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
}

// The same host asking its own Update before the part's procedure.
page 69923 "PAG OP Own Before Host"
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
            part(Lines; "PAG OP Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Walker.Add('H');
        if Once.First() then begin
            Walker.Add('HU');
            CurrPage.Update(false);
        end;
        CurrPage.Lines.Page.Ask('G');
    end;

    var
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
}

codeunit 69922 "PAG OP Open Page Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // One host row A; the walker's settings as PartOpenReadsTwiceShapes.al's Initialize leaves them; the once-flag reset.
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

    // The window the plain part reads from day 2: day 2 to day 21, then day 2 and day 1.
    local procedure PlainWindowFromDay2() Result: Text
    var
        Day: Integer;
    begin
        for Day := 2 to 21 do
            Result += 'P' + Format(Day) + ';';
        Result += 'P2;P1;';
    end;

    // After the warm open: an empty log and the once-flag reset.
    local procedure Warm()
    var
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
    begin
        Walker.Take();
        Once.Reset();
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
    procedure OpenView_CardHost_PartFindFirst()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;' + WindowFromDay30() + 'R30;F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartEmptyOnOpenPage()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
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
    procedure OpenEdit_ListPlus_PlainPartGetDay2()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Plain Get Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '2|O2;U(G);' + PlainWindowFromDay2() + 'P2;' + PlainWindowFromDay2());
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open',
            '30|H;U(G);HU;F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
    begin
        Initialize();
        // A warm open first: on BC 27.5 the first open of this file's first host in the session ran the part's OnOpenPage twice.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + Walker.Take());
        Host.Close();
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open',
            '30|H;HU;U(G);F(=><)=Y:30;' + WindowFromDay30() + 'R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;' + WindowFromDay30());
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;


    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Next, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Next then Next, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's First, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Last, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Next, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Next then Next, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's First, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Last, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Next, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartNext_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Next then Next, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Lines.Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|31|');
        Observer.Expect('Lines.Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Previous, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Lines.Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's First, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('Lines.First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Last, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartLast_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Lines.Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;


    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the ListPlus host with the part whose OnOpenPage is empty, by OpenEdit: the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_EmptyPart_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Empty Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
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

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) after the part's procedure, by OpenEdit: the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateAfterPart_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own After Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;U(G);HU;F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the host that asks its own Update(false) before the part's procedure, by OpenEdit: the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_HostOwnUpdateBeforePart_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Own Before Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as the cells above.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|H;HU;U(G);F(=><)=Y:30;W30;R30;F(=)=Y:30;R30;H;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

}

