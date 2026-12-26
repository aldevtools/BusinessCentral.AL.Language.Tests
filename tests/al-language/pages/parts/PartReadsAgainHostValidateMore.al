// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-designing-parts
// Scope: in-scope
// Fixtures used: own tables, log codeunit, parts and hosts; Assert.
// Question: how much does a ListPart read after a host control's OnValidate turns it visible or calls a part procedure with
//   CurrPage.Update, for long lists, for Update(true) and repeated calls, and for temporary, Card and Document hosts?
// What BC does (BC 28.5), one expected log per test:
//   - The log is the order of the part's triggers per step, with three or more rows in a row folded to R1..20.
//   - First() after such a read reads every row above the loaded block in one go, on lists of 40 to 81 rows.
//   - Update(true), repeated calls and mixed calls in one OnValidate are each measured by their own test.

table 96742 "LT PRW Head"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 96743 "LT PRW Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Head; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Kind; Code[10]) { }
    }
    keys { key(PK; Head, "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "LT PRW Log";
    begin
        Log.Add('tM' + Format(Rec."Line No."));
    end;
}

// singleinstance-shared-on-purpose: every test of the three codeunits calls Log.Start before it opens a page, and Start clears every value.
codeunit 96963 "LT PRW Log"
{
    SingleInstance = true;

    var
        Current: Text;
        All: Text;
        Steps: Text;
        Show: Boolean;
        Rows: Integer;

    procedure Start(NewShow: Boolean; NewSteps: Text; NewRows: Integer)
    begin
        Rows := NewRows;
        Current := '';
        All := '';
        Show := NewShow;
        Steps := NewSteps;
    end;

    procedure Add(S: Text)
    begin
        Current += S + ';';
    end;

    procedure Take(Name: Text)
    begin
        Answer(Name, '');
    end;

    procedure Answer(Name: Text; Value: Text)
    begin
        All += Name + '[' + Fold(Current) + ']' + Value + ' ';
        Current := '';
    end;

    procedure TakeRow(No: Text): Text
    var
        Row: Text;
    begin
        // The triggers of one row, with # for the number of the row.
        Row := (';' + Current).Replace(';R' + No + ';', ';R#;').Replace(';C' + No + ';', ';C#;').Replace('t' + No + ';', 't#;');
        Current := '';
        exit(Row.TrimStart(';'));
    end;

    procedure GetAll(): Text
    begin
        exit(All.TrimEnd());
    end;

    procedure GetShow(): Boolean
    begin
        exit(Show);
    end;

    procedure GetRows(): Integer
    begin
        exit(Rows);
    end;

    procedure GetSteps(): Text
    begin
        exit(Steps);
    end;

    /// Three or more rows read one after the other are written as R5..1, with the OnNextRecord call between them behind a slash.
    local procedure Fold(S: Text): Text
    var
        Items: List of [Text];
        Out: Text;
        Mid: Text;
        First: Integer;
        Next: Integer;
        Last: Integer;
        Delta: Integer;
        Stride: Integer;
        Count: Integer;
        I: Integer;
    begin
        Items := S.TrimEnd(';').Split(';');
        I := 1;
        while I <= Items.Count() do begin
            Count := 0;
            if RowNo(Items, I, First) then begin
                Count := 1;
                Stride := 1;
                Mid := '';
                if I < Items.Count() then
                    if Items.Get(I + 1).StartsWith('N') then begin
                        Stride := 2;
                        Mid := Items.Get(I + 1);
                    end;
                Last := First;
                Delta := 0;
                while RowNo(Items, I + Count * Stride, Next) and SameMid(Items, I + (Count - 1) * Stride + 1, Mid) and
                      (Next - Last in [-1, 1]) and ((Delta = 0) or (Next - Last = Delta)) do begin
                    Delta := Next - Last;
                    Last := Next;
                    Count += 1;
                end;
            end;
            if Count >= 3 then begin
                Out += 'R' + Format(First) + '..' + Format(Last);
                if Mid <> '' then
                    Out += '/' + Mid;
                Out += ';';
                I += (Count - 1) * Stride + 1;
            end else begin
                if Items.Get(I) <> '' then
                    Out += Items.Get(I) + ';';
                I += 1;
            end;
        end;
        exit(Out);
    end;

    local procedure RowNo(Items: List of [Text]; I: Integer; var No: Integer): Boolean
    begin
        if I > Items.Count() then
            exit(false);
        if not Items.Get(I).StartsWith('R') then
            exit(false);
        exit(Evaluate(No, Items.Get(I).Substring(2)));
    end;

    local procedure SameMid(Items: List of [Text]; I: Integer; Mid: Text): Boolean
    begin
        exit((Mid = '') or (Items.Get(I) = Mid));
    end;
}

// local object: the row triggers of the part are what the tests read.
page 96598 "LT PRW Part T"
{
    PageType = ListPart;
    SourceTable = "LT PRW Line";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LT PRW Log";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + Format(Found, 0, 9).Substring(1, 1) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
    end;

    procedure UpdatePart(Save: Boolean)
    begin
        Log.Add('pU' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;

    procedure UpdateTwice(Save: Boolean)
    begin
        Log.Add('pD' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
        CurrPage.Update(Save);
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pX' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;

    procedure ChangeAndUpdate(Save: Boolean)
    begin
        Rec.Kind := 'Q';
        Log.Add('pE' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;
}

// local object: the row triggers of the part are what the tests read.
page 96599 "LT PRW Part P"
{
    PageType = ListPart;
    SourceTable = "LT PRW Line";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LT PRW Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
    end;

    procedure UpdatePart(Save: Boolean)
    begin
        Log.Add('pU' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;

    procedure UpdateTwice(Save: Boolean)
    begin
        Log.Add('pD' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
        CurrPage.Update(Save);
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pX' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;

    procedure ChangeAndUpdate(Save: Boolean)
    begin
        Rec.Kind := 'Q';
        Log.Add('pE' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;
}

// local object: the row triggers of the part are what the tests read.
page 96600 "LT PRW Part E"
{
    PageType = ListPart;
    SourceTable = "LT PRW Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LT PRW Log";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + Format(Found, 0, 9).Substring(1, 1) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
    end;

    procedure UpdatePart(Save: Boolean)
    begin
        Log.Add('pU' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;

    procedure UpdateTwice(Save: Boolean)
    begin
        Log.Add('pD' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
        CurrPage.Update(Save);
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pX' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;

    procedure ChangeAndUpdate(Save: Boolean)
    begin
        Rec.Kind := 'Q';
        Log.Add('pE' + Format(Save, 0, 9).Substring(1, 1));
        CurrPage.Update(Save);
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96601 "LT PRW Host LfT"
{
    PageType = ListPlus;
    SourceTable = "LT PRW Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96602 "LT PRW Host LfP"
{
    PageType = ListPlus;
    SourceTable = "LT PRW Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96603 "LT PRW Host LfE"
{
    PageType = ListPlus;
    SourceTable = "LT PRW Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part E") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96604 "LT PRW Host CdT"
{
    PageType = Card;
    SourceTable = "LT PRW Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96605 "LT PRW Host DcT"
{
    PageType = Document;
    SourceTable = "LT PRW Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96606 "LT PRW Host TmpLfT"
{
    PageType = ListPlus;
    SourceTable = "LT PRW Head";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        if Rec.IsTemporary() then begin
            Rec."No." := 'A';
            Rec.Insert();
        end;
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96607 "LT PRW Host TmpLfP"
{
    PageType = ListPlus;
    SourceTable = "LT PRW Head";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        if Rec.IsTemporary() then begin
            Rec."No." := 'A';
            Rec.Insert();
        end;
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96608 "LT PRW Host TmpCdT"
{
    PageType = Card;
    SourceTable = "LT PRW Head";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        if Rec.IsTemporary() then begin
            Rec."No." := 'A';
            Rec.Insert();
        end;
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96609 "LT PRW Host TmpCdP"
{
    PageType = Card;
    SourceTable = "LT PRW Head";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        if Rec.IsTemporary() then begin
            Rec."No." := 'A';
            Rec.Insert();
        end;
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96610 "LT PRW Host TmpDcT"
{
    PageType = Document;
    SourceTable = "LT PRW Head";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        if Rec.IsTemporary() then begin
            Rec."No." := 'A';
            Rec.Insert();
        end;
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the page type, the source table and the part of the host are what the tests compare.
page 96611 "LT PRW Host TmpDcP"
{
    PageType = Document;
    SourceTable = "LT PRW Head";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Ctl; Ctl) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Ctl); end; }
            }
            part(Lines; "LT PRW Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRW Log";
        Ctl: Text[30];
        ShowLines: Boolean;

    trigger OnOpenPage()
    begin
        if Rec.IsTemporary() then begin
            Rec."No." := 'A';
            Rec.Insert();
        end;
        ShowLines := Log.GetShow();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'U':
                    CurrPage.Lines.Page.UpdatePart(false);
                'W':
                    CurrPage.Lines.Page.UpdatePart(true);
                'D':
                    CurrPage.Lines.Page.UpdateTwice(false);
                'S':
                    CurrPage.Lines.Page.UpdateTwice(true);
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'Y':
                    CurrPage.Lines.Page.FilterAndUpdate(true);
                'E':
                    CurrPage.Lines.Page.ChangeAndUpdate(true);
                'e':
                    CurrPage.Lines.Page.ChangeAndUpdate(false);
            end;
    end;
}

// local object: the hosts and their routes are what the tests compare.
codeunit 96964 "LT PRW Long List Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT PRW Log";
        Assert: Codeunit Assert;

    local procedure Seed(Rows: Integer; Show: Boolean; Steps: Text)
    var
        Head: Record "LT PRW Head";
        Line: Record "LT PRW Line";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'A';
        Head.Insert();
        for I := 1 to Rows do begin
            Line.Head := 'A';
            Line."Line No." := I;
            if I in [2, 3] then
                Line.Kind := 'Y'
            else
                Line.Kind := 'X';
            Line.Insert();
        end;
        Log.Start(Show, Steps, Rows);
    end;

    [Test]
    procedure Long_LfT_40RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..40/N1=1;N1=0;F=t40;R40;C40;true;] V[v;F=><t40;R40;N1=0;N-1=-1;R39..20/N-1=-1;R40;F=t40;R40;C40;] F[R20..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..40:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(40, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_40RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..40/N1=1;N1=0;F=t40;R40;C40;true;] U[v;pUf;F=>t40;R40;N1=0;N-1=-1;R39..20/N-1=-1;R40;F=t40;R40;C40;] F[R20..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..40:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(40, true, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_41RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..41/N1=1;N1=0;F=t41;R41;C41;true;] V[v;F=><t41;R41;N1=0;N-1=-1;R40..21/N-1=-1;R41;F=t41;R41;C41;] F[R21..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..41:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(41, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_41RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..41/N1=1;N1=0;F=t41;R41;C41;true;] U[v;pUf;F=>t41;R41;N1=0;N-1=-1;R40..21/N-1=-1;R41;F=t41;R41;C41;] F[R21..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..41:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(41, true, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] V[v;F=><t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] F[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] U[v;pUf;F=>t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] F[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..61/N1=1;N1=0;F=t61;R61;C61;true;] V[v;F=><t61;R61;N1=0;N-1=-1;R60..41/N-1=-1;R61;F=t61;R61;C61;] F[R41..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..61/N1=1;N1=0;F=t61;R61;C61;true;] U[v;pUf;F=>t61;R61;N1=0;N-1=-1;R60..41/N-1=-1;R61;F=t61;R61;C61;] F[R41..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_81RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..81/N1=1;N1=0;F=t81;R81;C81;true;] V[v;F=><t81;R81;N1=0;N-1=-1;R80..61/N-1=-1;R81;F=t81;R81;C81;] F[R61..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..81:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(81, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_81RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..81/N1=1;N1=0;F=t81;R81;C81;true;] U[v;pUf;F=>t81;R81;N1=0;N-1=-1;R80..61/N-1=-1;R81;F=t81;R81;C81;] F[R61..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..81:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(81, true, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] V[v;F=><t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] B[R44;F=t44;R44;C44;R43;F=t43;R43;C43;R42;F=t42;R42;C42;R41;F=t41;R41;C41;R40;F=t40;R40;C40;R39;F=t39;R39;C39;R38;F=t38;R38;C38;R37;F=t37;R37;C37;R36;F=t36;R36;C36;R35;F=t35;R35;C35;R34;F=t34;R34;C34;R33;F=t33;R33;C33;R32;F=t32;R32;C32;R31;F=t31;R31;C31;R30;F=t30;R30;C30;R29;F=t29;R29;C29;R28;F=t28;R28;C28;R27;F=t27;R27;C27;R26;F=t26;R26;C26;R25;F=t25;R25;C25;N-1=-1;R24..5/N-1=-1;R24;F=t24;R24;C24;R23;F=t23;R23;C23;R22;F=t22;R22;C22;R21;F=t21;R21;C21;R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;N-1=-1;R4..1/N-1=-1;N-1=0;n40at5;] val[]5X next[R6;F=t6;R6;C6;]t val[]6X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'L,V,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] U[v;pUf;F=>t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] B[R44;F=t44;R44;C44;R43;F=t43;R43;C43;R42;F=t42;R42;C42;R41;F=t41;R41;C41;R40;F=t40;R40;C40;R39;F=t39;R39;C39;R38;F=t38;R38;C38;R37;F=t37;R37;C37;R36;F=t36;R36;C36;R35;F=t35;R35;C35;R34;F=t34;R34;C34;R33;F=t33;R33;C33;R32;F=t32;R32;C32;R31;F=t31;R31;C31;R30;F=t30;R30;C30;R29;F=t29;R29;C29;R28;F=t28;R28;C28;R27;F=t27;R27;C27;R26;F=t26;R26;C26;R25;F=t25;R25;C25;N-1=-1;R24..5/N-1=-1;R24;F=t24;R24;C24;R23;F=t23;R23;C23;R22;F=t22;R22;C22;R21;F=t21;R21;C21;R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;N-1=-1;R4..1/N-1=-1;N-1=0;n40at5;] val[]5X next[R6;F=t6;R6;C6;]t val[]6X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,U,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] V[v;F=><t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] G[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'L,V,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] U[v;pUf;F=>t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] G[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,U,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_41RowsHidden_N_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40;N1=1;R41;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;n40at41;] V[v;F=><t41;R41;N1=0;N-1=-1;R40..21/N-1=-1;R41;F=t41;R41;C41;] F[R21..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..41:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(41, false, 'N,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_41RowsShown_N_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40;N1=1;R41;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;n40at41;] U[v;pUf;F=>t41;R41;N1=0;N-1=-1;R40..21/N-1=-1;R41;F=t41;R41;C41;] F[R21..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..41:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(41, true, 'N,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_41RowsHidden_K_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40;N1=1;R41;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;true;] V[v;F=><t41;R41;N1=0;N-1=-1;R40..21/N-1=-1;R41;F=t41;R41;C41;] F[R21..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..41:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(41, false, 'K,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_41RowsShown_K_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40;N1=1;R41;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;true;] U[v;pUf;F=>t41;R41;N1=0;N-1=-1;R40..21/N-1=-1;R41;F=t41;R41;C41;] F[R21..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..41:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(41, true, 'K,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsHidden_N_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;n44at45;] V[v;F=><t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] F[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'N,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_N_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;n44at45;] U[v;pUf;F=>t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] F[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'N,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsHidden_K_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;true;] V[v;F=><t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] F[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'K,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_K_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;true;] U[v;pUf;F=>t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] F[R25..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'K,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsHidden_N_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..60/N1=1;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;R46;F=t46;R46;C46;R47;F=t47;R47;C47;R48;F=t48;R48;C48;R49;F=t49;R49;C49;R50;F=t50;R50;C50;R51;F=t51;R51;C51;R52;F=t52;R52;C52;R53;F=t53;R53;C53;R54;F=t54;R54;C54;R55;F=t55;R55;C55;R56;F=t56;R56;C56;R57;F=t57;R57;C57;R58;F=t58;R58;C58;R59;F=t59;R59;C59;R60;N1=1;R61;N1=0;R60;F=t60;R60;C60;R61;F=t61;R61;C61;n60at61;] V[v;F=><t61;R61;N1=0;N-1=-1;R60..41/N-1=-1;R61;F=t61;R61;C61;] F[R41..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, false, 'N,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsShown_N_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..60/N1=1;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;R46;F=t46;R46;C46;R47;F=t47;R47;C47;R48;F=t48;R48;C48;R49;F=t49;R49;C49;R50;F=t50;R50;C50;R51;F=t51;R51;C51;R52;F=t52;R52;C52;R53;F=t53;R53;C53;R54;F=t54;R54;C54;R55;F=t55;R55;C55;R56;F=t56;R56;C56;R57;F=t57;R57;C57;R58;F=t58;R58;C58;R59;F=t59;R59;C59;R60;N1=1;R61;N1=0;R60;F=t60;R60;C60;R61;F=t61;R61;C61;n60at61;] U[v;pUf;F=>t61;R61;N1=0;N-1=-1;R60..41/N-1=-1;R61;F=t61;R61;C61;] F[R41..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'N,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsHidden_K_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..60/N1=1;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;R46;F=t46;R46;C46;R47;F=t47;R47;C47;R48;F=t48;R48;C48;R49;F=t49;R49;C49;R50;F=t50;R50;C50;R51;F=t51;R51;C51;R52;F=t52;R52;C52;R53;F=t53;R53;C53;R54;F=t54;R54;C54;R55;F=t55;R55;C55;R56;F=t56;R56;C56;R57;F=t57;R57;C57;R58;F=t58;R58;C58;R59;F=t59;R59;C59;R60;N1=1;R61;N1=0;R60;F=t60;R60;C60;R61;F=t61;R61;C61;true;] V[v;F=><t61;R61;N1=0;N-1=-1;R60..41/N-1=-1;R61;F=t61;R61;C61;] F[R41..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, false, 'K,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsShown_K_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..60/N1=1;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;R46;F=t46;R46;C46;R47;F=t47;R47;C47;R48;F=t48;R48;C48;R49;F=t49;R49;C49;R50;F=t50;R50;C50;R51;F=t51;R51;C51;R52;F=t52;R52;C52;R53;F=t53;R53;C53;R54;F=t54;R54;C54;R55;F=t55;R55;C55;R56;F=t56;R56;C56;R57;F=t57;R57;C57;R58;F=t58;R58;C58;R59;F=t59;R59;C59;R60;N1=1;R61;N1=0;R60;F=t60;R60;C60;R61;F=t61;R61;C61;true;] U[v;pUf;F=>t61;R61;N1=0;N-1=-1;R60..41/N-1=-1;R61;F=t61;R61;C61;] F[R41..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'K,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsHidden_N_V_B()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;n44at45;] V[v;F=><t45;R45;N1=0;N-1=-1;R44..25/N-1=-1;R45;F=t45;R45;C45;] B[R44;F=t44;R44;C44;R43;F=t43;R43;C43;R42;F=t42;R42;C42;R41;F=t41;R41;C41;R40;F=t40;R40;C40;R39;F=t39;R39;C39;R38;F=t38;R38;C38;R37;F=t37;R37;C37;R36;F=t36;R36;C36;R35;F=t35;R35;C35;R34;F=t34;R34;C34;R33;F=t33;R33;C33;R32;F=t32;R32;C32;R31;F=t31;R31;C31;R30;F=t30;R30;C30;R29;F=t29;R29;C29;R28;F=t28;R28;C28;R27;F=t27;R27;C27;R26;F=t26;R26;C26;R25;F=t25;R25;C25;N-1=-1;R24..5/N-1=-1;R24;F=t24;R24;C24;R23;F=t23;R23;C23;R22;F=t22;R22;C22;R21;F=t21;R21;C21;R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;N-1=-1;R4..1/N-1=-1;N-1=0;n40at5;] val[]5X next[R6;F=t6;R6;C6;]t val[]6X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'N,V,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_N_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] N[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;n44at45;] F[R1;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'N,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_K_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] K[R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20..40/N1=1;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;R26;F=t26;R26;C26;R27;F=t27;R27;C27;R28;F=t28;R28;C28;R29;F=t29;R29;C29;R30;F=t30;R30;C30;R31;F=t31;R31;C31;R32;F=t32;R32;C32;R33;F=t33;R33;C33;R34;F=t34;R34;C34;R35;F=t35;R35;C35;R36;F=t36;R36;C36;R37;F=t37;R37;C37;R38;F=t38;R38;C38;R39;F=t39;R39;C39;R40..45/N1=1;N1=0;R40;F=t40;R40;C40;R41;F=t41;R41;C41;R42;F=t42;R42;C42;R43;F=t43;R43;C43;R44;F=t44;R44;C44;R45;F=t45;R45;C45;true;] F[R1;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'K,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_45RowsShown_L_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..45/N1=1;N1=0;F=t45;R45;C45;true;] F[R1;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..45:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfT_61RowsShown_L_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..61/N1=1;N1=0;F=t61;R61;C61;true;] F[R1;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..61:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'L,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Long_LfP_40RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..40;R40;C40;true;] V[v;R40..20;R40;R40;C40;] F[R20..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X) close[]', Locked = true;
    begin
        Seed(40, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_40RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..40;R40;C40;true;] U[v;pUf;R40..20;R40;R40;C40;] F[R20..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X) close[]', Locked = true;
    begin
        Seed(40, true, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_41RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..41;R41;C41;true;] V[v;R41..21;R41;R41;C41;] F[R21..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X) close[]', Locked = true;
    begin
        Seed(41, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_41RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..41;R41;C41;true;] U[v;pUf;R41..21;R41;R41;C41;] F[R21..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X) close[]', Locked = true;
    begin
        Seed(41, true, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] V[v;R45..25;R45;R45;C45;] F[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] U[v;pUf;R45..25;R45;R45;C45;] F[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..61;R61;C61;true;] V[v;R61..41;R61;R61;C61;] F[R41..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..61;R61;C61;true;] U[v;pUf;R61..41;R61;R61;C61;] F[R41..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_81RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..81;R81;C81;true;] V[v;R81..61;R81;R81;C81;] F[R61..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X 62..62:R#;R62;C#;X 63..63:R#;R63;C#;X 64..64:R#;R64;C#;X 65..65:R#;R65;C#;X 66..66:R#;R66;C#;X 67..67:R#;R67;C#;X 68..68:R#;R68;C#;X 69..69:R#;R69;C#;X 70..70:R#;R70;C#;X 71..71:R#;R71;C#;X 72..72:R#;R72;C#;X 73..73:R#;R73;C#;X 74..74:R#;R74;C#;X 75..75:R#;R75;C#;X 76..76:R#;R76;C#;X 77..77:R#;R77;C#;X 78..78:R#;R78;C#;X 79..79:R#;R79;C#;X 80..80:R#;R80;C#;X 81..81:R#;R81;C#;X) close[]', Locked = true;
    begin
        Seed(81, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_81RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..81;R81;C81;true;] U[v;pUf;R81..61;R81;R81;C81;] F[R61..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X 62..62:R#;R62;C#;X 63..63:R#;R63;C#;X 64..64:R#;R64;C#;X 65..65:R#;R65;C#;X 66..66:R#;R66;C#;X 67..67:R#;R67;C#;X 68..68:R#;R68;C#;X 69..69:R#;R69;C#;X 70..70:R#;R70;C#;X 71..71:R#;R71;C#;X 72..72:R#;R72;C#;X 73..73:R#;R73;C#;X 74..74:R#;R74;C#;X 75..75:R#;R75;C#;X 76..76:R#;R76;C#;X 77..77:R#;R77;C#;X 78..78:R#;R78;C#;X 79..79:R#;R79;C#;X 80..80:R#;R80;C#;X 81..81:R#;R81;C#;X) close[]', Locked = true;
    begin
        Seed(81, true, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] V[v;R45..25;R45;R45;C45;] B[R44;R44;C44;R43;R43;C43;R42;R42;C42;R41;R41;C41;R40;R40;C40;R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24..5;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4..1;n40at5;] val[]5X next[R6;R6;C6;]t val[]6X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'L,V,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] U[v;pUf;R45..25;R45;R45;C45;] B[R44;R44;C44;R43;R43;C43;R42;R42;C42;R41;R41;C41;R40;R40;C40;R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24..5;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4..1;n40at5;] val[]5X next[R6;R6;C6;]t val[]6X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,U,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] V[v;R45..25;R45;R45;C45;] G[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'L,V,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] U[v;pUf;R45..25;R45;R45;C45;] G[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,U,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_41RowsHidden_N_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R41;R40;R40;C40;R41;R41;C41;n40at41;] V[v;R41..21;R41;R41;C41;] F[R21..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X) close[]', Locked = true;
    begin
        Seed(41, false, 'N,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_41RowsShown_N_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R41;R40;R40;C40;R41;R41;C41;n40at41;] U[v;pUf;R41..21;R41;R41;C41;] F[R21..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X) close[]', Locked = true;
    begin
        Seed(41, true, 'N,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_41RowsHidden_K_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R41;R40;R40;C40;R41;R41;C41;true;] V[v;R41..21;R41;R41;C41;] F[R21..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X) close[]', Locked = true;
    begin
        Seed(41, false, 'K,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_41RowsShown_K_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40;R41;R40;R40;C40;R41;R41;C41;true;] U[v;pUf;R41..21;R41;R41;C41;] F[R21..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X) close[]', Locked = true;
    begin
        Seed(41, true, 'K,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsHidden_N_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;n44at45;] V[v;R45..25;R45;R45;C45;] F[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'N,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_N_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;n44at45;] U[v;pUf;R45..25;R45;R45;C45;] F[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'N,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsHidden_K_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;true;] V[v;R45..25;R45;R45;C45;] F[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'K,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_K_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;true;] U[v;pUf;R45..25;R45;R45;C45;] F[R25..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'K,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsHidden_N_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..60;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R61;R60;R60;C60;R61;R61;C61;n60at61;] V[v;R61..41;R61;R61;C61;] F[R41..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, false, 'N,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsShown_N_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..60;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R61;R60;R60;C60;R61;R61;C61;n60at61;] U[v;pUf;R61..41;R61;R61;C61;] F[R41..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'N,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsHidden_K_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..60;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R61;R60;R60;C60;R61;R61;C61;true;] V[v;R61..41;R61;R61;C61;] F[R41..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, false, 'K,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsShown_K_U_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..60;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;R46;R46;C46;R47;R47;C47;R48;R48;C48;R49;R49;C49;R50;R50;C50;R51;R51;C51;R52;R52;C52;R53;R53;C53;R54;R54;C54;R55;R55;C55;R56;R56;C56;R57;R57;C57;R58;R58;C58;R59;R59;C59;R60;R61;R60;R60;C60;R61;R61;C61;true;] U[v;pUf;R61..41;R61;R61;C61;] F[R41..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'K,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsHidden_N_V_B()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;n44at45;] V[v;R45..25;R45;R45;C45;] B[R44;R44;C44;R43;R43;C43;R42;R42;C42;R41;R41;C41;R40;R40;C40;R39;R39;C39;R38;R38;C38;R37;R37;C37;R36;R36;C36;R35;R35;C35;R34;R34;C34;R33;R33;C33;R32;R32;C32;R31;R31;C31;R30;R30;C30;R29;R29;C29;R28;R28;C28;R27;R27;C27;R26;R26;C26;R25;R25;C25;R24..5;R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4..1;n40at5;] val[]5X next[R6;R6;C6;]t val[]6X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, false, 'N,V,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_N_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] N[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;n44at45;] F[R1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'N,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_K_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] K[R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20..40;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;R26;R26;C26;R27;R27;C27;R28;R28;C28;R29;R29;C29;R30;R30;C30;R31;R31;C31;R32;R32;C32;R33;R33;C33;R34;R34;C34;R35;R35;C35;R36;R36;C36;R37;R37;C37;R38;R38;C38;R39;R39;C39;R40..45;R40;R40;C40;R41;R41;C41;R42;R42;C42;R43;R43;C43;R44;R44;C44;R45;R45;C45;true;] F[R1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'K,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_45RowsShown_L_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..45;R45;C45;true;] F[R1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X) close[]', Locked = true;
    begin
        Seed(45, true, 'L,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Long_LfP_61RowsShown_L_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..61;R61;C61;true;] F[R1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X 26..26:R#;R26;C#;X 27..27:R#;R27;C#;X 28..28:R#;R28;C#;X 29..29:R#;R29;C#;X 30..30:R#;R30;C#;X 31..31:R#;R31;C#;X 32..32:R#;R32;C#;X 33..33:R#;R33;C#;X 34..34:R#;R34;C#;X 35..35:R#;R35;C#;X 36..36:R#;R36;C#;X 37..37:R#;R37;C#;X 38..38:R#;R38;C#;X 39..39:R#;R39;C#;X 40..40:R#;R40;C#;X 41..41:R#;R41;C#;X 42..42:R#;R42;C#;X 43..43:R#;R43;C#;X 44..44:R#;R44;C#;X 45..45:R#;R45;C#;X 46..46:R#;R46;C#;X 47..47:R#;R47;C#;X 48..48:R#;R48;C#;X 49..49:R#;R49;C#;X 50..50:R#;R50;C#;X 51..51:R#;R51;C#;X 52..52:R#;R52;C#;X 53..53:R#;R53;C#;X 54..54:R#;R54;C#;X 55..55:R#;R55;C#;X 56..56:R#;R56;C#;X 57..57:R#;R57;C#;X 58..58:R#;R58;C#;X 59..59:R#;R59;C#;X 60..60:R#;R60;C#;X 61..61:R#;R61;C#;X) close[]', Locked = true;
    begin
        Seed(61, true, 'L,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    local procedure UseLfT(var Host: TestPage "LT PRW Host LfT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunLfT()
    var
        Host: TestPage "LT PRW Host LfT";
    begin
        Host.OpenEdit();
        UseLfT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseLfP(var Host: TestPage "LT PRW Host LfP")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunLfP()
    var
        Host: TestPage "LT PRW Host LfP";
    begin
        Host.OpenEdit();
        UseLfP(Host);
        Host.Close();
        Log.Take('close');
    end;
}

// local object: the hosts and their routes are what the tests compare.
codeunit 96965 "LT PRW Update Calls Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT PRW Log";
        Assert: Codeunit Assert;

    local procedure Seed(Rows: Integer; Show: Boolean; Steps: Text)
    var
        Head: Record "LT PRW Head";
        Line: Record "LT PRW Line";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'A';
        Head.Insert();
        for I := 1 to Rows do begin
            Line.Head := 'A';
            Line."Line No." := I;
            if I in [2, 3] then
                Line.Kind := 'Y'
            else
                Line.Kind := 'X';
            Line.Insert();
        end;
        Log.Start(Show, Steps, Rows);
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_WW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WW[v;pUt;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_UW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UW[v;pUf;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_WU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WU[v;pUt;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_UUU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UUU[v;pUf;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UUU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_WWW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WWW[v;pUt;pUt;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WWW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_WUW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WUW[v;pUt;pUf;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WUW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_S()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] S[v;pDt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'S');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_D()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] D[v;pDf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'D');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_XU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] XU[v;pXf;pUf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'XU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_YU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] YU[v;pXt;pUf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'YU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_XW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] XW[v;pXf;pUt;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'XW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_UX()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UX[v;pUf;pXf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'UX');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_WX()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WX[v;pUt;pXf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'WX');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_n_n_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] W[v;pUt;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,W');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_n_n_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] UU[v;pUf;pUf;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,UU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_n_n_WW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] WW[v;pUt;pUt;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,WW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_n_n_UW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] UW[v;pUf;pUt;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,UW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_n_n_WU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] WU[v;pUt;pUf;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,WU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_n_n_UUU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] UUU[v;pUf;pUf;pUf;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,UUU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'W');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'UU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_WW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WW[v;pUt;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'WW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_UW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UW[v;pUf;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'UW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_WU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WU[v;pUt;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'WU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_VW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VW[v;pUt;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_VUU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VUU[v;pUf;pUf;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VUU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_VWW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VWW[v;pUt;pUt;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VWW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_VUW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VUW[v;pUf;pUt;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VUW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsHidden_VWU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VWU[v;pUt;pUf;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VWU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_0RowsShown_W()
    var
        Expected: Label 'open[hC;F=><f0;C0;] W[v;pUt;F=><f0;C0;] val[] next[]f val[] rows[]() close[]', Locked = true;
    begin
        Seed(0, true, 'W');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_0RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><f0;C0;] UU[v;pUf;pUf;F=><f0;C0;] val[] next[]f val[] rows[]() close[]', Locked = true;
    begin
        Seed(0, true, 'UU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_0RowsShown_UW()
    var
        Expected: Label 'open[hC;F=><f0;C0;] UW[v;pUf;pUt;F=><f0;C0;] val[] next[]f val[] rows[]() close[]', Locked = true;
    begin
        Seed(0, true, 'UW');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_E()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] E[v;pEt;tM1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1Q next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;Q 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'E');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_EU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] EU[v;pEt;tM1;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1Q next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;Q 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'EU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfT_4RowsShown_ChangeOnly()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] e[v;pEf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'e');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    [HandlerFunctions('HandleLfT')]
    procedure Calls_Modal_LfT_4RowsShown_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        ModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    [HandlerFunctions('HandleLfT')]
    procedure Calls_Modal_LfT_4RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        ModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    [HandlerFunctions('HandleLfT')]
    procedure Calls_Modal_LfT_4RowsShown_UW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UW[v;pUf;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'UW');
        ModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    [HandlerFunctions('HandleLfT')]
    procedure Calls_Modal_LfT_4RowsShown_WU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WU[v;pUt;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'WU');
        ModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] W[v;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UU[v;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_WW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WW[v;pUt;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_UW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UW[v;pUf;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_WU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WU[v;pUt;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_UUU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UUU[v;pUf;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UUU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_WWW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WWW[v;pUt;pUt;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WWW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_WUW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WUW[v;pUt;pUf;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WUW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_S()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] S[v;pDt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'S');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_D()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] D[v;pDf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'D');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_XU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] XU[v;pXf;pUf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'XU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_YU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] YU[v;pXt;pUf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'YU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_XW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] XW[v;pXf;pUt;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'XW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_UX()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UX[v;pUf;pXf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'UX');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_WX()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WX[v;pUt;pXf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'WX');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_n_n_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] W[v;pUt;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,W');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_n_n_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] UU[v;pUf;pUf;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,UU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_n_n_WW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] WW[v;pUt;pUt;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,WW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_n_n_UW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] UW[v;pUf;pUt;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,UW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_n_n_WU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] WU[v;pUt;pUf;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,WU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_n_n_UUU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] UUU[v;pUf;pUf;pUf;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,UUU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] W[v;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'W');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UU[v;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'UU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_WW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WW[v;pUt;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'WW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_UW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UW[v;pUf;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'UW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_WU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WU[v;pUt;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'WU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_VW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VW[v;pUt;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_VUU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VUU[v;pUf;pUf;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VUU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_VWW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VWW[v;pUt;pUt;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VWW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_VUW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VUW[v;pUf;pUt;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VUW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsHidden_VWU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VWU[v;pUt;pUf;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VWU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_0RowsShown_W()
    var
        Expected: Label 'open[hC;C0;] W[v;pUt;C0;] val[] next[]f val[] rows[]() close[]', Locked = true;
    begin
        Seed(0, true, 'W');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_0RowsShown_UU()
    var
        Expected: Label 'open[hC;C0;] UU[v;pUf;pUf;C0;] val[] next[]f val[] rows[]() close[]', Locked = true;
    begin
        Seed(0, true, 'UU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_0RowsShown_UW()
    var
        Expected: Label 'open[hC;C0;] UW[v;pUf;pUt;C0;] val[] next[]f val[] rows[]() close[]', Locked = true;
    begin
        Seed(0, true, 'UW');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_E()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] E[v;pEt;tM1;R1..4;R1;R1;C1;] val[]1Q next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;Q 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'E');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_EU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] EU[v;pEt;tM1;pUf;R1..4;R1;R1;C1;] val[]1Q next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;Q 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'EU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfP_4RowsShown_ChangeOnly()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] e[v;pEf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'e');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    [HandlerFunctions('HandleLfP')]
    procedure Calls_Modal_LfP_4RowsShown_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] W[v;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        ModalLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    [HandlerFunctions('HandleLfP')]
    procedure Calls_Modal_LfP_4RowsShown_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UU[v;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        ModalLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    [HandlerFunctions('HandleLfP')]
    procedure Calls_Modal_LfP_4RowsShown_UW()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UW[v;pUf;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'UW');
        ModalLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    [HandlerFunctions('HandleLfP')]
    procedure Calls_Modal_LfP_4RowsShown_WU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] WU[v;pUt;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'WU');
        ModalLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_UW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UW[v;pUf;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UW');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_WU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WU[v;pUt;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WU');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_WWW()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] WWW[v;pUt;pUt;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'WWW');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_E()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] E[v;pEt;tM1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1Q next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;Q 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'E');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_EU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] EU[v;pEt;tM1;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1Q next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;Q 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'EU');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    [Test]
    procedure Calls_LfE_4RowsShown_ChangeOnly()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] e[v;pEf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[C0;](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'e');
        RunLfE();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfE');
    end;

    local procedure UseLfT(var Host: TestPage "LT PRW Host LfT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunLfT()
    var
        Host: TestPage "LT PRW Host LfT";
    begin
        Host.OpenEdit();
        UseLfT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalLfT()
    var
        Host: Page "LT PRW Host LfT";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleLfT(var Host: TestPage "LT PRW Host LfT")
    begin
        UseLfT(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseLfP(var Host: TestPage "LT PRW Host LfP")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunLfP()
    var
        Host: TestPage "LT PRW Host LfP";
    begin
        Host.OpenEdit();
        UseLfP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalLfP()
    var
        Host: Page "LT PRW Host LfP";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleLfP(var Host: TestPage "LT PRW Host LfP")
    begin
        UseLfP(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseLfE(var Host: TestPage "LT PRW Host LfE")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunLfE()
    var
        Host: TestPage "LT PRW Host LfE";
    begin
        Host.OpenEdit();
        UseLfE(Host);
        Host.Close();
        Log.Take('close');
    end;
}

// local object: the hosts and their routes are what the tests compare.
codeunit 96966 "LT PRW Host Table Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT PRW Log";
        Assert: Codeunit Assert;

    local procedure Seed(Rows: Integer; Show: Boolean; Steps: Text)
    var
        Head: Record "LT PRW Head";
        Line: Record "LT PRW Line";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'A';
        Head.Insert();
        for I := 1 to Rows do begin
            Line.Head := 'A';
            Line."Line No." := I;
            if I in [2, 3] then
                Line.Kind := 'Y'
            else
                Line.Kind := 'X';
            Line.Insert();
        end;
        Log.Start(Show, Steps, Rows);
    end;

    [Test]
    procedure Host_CdT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'CdT');
    end;

    [Test]
    procedure Host_CdT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'CdT');
    end;

    [Test]
    procedure Host_DcT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'DcT');
    end;

    [Test]
    procedure Host_DcT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'DcT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VU[v;pUf;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VU');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsHidden_n_n_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] V[v;F=><t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, '>,>,V');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pXf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'X');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsShown_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_4RowsShown_n_n_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] U[v;pUf;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,U');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfT_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..25/N1=1;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24..5/N-1=-1;R25;F=t25;R25;C25;] F[R5..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..25:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(25, false, 'L,V,F');
        RunTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    [HandlerFunctions('HandleTmpLfT')]
    procedure Host_Modal_TmpLfT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        ModalTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    [HandlerFunctions('HandleTmpLfT')]
    procedure Host_Modal_TmpLfT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        ModalTmpLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfT');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] V[v;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VU[v;pUf;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VU');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsHidden_n_n_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] V[v;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, '>,>,V');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] U[v;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsShown_X()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] X[v;pXf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'X');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsShown_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] W[v;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsShown_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UU[v;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_4RowsShown_n_n_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] U[v;pUf;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,U');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpLfP_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..25;R25;C25;true;] V[v;R25..5;R25;R25;C25;] F[R5..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X) close[]', Locked = true;
    begin
        Seed(25, false, 'L,V,F');
        RunTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    [HandlerFunctions('HandleTmpLfP')]
    procedure Host_Modal_TmpLfP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] V[v;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        ModalTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    [HandlerFunctions('HandleTmpLfP')]
    procedure Host_Modal_TmpLfP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] U[v;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        ModalTmpLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpLfP');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VU[v;pUf;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VU');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsHidden_n_n_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] V[v;F=><t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, '>,>,V');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pXf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'X');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsShown_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_4RowsShown_n_n_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] U[v;pUf;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,U');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdT_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..25/N1=1;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24..5/N-1=-1;R25;F=t25;R25;C25;] F[R5..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..25:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(25, false, 'L,V,F');
        RunTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    [HandlerFunctions('HandleTmpCdT')]
    procedure Host_Modal_TmpCdT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        ModalTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    [HandlerFunctions('HandleTmpCdT')]
    procedure Host_Modal_TmpCdT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        ModalTmpCdT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdT');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] V[v;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VU[v;pUf;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VU');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsHidden_n_n_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] V[v;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, '>,>,V');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] U[v;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsShown_X()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] X[v;pXf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'X');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsShown_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] W[v;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsShown_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UU[v;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_4RowsShown_n_n_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] U[v;pUf;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,U');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpCdP_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..25;R25;C25;true;] V[v;R25..5;R25;R25;C25;] F[R5..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X) close[]', Locked = true;
    begin
        Seed(25, false, 'L,V,F');
        RunTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    [HandlerFunctions('HandleTmpCdP')]
    procedure Host_Modal_TmpCdP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] V[v;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        ModalTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    [HandlerFunctions('HandleTmpCdP')]
    procedure Host_Modal_TmpCdP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] U[v;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        ModalTmpCdP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpCdP');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] VU[v;pUf;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VU');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsHidden_n_n_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] V[v;F=><t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, '>,>,V');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pXf;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] val[]2Y next[R3;F=t3;R3;C3;]t val[]3Y rows[](2..3:R#;F=t#;R#;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'X');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsShown_W()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;pUt;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsShown_UU()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] UU[v;pUf;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_4RowsShown_n_n_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] >[R3;F=t3;R3;C3;true;] U[v;pUf;F=>t3;R3;N1=1;R4;N1=0;R3..1/N-1=-1;N-1=0;R3;F=t3;R3;C3;] val[]3Y next[R4;F=t4;R4;C4;]t val[]4X rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,U');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcT_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1..20/N1=1;R1;N-1=0;F=t1;R1;C1;] L[R20..25/N1=1;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24..5/N-1=-1;R25;F=t25;R25;C25;] F[R5..1/N-1=-1;N-1=0;F=t1;R1;C1;true;at1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..25:R#;F=t#;R#;C#;X) close[]', Locked = true;
    begin
        Seed(25, false, 'L,V,F');
        RunTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    [HandlerFunctions('HandleTmpDcT')]
    procedure Host_Modal_TmpDcT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        ModalTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    [HandlerFunctions('HandleTmpDcT')]
    procedure Host_Modal_TmpDcT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pUf;F=>t1;R1..4/N1=1;N1=0;R1;N-1=0;F=t1;R1;C1;] val[]1X next[R2;F=t2;R2;C2;]t val[]2Y rows[](1..1:R#;F=t#;R#;C#;X 2..3:R#;F=t#;R#;C#;Y 4..4:R#;F=t#;R#;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        ModalTmpDcT();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcT');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] V[v;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] VU[v;pUf;R1..4;R1;R1;C1;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, 'VU');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsHidden_n_n_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] V[v;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, false, '>,>,V');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] U[v;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsShown_X()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] X[v;pXf;R2;R3;R2;R2;C2;] val[]2Y next[R3;R3;C3;]t val[]3Y rows[](2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y) close[]', Locked = true;
    begin
        Seed(4, true, 'X');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsShown_W()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] W[v;pUt;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'W');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsShown_UU()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] UU[v;pUf;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, 'UU');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_4RowsShown_n_n_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] >[R2;R2;C2;true;] >[R3;R3;C3;true;] U[v;pUf;R3;R4..1;R3;R3;C3;] val[]3Y next[R4;R4;C4;]t val[]4X rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) close[]', Locked = true;
    begin
        Seed(4, true, '>,>,U');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    procedure Host_TmpDcP_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1..20;R1;R1;C1;] L[R20..25;R25;C25;true;] V[v;R25..5;R25;R25;C25;] F[R5..1;R1;C1;true;at1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X 5..5:R#;R5;C#;X 6..6:R#;R6;C#;X 7..7:R#;R7;C#;X 8..8:R#;R8;C#;X 9..9:R#;R9;C#;X 10..10:R#;R10;C#;X 11..11:R#;R11;C#;X 12..12:R#;R12;C#;X 13..13:R#;R13;C#;X 14..14:R#;R14;C#;X 15..15:R#;R15;C#;X 16..16:R#;R16;C#;X 17..17:R#;R17;C#;X 18..18:R#;R18;C#;X 19..19:R#;R19;C#;X 20..20:R#;R20;C#;X 21..21:R#;R21;C#;X 22..22:R#;R22;C#;X 23..23:R#;R23;C#;X 24..24:R#;R24;C#;X 25..25:R#;R25;C#;X) close[]', Locked = true;
    begin
        Seed(25, false, 'L,V,F');
        RunTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    [HandlerFunctions('HandleTmpDcP')]
    procedure Host_Modal_TmpDcP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] V[v;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, false, 'V');
        ModalTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    [Test]
    [HandlerFunctions('HandleTmpDcP')]
    procedure Host_Modal_TmpDcP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1..4;R1;R1;C1;] U[v;pUf;R1..4;R1;R1;C1;] val[]1X next[R2;R2;C2;]t val[]2Y rows[](1..1:R#;R1;C#;X 2..2:R#;R2;C#;Y 3..3:R#;R3;C#;Y 4..4:R#;R4;C#;X) ok[] close[]', Locked = true;
    begin
        Seed(4, true, 'U');
        ModalTmpDcP();
        Assert.AreEqual(Expected, Log.GetAll(), 'TmpDcP');
    end;

    local procedure UseCdT(var Host: TestPage "LT PRW Host CdT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunCdT()
    var
        Host: TestPage "LT PRW Host CdT";
    begin
        Host.OpenEdit();
        UseCdT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseDcT(var Host: TestPage "LT PRW Host DcT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunDcT()
    var
        Host: TestPage "LT PRW Host DcT";
    begin
        Host.OpenEdit();
        UseDcT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseTmpLfT(var Host: TestPage "LT PRW Host TmpLfT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunTmpLfT()
    var
        Host: TestPage "LT PRW Host TmpLfT";
    begin
        Host.OpenEdit();
        UseTmpLfT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalTmpLfT()
    var
        Host: Page "LT PRW Host TmpLfT";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleTmpLfT(var Host: TestPage "LT PRW Host TmpLfT")
    begin
        UseTmpLfT(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseTmpLfP(var Host: TestPage "LT PRW Host TmpLfP")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunTmpLfP()
    var
        Host: TestPage "LT PRW Host TmpLfP";
    begin
        Host.OpenEdit();
        UseTmpLfP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalTmpLfP()
    var
        Host: Page "LT PRW Host TmpLfP";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleTmpLfP(var Host: TestPage "LT PRW Host TmpLfP")
    begin
        UseTmpLfP(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseTmpCdT(var Host: TestPage "LT PRW Host TmpCdT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunTmpCdT()
    var
        Host: TestPage "LT PRW Host TmpCdT";
    begin
        Host.OpenEdit();
        UseTmpCdT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalTmpCdT()
    var
        Host: Page "LT PRW Host TmpCdT";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleTmpCdT(var Host: TestPage "LT PRW Host TmpCdT")
    begin
        UseTmpCdT(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseTmpCdP(var Host: TestPage "LT PRW Host TmpCdP")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunTmpCdP()
    var
        Host: TestPage "LT PRW Host TmpCdP";
    begin
        Host.OpenEdit();
        UseTmpCdP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalTmpCdP()
    var
        Host: Page "LT PRW Host TmpCdP";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleTmpCdP(var Host: TestPage "LT PRW Host TmpCdP")
    begin
        UseTmpCdP(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseTmpDcT(var Host: TestPage "LT PRW Host TmpDcT")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunTmpDcT()
    var
        Host: TestPage "LT PRW Host TmpDcT";
    begin
        Host.OpenEdit();
        UseTmpDcT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalTmpDcT()
    var
        Host: Page "LT PRW Host TmpDcT";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleTmpDcT(var Host: TestPage "LT PRW Host TmpDcT")
    begin
        UseTmpDcT(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure UseTmpDcP(var Host: TestPage "LT PRW Host TmpDcP")
    var
        S: Text;
        Group: Text;
        Rows: Text;
        First: Text;
        Last: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'N':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Next() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'K':
                    Log.Add(Format(Host.Lines.GoToKey('A', Log.GetRows()), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 100) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value() + Host.Lines.Kind.Value());
        // Every row from First. Rows after each other with the same triggers are one entry.
        N := 0;
        if Host.Lines.First() then
            repeat
                N += 1;
                S := Log.TakeRow(Host.Lines.LineNo.Value()) + Host.Lines.Kind.Value();
                if S <> Group then begin
                    if Group <> '' then
                        Rows += First + '..' + Last + ':' + Group + ' ';
                    Group := S;
                    First := Host.Lines.LineNo.Value();
                end;
                Last := Host.Lines.LineNo.Value();
            until (N >= Log.GetRows()) or not Host.Lines.Next();
        if Group <> '' then
            Rows += First + '..' + Last + ':' + Group;
        Log.Answer('rows', '(' + Rows + ')');
    end;

    local procedure RunTmpDcP()
    var
        Host: TestPage "LT PRW Host TmpDcP";
    begin
        Host.OpenEdit();
        UseTmpDcP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure ModalTmpDcP()
    var
        Host: Page "LT PRW Host TmpDcP";
    begin
        Host.RunModal();
        Log.Take('close');
    end;

    [ModalPageHandler]
    procedure HandleTmpDcP(var Host: TestPage "LT PRW Host TmpDcP")
    begin
        UseTmpDcP(Host);
        Host.OK().Invoke();
        Log.Take('ok');
    end;
}
