// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the tables of pages/parts/PartOpenReadsTwiceOpenPage.al (LT SF Day Row and Day Host); own walker and pages,
//   copies of that file's; own walker codeunit 67773, own pages 67771 to 67786, test codeunit 67772
// local object: where the part's OnOpenPage leaves Rec and what the calls after the open read are what the tests measure.
// Probe (al-runner issue 10741, review of runner PR 11654): the parts of PartOpenReadsTwiceOpenPage.al whose OnOpenPage ends
//   with FindFirst or Get, after their second read: one part or host call each, then Close. Then shapes that change one fact:
//   OnOpenPage ending with FindLast, Get on the first row, Insert only, no rows; a procedure that keeps the rows with another
//   ask (with one Update(false) as the control); other routes; two and three host rows.
// Result (BC 27.5, 28.5 and 29.0 alike): on the three FindFirst and Get cells each call logs, and Close reads, as on the
//   empty-OnOpenPage cells of that file (after Next or Previous the Close reads the row, except after the twentieth Previous, on row 10, where it reads nothing, as
//   on those cells; after First or Last nothing); the
//   host's Next answers No and Close reads R30; the host's Last reads the part again and Close reads R30; OK reads R30.
//   Every changed OnOpenPage with a row (FindLast, Get on the first row, Insert only) and every other route, ask and host
//   row count asks '=>' at the open read; a part with no rows asks '=><'; a host that asks no Update reads once.
// The session's first page open: a pull request's own run opens its lowest test codeunit first, and three such runs each
//   opened one shape there (not asserted here, since a full run opens pages before it): the FindFirst and the Get part on a
//   Card host and the FindFirst part on a ListPlus host, on BC 27.5, 28.5 and 29.0. Each ran OnOpenPage once and logged at
//   the open and at Close what the same shape logs after an earlier open.
// Added for the review of al-runner PR 11907 (own pages 68194 to 68202): the open and Close on more host row counts, one
//   call after the open on two more routes, the part whose procedure asks what the test set on other hosts and routes, and
//   OnOpenPage endings that assign the part's Rec a key, change a field, mark the row or ask an Update.
// Result of those (BC 27.5, 28.5 and 29.0 alike): each asks '=>' and reads a second time; Close reads R30, after the part's
//   Next R31, after its Previous R29; OK reads R30.
// Added for the review of al-runner PR 12183 (own page 68203): the no-Update, rows-kept open and Close with two and ten
//   host rows, on the Card by OpenEdit and the ListPlus by both routes, with a host row inserted between the open and Close,
//   and on a host page no test opened before.
// BC versions: 27-29

codeunit 67773 "PAG AM Walker"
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

page 67782 "PAG AM First Part"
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67783 "PAG AM Get Part"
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67784 "PAG AM First Card Host"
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
            part(Lines; "PAG AM First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67785 "PAG AM Get Card Host"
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
            part(Lines; "PAG AM Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67786 "PAG AM First Host"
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
            part(Lines; "PAG AM First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67771 "PAG AM Last Part"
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
        Rec.FindLast();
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67772 "PAG AM Get First Part"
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
        Rec.Get(Walker.DayOf(28));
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67773 "PAG AM Insert Part"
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67774 "PAG AM No Rows Part"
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
        Walker.Add('O');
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67775 "PAG AM Ask Part"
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
        Walker: Codeunit "PAG AM Walker";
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

page 67776 "PAG AM Last Host"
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
            part(Lines; "PAG AM Last Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67777 "PAG AM Get First Host"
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
            part(Lines; "PAG AM Get First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67778 "PAG AM Insert Host"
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
            part(Lines; "PAG AM Insert Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67779 "PAG AM No Rows Host"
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
            part(Lines; "PAG AM No Rows Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67780 "PAG AM Ask Host"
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
            part(Lines; "PAG AM Ask Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67781 "PAG AM Get Plus Host"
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
            part(Lines; "PAG AM Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 67772 "PAG AM After Moves Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG AM Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetAsk(1, false, false);
        Walker.Take();
        Observer.Discard();
    end;

    local procedure Warm()
    var
        Walker: Codeunit "PAG AM Walker";
    begin
        Walker.Take();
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

    local procedure MovesStepUp() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R10;';
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    local procedure MovesStepDown() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    local procedure ReadOnToDaySixty() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R48;R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    local procedure StepUpPastDayTen() Result: Text
    var
        Day: Integer;
    begin
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    local procedure AddHostRow(NewCode: Code[10])
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.Code := NewCode;
        HostRow.Insert();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartFirst_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartLast_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNextTwice_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostLast_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Last();
        Observer.Observe('Host Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Last', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostOK()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('OK', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('OK', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext18_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x18', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x18', 'Yes|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext19_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x19', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x19', 'Yes|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext20_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x20', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x20', 'Yes|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext21_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x21', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x21', 'Yes|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious19_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x19', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x19', 'Yes|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious20_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x20', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x20', 'Yes|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious21_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x21', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x21', 'No|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious22_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x22', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x22', 'Yes|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartFirst_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartLast_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNextTwice_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostLast_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Last();
        Observer.Observe('Host Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Last', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostOK()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('OK', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('OK', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext18_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x18', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x18', 'Yes|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext19_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x19', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x19', 'Yes|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext20_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x20', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x20', 'Yes|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext21_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x21', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x21', 'Yes|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious19_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x19', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x19', 'Yes|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious20_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x20', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x20', 'Yes|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious21_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x21', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x21', 'No|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious22_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Card Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x22', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x22', 'Yes|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartFirst_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|1|' + MovesStepUp());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartLast_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNextTwice_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('Next again', 'Yes|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostLast_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Last();
        Observer.Observe('Host Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Last', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostOK()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('OK', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('OK', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext18_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 18 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x18', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x18', 'Yes|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext19_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x19', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x19', 'Yes|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext20_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x20', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x20', 'Yes|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext21_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            Moved := Host.Lines.Next();
        Observer.Observe('Next x21', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next x21', 'Yes|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious19_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 19 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x19', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x19', 'Yes|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious20_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 20 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x20', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x20', 'Yes|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious21_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 21 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x21', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x21', 'No|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious22_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
        i: Integer;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        for i := 1 to 22 do
            Moved := Host.Lines.Previous();
        Observer.Observe('Previous x22', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous x22', 'Yes|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_LastPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Last Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O32;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_GetFirstRowPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_InsertOnlyPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Insert Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O32;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_NoRowsPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM No Rows Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O;U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_OneUpdate_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        Moved: Boolean;
    begin
        Initialize();
        Walker.SetAsk(1, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_UpdateTrue_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        Moved: Boolean;
    begin
        Initialize();
        Walker.SetAsk(1, true, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_TwoUpdates_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        Moved: Boolean;
    begin
        Initialize();
        Walker.SetAsk(2, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_NoUpdate_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        Moved: Boolean;
    begin
        Initialize();
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_FindFirst_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_GetDay29_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Plus Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Plus_GetDay29_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Get Plus Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_FindFirst_TwoHostRows_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        AddHostRow('B');
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_FindFirst_ThreeHostRows_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        AddHostRow('B');
        AddHostRow('C');
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    local procedure AddHostRows(Count: Integer)
    var
        i: Integer;
    begin
        for i := 2 to Count do
            AddHostRow(CopyStr('A' + Format(100 + i), 1, 10));
    end;

    [Test]
    procedure OpenView_Card_FindFirst_TenHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
    begin
        Initialize();
        AddHostRows(10);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_TwoHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
    begin
        Initialize();
        AddHostRows(2);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_TenHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
    begin
        Initialize();
        AddHostRows(10);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Plus_FindFirst_TwoHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
    begin
        Initialize();
        AddHostRows(2);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Plus_FindFirst_TenHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
    begin
        Initialize();
        AddHostRows(10);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_FindFirst_TwoHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
    begin
        Initialize();
        AddHostRows(2);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_FindFirst_TenHostRows()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
    begin
        Initialize();
        AddHostRows(10);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_AskPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
    begin
        Initialize();
        // The part's procedure keeps the rows.
        Walker.SetAsk(1, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_AskPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Ask Plus Host";
    begin
        Initialize();
        // The part's procedure keeps the rows.
        Walker.SetAsk(1, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Plus_AskPart_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Ask Plus Host";
    begin
        Initialize();
        // The part's procedure keeps the rows.
        Walker.SetAsk(1, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_AssignedRec_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Assigned Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O30;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_ChangedRec_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Changed Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_MarkedRec_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Marked Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_UpdateRec_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Update Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_PartNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Observer.Observe('moved', Format(Host.Lines.Next()) + '|' + Host.Lines."Day No.".Value());
        Observer.Observe('call', MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('moved', 'Yes|31');
        Observer.Expect('call', '');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_PartPrevious_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Observer.Observe('moved', Format(Host.Lines.Previous()) + '|' + Host.Lines."Day No.".Value());
        Observer.Observe('call', MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('moved', 'Yes|29');
        Observer.Expect('call', '');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_HostOK()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Card Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('call', MovesSqueeze(Walker.Take()));
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('call', 'R30;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_FindFirst_PartNext_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM First Host";
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Observer.Observe('moved', Format(Host.Lines.Next()) + '|' + Host.Lines."Day No.".Value());
        Observer.Observe('call', MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('moved', 'Yes|31');
        Observer.Expect('call', '');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_KeepRows_NoUpdate_TwoHostRows_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        HostRow: Record "LT SF Day Host";
        i: Integer;
    begin
        Initialize();
        HostRow.Code := 'A';
        for i := 2 to 2 do begin
            HostRow.Code := 'B' + Format(i);
            HostRow.Insert();
        end;
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_KeepRows_NoUpdate_TenHostRows_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        HostRow: Record "LT SF Day Host";
        i: Integer;
    begin
        Initialize();
        HostRow.Code := 'A';
        for i := 2 to 10 do begin
            HostRow.Code := 'B' + Format(i);
            HostRow.Insert();
        end;
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Card_KeepRows_NoUpdate_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
    begin
        Initialize();
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Plus_KeepRows_NoUpdate_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Ask Plus Host";
    begin
        Initialize();
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Plus_KeepRows_NoUpdate_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AG Ask Plus Host";
    begin
        Initialize();
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Card_KeepRows_NoUpdate_HostInsert_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Host";
        HostRow: Record "LT SF Day Host";
    begin
        Initialize();
        Walker.SetAsk(0, false, true);
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Code := 'B';
        HostRow.Insert();
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_ColdCard_KeepRows_NoUpdate_Close()
    var
        Walker: Codeunit "PAG AM Walker";
        Host: TestPage "PAG AM Ask Cold Host";
    begin
        Initialize();
        Walker.SetAsk(0, false, true);
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;
}

page 68194 "PAG AG Assigned Part"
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
        Rec.Day := Walker.DayOf(30);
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 68198 "PAG AG Assigned Host"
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
            part(Lines; "PAG AG Assigned Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 68195 "PAG AG Changed Part"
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
        Rec."Day No." := 99;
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 68199 "PAG AG Changed Host"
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
            part(Lines; "PAG AG Changed Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 68196 "PAG AG Marked Part"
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
        Rec.Mark(true);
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 68200 "PAG AG Marked Host"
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
            part(Lines; "PAG AG Marked Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 68197 "PAG AG Update Part"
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
        CurrPage.Update(false);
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
        Walker: Codeunit "PAG AM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 68201 "PAG AG Update Host"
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
            part(Lines; "PAG AG Update Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 68202 "PAG AG Ask Plus Host"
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
            part(Lines; "PAG AM Ask Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

// PAG AM Ask Host's text, opened by one test only, so that test's open is the page's first of the session.
page 68203 "PAG AM Ask Cold Host"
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
            part(Lines; "PAG AM Ask Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}
