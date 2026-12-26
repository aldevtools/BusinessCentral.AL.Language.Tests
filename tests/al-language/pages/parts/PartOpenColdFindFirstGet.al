// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from al-language-support/testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69903 (the walker and log of pages/parts/PartOpenReadsTwiceOpenPage.al, copied without
//   its unused settings), pages 69949 to 69962, test codeunit 69904
// local object: each cell needs page objects that no other test opens, so that its open is the first one of that page; the
//   walker is a new SingleInstance codeunit because such a log serves one test codeunit.
// Probe (al-runner issue 10741): PartOpenReadsTwiceOpenPage.al measured the part whose OnOpenPage ends with Rec.FindFirst() or
//   Rec.Get only after a warm open and close of the host. This file opens the same shapes with no warm open: the FindFirst part on
//   a Card host by OpenView, the Get part (day 29) on a Card host by OpenView, the FindFirst part on a ListPlus host by OpenEdit,
//   and the first of these once more on pages of its own; each observes the open (the part's row and the log) and Close. A warm
//   twin of each of the three shapes is the control and also observes the warm open and close. Parts and hosts are copies of
//   that file's "PAG OP" pages.
//   Order: the tests of this codeunit run as declared, so only the FindFirst Card cell opens its host before any other host of
//   this codeunit; the Get, ListPlus and repeated FindFirst cells open theirs after other hosts of the codeunit.
//   The log is that file's: O<day> where the part's OnOpenPage left Rec, U(G) for the part's procedure, F(<which>)=<Y|N>:<day>,
//   N(<steps>)=<moved>:<day>, R<day>; a whole window of 40 rows from day d is written W<d>;.
// Result (BC 27.5, 28.5 and 29.0 alike): in each of the four cells with no warm open the part's OnOpenPage ran once, the part
//   showed day 30 and read twice (U(G);F(=>)=Y:30;W30;, then R30;F(=>)=Y:30;W30;), and Close read R30;. Each of the three warm
//   twins shows the same at its second open and Close, and its warm open and close together log what those two log. The second
//   OnOpenPage run that PartOpenReadsTwiceOpenPage.al reports for the first open of its first host in the session on BC 27.5 does not show here.
// Not measured: fixed are the host table's one row, the part's OnOpenPage rows (days 28 to 32) and the day it gets (29), its
//   OnFindRecord and OnNextRecord over days 1 to 60 starting on day 30, the host's OnAfterGetRecord calling the part's
//   procedure (DeleteAll, then CurrPage.Update(false)), a temporary part source, a non-editable part, no SubPageLink, one part per
//   host. Not measured: the Get part on a ListPlus host; whether any of these opens is the first page open of the
//   session; the Get part and the ListPlus host as the first host of a codeunit; OpenNew, Trap and RunModal; OpenEdit on the
//   Card host and OpenView on the ListPlus host; a plain part and a part with an empty OnOpenPage with no warm open; a second
//   open after the one with no warm open on the same page.
// BC versions: 27-29

// The walker and log of PartOpenReadsTwiceOpenPage.al, a copy of this file's own (a SingleInstance codeunit serves one test codeunit).
codeunit 69903 "PAG CF Walker"
{
    // SingleInstance: the parts and the test share the log. The position stays in the part's
    // own variable.
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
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

// Each part and host pair below is a copy of that file's FindFirst or Get part and its Card or ListPlus host.
page 69949 "PAG CF Cold First Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69950 "PAG CF Cold First Card Host"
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
            part(Lines; "PAG CF Cold First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 69951 "PAG CF Cold Get Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69952 "PAG CF Cold Get Card Host"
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
            part(Lines; "PAG CF Cold Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 69953 "PAG CF Cold Plus Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69954 "PAG CF Cold Plus Host"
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
            part(Lines; "PAG CF Cold Plus Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 69955 "PAG CF Late First Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69956 "PAG CF Late First Host"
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
            part(Lines; "PAG CF Late First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 69957 "PAG CF Warm First Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69958 "PAG CF Warm First Card Host"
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
            part(Lines; "PAG CF Warm First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 69959 "PAG CF Warm Get Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69960 "PAG CF Warm Get Card Host"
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
            part(Lines; "PAG CF Warm Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 69961 "PAG CF Warm Plus Part"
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
        Walker: Codeunit "PAG CF Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 69962 "PAG CF Warm Plus Host"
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
            part(Lines; "PAG CF Warm Plus Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 69904 "PAG CF Cold Open Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // One host row A and an empty log.
    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG CF Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.Take();
    end;

    // Initialize deletes the host rows too; this keeps the table empty for the other files that use it.
    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    // The window the part reads from day Day: day Day, forward 19 days, day Day again, back 20 days.
    local procedure Window(Day: Integer) Result: Text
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

    // The log with each whole window from days 21 to 40 written W<day>;.
    local procedure Squeeze(Log: Text) Result: Text
    var
        Day: Integer;
    begin
        Result := Log;
        for Day := 21 to 40 do
            Result := Result.Replace(Window(Day), 'W' + Format(Day) + ';');
    end;

    [TryFunction]
    local procedure TryOpenFirst(var Host: TestPage "PAG CF Cold First Card Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadFirst(var Host: TestPage "PAG CF Cold First Card Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseFirst(var Host: TestPage "PAG CF Cold First Card Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenGet(var Host: TestPage "PAG CF Cold Get Card Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadGet(var Host: TestPage "PAG CF Cold Get Card Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseGet(var Host: TestPage "PAG CF Cold Get Card Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenPlus(var Host: TestPage "PAG CF Cold Plus Host")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryReadPlus(var Host: TestPage "PAG CF Cold Plus Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryClosePlus(var Host: TestPage "PAG CF Cold Plus Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenLate(var Host: TestPage "PAG CF Late First Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadLate(var Host: TestPage "PAG CF Late First Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseLate(var Host: TestPage "PAG CF Late First Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenWarmFirst(var Host: TestPage "PAG CF Warm First Card Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadWarmFirst(var Host: TestPage "PAG CF Warm First Card Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseWarmFirst(var Host: TestPage "PAG CF Warm First Card Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenWarmGet(var Host: TestPage "PAG CF Warm Get Card Host")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryReadWarmGet(var Host: TestPage "PAG CF Warm Get Card Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseWarmGet(var Host: TestPage "PAG CF Warm Get Card Host")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenWarmPlus(var Host: TestPage "PAG CF Warm Plus Host")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryReadWarmPlus(var Host: TestPage "PAG CF Warm Plus Host"; var Shown: Text)
    begin
        Shown := Host.Lines."Day No.".Value();
    end;

    [TryFunction]
    local procedure TryCloseWarmPlus(var Host: TestPage "PAG CF Warm Plus Host")
    begin
        Host.Close();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_Cold()
    // CLAIM: with no warm open, the first host this codeunit opens, a Card by OpenView, shows day 30: its FindFirst part runs
    // OnOpenPage once (Rec on day 28), reads twice and reads R30; at Close.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Cold First Card Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenFirst(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadFirst(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryCloseFirst(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_Cold()
    // CLAIM: with no warm open of its pages, after another host of this codeunit, the Card host by OpenView with the part that
    // gets day 29 runs OnOpenPage once, reads twice from day 30 and reads R30; at Close.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Cold Get Card Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenGet(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadGet(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryCloseGet(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_Cold()
    // CLAIM: with no warm open of its pages, after other hosts of this codeunit, the ListPlus host by OpenEdit with the
    // FindFirst part runs OnOpenPage once, reads twice from day 30 and reads R30; at Close.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Cold Plus Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenPlus(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadPlus(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryClosePlus(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_ColdAfterOtherHosts()
    // CLAIM: the first cell's shape on pages of its own, opened after three other hosts of this codeunit with no warm open,
    // logs what the first cell logs.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Late First Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenLate(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadLate(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryCloseLate(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_PartFindFirst_Warm()
    // CLAIM: control: after a warm open and close, the first cell's shape logs at open and Close what the first cell logs.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Warm First Card Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenWarmFirst(Host) then
            Observer.ObserveError('warm open error');
        if not TryCloseWarmFirst(Host) then
            Observer.ObserveError('warm close error');
        Observer.Observe('warm log', Squeeze(Walker.Take()));
        if not TryOpenWarmFirst(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadWarmFirst(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryCloseWarmFirst(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('warm log', 'O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;R30;');
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardHost_PartGetDay29_Warm()
    // CLAIM: control: after a warm open and close, the Get cell's shape logs at open and Close what the Get cell logs.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Warm Get Card Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenWarmGet(Host) then
            Observer.ObserveError('warm open error');
        if not TryCloseWarmGet(Host) then
            Observer.ObserveError('warm close error');
        Observer.Observe('warm log', Squeeze(Walker.Take()));
        if not TryOpenWarmGet(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadWarmGet(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryCloseWarmGet(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('warm log', 'O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;R30;');
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_ListPlus_PartFindFirst_Warm()
    // CLAIM: control: after a warm open and close, the ListPlus cell's shape logs at open and Close what the ListPlus cell logs.
    var
        Walker: Codeunit "PAG CF Walker";
        Host: TestPage "PAG CF Warm Plus Host";
        Shown: Text;
    begin
        Initialize();
        if not TryOpenWarmPlus(Host) then
            Observer.ObserveError('warm open error');
        if not TryCloseWarmPlus(Host) then
            Observer.ObserveError('warm close error');
        Observer.Observe('warm log', Squeeze(Walker.Take()));
        if not TryOpenWarmPlus(Host) then
            Observer.ObserveError('open error');
        Shown := '';
        if not TryReadWarmPlus(Host, Shown) then
            Observer.ObserveError('row error');
        Observer.Observe('open', Shown + '|' + Squeeze(Walker.Take()));
        if not TryCloseWarmPlus(Host) then
            Observer.ObserveError('close error');
        Observer.Observe('close', Walker.Take());
        Cleanup();
        Observer.Expect('warm log', 'O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;R30;');
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;
}
