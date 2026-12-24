// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the pages, walker and once-flag of pages/parts/PartOpenReadsTwiceOpenPage.al and its
//   tables; own pages 67771 to 67781, test codeunit 67772
// local object: where the part's OnOpenPage leaves Rec and what the calls after the open read are what the tests measure.
// Probe (al-runner issue 10741, review of runner PR 11654): the parts of PartOpenReadsTwiceOpenPage.al whose OnOpenPage ends
//   with FindFirst or Get, after their second read: one part or host call each, then Close. Then shapes that change one fact:
//   OnOpenPage ending with FindLast, Get on the first row, Insert only, no rows; a procedure that keeps the rows with another
//   ask (with one Update(false) as the control); other routes; two and three host rows.
// BC versions: 27-29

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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";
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
        Walker: Codeunit "PAG OP Walker";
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
            part(Lines; "PAG OP Get Part") { ApplicationArea = All; }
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
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetAsk(1, false, false);
        Walker.Take();
        Once.Reset();
        Observer.Discard();
    end;

    local procedure Warm()
    var
        Walker: Codeunit "PAG OP Walker";
        Once: Codeunit "PAG OP Once";
    begin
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
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartFirst_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartLast_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNextTwice_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostNext_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostLast_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostOK()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext18_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext19_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext20_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNext21_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious19_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious20_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious21_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartPrevious22_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartFirst_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartLast_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNextTwice_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostNext_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostLast_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostOK()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext18_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext19_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext20_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNext21_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious19_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious20_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious21_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartPrevious22_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP Get Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartFirst_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartLast_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNextTwice_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostNext_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostLast_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostOK()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext18_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext19_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext20_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNext21_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious19_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious20_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious21_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartPrevious22_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_LastPart_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_GetFirstRowPart_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_InsertOnlyPart_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_NoRowsPart_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_OneUpdate_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_UpdateTrue_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_TwoUpdates_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_FindFirstKeepRows_NoUpdate_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_Card_FindFirst_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Plus_FindFirst_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Plus_GetDay29_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_Plus_GetDay29_Close()
    var
        Walker: Codeunit "PAG OP Walker";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_FindFirst_TwoHostRows_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_Card_FindFirst_ThreeHostRows_Close()
    var
        Walker: Codeunit "PAG OP Walker";
        Host: TestPage "PAG OP First Card Host";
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
        Observer.Finish();
    end;
}
