// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
// Scope: in-scope
// Fixtures used: own tables, pages and a log codeunit (LT PRV); Assert.
// Question: when does a part read its rows again because of the OnValidate of a control on its host?
// What BC does (BC 28.5):
//   - The host's OnValidate that turns the part's Visible expression from false to true makes the part read again at the end of
//     the validate: OnFindRecord('=><') from the row the part stands on, the whole window, then OnAfterGetCurrRecord. A filter
//     that a procedure of the part set on Rec before that read is gone.
//   - A procedure of the part that runs the part's CurrPage.Update makes it read again with OnFindRecord('=>') and with the
//     filter the procedure set on Rec; a part that stands on no row is asked '=><'. A hidden part does this too.
//   - Both in one validate: first the read of the Visible turn, then the read of the Update.
//   - CurrPage.Update of the host reads the part again without the filter the procedure set.
//   - A call of a part procedure alone, a filter set on the part's Rec, a move of its Rec, or a turn from true to false: no read.
//   - A part whose OnFindRecord returns false runs OnAfterGetCurrRecord on the blank row: once after OpenEdit, twice in a host
//     that runs modal.
// Test names: <Full|Plain|Modal|RecBound>_<rows>Rows<Shown|Hidden>[Guarded]_<steps>.
//   Full = the part has OnFindRecord and OnNextRecord, Plain = it has neither, Modal = the host runs with RunModal,
//   RecBound = the step is typed in a control on the host's record. Shown/Hidden = the part's Visible expression at the open.
//   Guarded = OnFindRecord returns false until a procedure sets a flag.
//   A step is a text typed in the host's control; each letter does one thing in its OnValidate, in this order: V Visible true,
//   H Visible false, P call an empty procedure of the part, G set the flag, F set a filter on the part's Rec, X filter and
//   Update(false), Y filter and Update(true), U Update(false), M FindLast on the part's Rec, Z the host's Update(false), N nothing.
//   n = the test calls Next() on the part, L = Last().
//   TwoParts = the host has two parts, Lines (a link on a field outside the primary key, SaveValues, SourceTableView, a
//   filter set in OnOpenPage that hides line 3; its items start with s) and Others (as Full), shown at the open when Lines is hidden. There W shows and K hides Others, O is Update(false)
//   of Others, Q Update(false) of Others and then of Lines.
//   Editable = the part is editable (new = OnNewRecord). In all other tests it has Editable = false.
// Expected text: one item per step, name[triggers]. F = OnFindRecord (which, result, line), N = OnNextRecord (steps=result),
//   R = OnAfterGetRecord, C = OnAfterGetCurrRecord, hC = the host's OnAfterGetCurrRecord, v = OnValidate, p.. = part procedure.
// BC versions: 27, 28, 29

table 72700 "LT PRV Head"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 72701 "LT PRV Line"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Head; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Kind; Code[10]) { }
        field(4; "Belongs To"; Code[20]) { }
    }
    keys { key(PK; Head, "Line No.") { Clustered = true; } key(No; "Line No.") { } key(ByKind; Kind) { } }
}

codeunit 72705 "LT PRV Log"
{
    SingleInstance = true;

    var
        Current: Text;
        All: Text;
        Steps: Text;
        Show: Boolean;
        Guarded: Boolean;

    procedure Start(NewShow: Boolean; NewGuarded: Boolean; NewSteps: Text)
    begin
        Current := '';
        All := '';
        Show := NewShow;
        Guarded := NewGuarded;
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
        All += Name + '[' + Current + ']' + Value + ' ';
        Current := '';
    end;

    procedure GetAll(): Text
    begin
        exit(All.TrimEnd());
    end;

    procedure GetShow(): Boolean
    begin
        exit(Show);
    end;

    procedure IsGuarded(): Boolean
    begin
        exit(Guarded);
    end;

    procedure GetSteps(): Text
    begin
        exit(Steps);
    end;
}

// local object: the row triggers of the part are what the tests read.
page 72713 "LT PRV Part T"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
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
        Log: Codeunit "LT PRV Log";
        Flag: Boolean;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if Log.IsGuarded() and not Flag then begin
            Log.Add('F' + Which + 'off');
            exit(false);
        end;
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

    procedure Nothing()
    begin
        Log.Add('p');
    end;

    procedure SetFlag()
    begin
        Flag := true;
        Log.Add('pG');
    end;

    procedure FilterRec()
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pF');
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pFU');
        CurrPage.Update(Save);
    end;

    procedure UpdatePart()
    begin
        Log.Add('pU');
        CurrPage.Update(false);
    end;

    procedure MoveLast()
    begin
        if Rec.FindLast() then;
        Log.Add('pM' + Format(Rec."Line No."));
    end;

    procedure SortDown()
    begin
        Rec.Ascending(false);
        Log.Add('pA' + Format(Rec."Line No."));
    end;

    procedure SortKind()
    begin
        Rec.SetCurrentKey(Kind);
        Log.Add('pK' + Format(Rec."Line No."));
    end;

    procedure MarkOnly()
    begin
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        Log.Add('pO' + Format(Rec."Line No."));
    end;
}

// local object: the row triggers of the part are what the tests read.
page 72714 "LT PRV Part P"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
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
        Log: Codeunit "LT PRV Log";
        Flag: Boolean;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
    end;

    procedure Nothing()
    begin
        Log.Add('p');
    end;

    procedure SetFlag()
    begin
        Flag := true;
        Log.Add('pG');
    end;

    procedure FilterRec()
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pF');
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pFU');
        CurrPage.Update(Save);
    end;

    procedure UpdatePart()
    begin
        Log.Add('pU');
        CurrPage.Update(false);
    end;

    procedure MoveLast()
    begin
        if Rec.FindLast() then;
        Log.Add('pM' + Format(Rec."Line No."));
    end;

    procedure SortDown()
    begin
        Rec.Ascending(false);
        Log.Add('pA' + Format(Rec."Line No."));
    end;

    procedure SortKind()
    begin
        Rec.SetCurrentKey(Kind);
        Log.Add('pK' + Format(Rec."Line No."));
    end;

    procedure MarkOnly()
    begin
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        Log.Add('pO' + Format(Rec."Line No."));
    end;
}

// local object: the row triggers of the part are what the tests read.
page 72722 "LT PRV Part S"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
    Editable = false;
    SourceTableView = sorting("Line No.");
    SaveValues = true;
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
        Log: Codeunit "LT PRV Log";
        Flag: Boolean;

    trigger OnOpenPage()
    begin
        Rec.SetFilter("Line No.", '<>3');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if Log.IsGuarded() and not Flag then begin
            Log.Add('sF' + Which + 'off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('sF' + Which + Format(Found, 0, 9).Substring(1, 1) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('sN' + Format(Steps) + '=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('sR' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('sC' + Format(Rec."Line No."));
    end;

    procedure Nothing()
    begin
        Log.Add('sp');
    end;

    procedure SetFlag()
    begin
        Flag := true;
        Log.Add('spG');
    end;

    procedure FilterRec()
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('spF');
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('spFU');
        CurrPage.Update(Save);
    end;

    procedure UpdatePart()
    begin
        Log.Add('spU');
        CurrPage.Update(false);
    end;

    procedure MoveLast()
    begin
        if Rec.FindLast() then;
        Log.Add('spM' + Format(Rec."Line No."));
    end;
}

// local object: the row triggers of the part are what the tests read.
page 72724 "LT PRV Part E"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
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
        Log: Codeunit "LT PRV Log";
        Flag: Boolean;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if Log.IsGuarded() and not Flag then begin
            Log.Add('F' + Which + 'off');
            exit(false);
        end;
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

    procedure Nothing()
    begin
        Log.Add('p');
    end;

    procedure SetFlag()
    begin
        Flag := true;
        Log.Add('pG');
    end;

    procedure FilterRec()
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pF');
    end;

    procedure FilterAndUpdate(Save: Boolean)
    begin
        Rec.SetRange(Kind, 'Y');
        Log.Add('pFU');
        CurrPage.Update(Save);
    end;

    procedure UpdatePart()
    begin
        Log.Add('pU');
        CurrPage.Update(false);
    end;

    procedure MoveLast()
    begin
        if Rec.FindLast() then;
        Log.Add('pM' + Format(Rec."Line No."));
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72715 "LT PRV Host LfT"
{
    PageType = ListPlus;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72716 "LT PRV Host LuT"
{
    PageType = ListPlus;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part T") { ApplicationArea = All; Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72717 "LT PRV Host LcT"
{
    PageType = ListPlus;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part T") { ApplicationArea = All; SubPageLink = Head = const('A'); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72718 "LT PRV Host CfT"
{
    PageType = Card;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72719 "LT PRV Host DfT"
{
    PageType = Document;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72720 "LT PRV Host LfP"
{
    PageType = ListPlus;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72721 "LT PRV Host CfP"
{
    PageType = Card;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: the page type and the link of the host are what the tests compare.
page 72726 "LT PRV Host LfE"
{
    PageType = ListPlus;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part E") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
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
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('P') then
            CurrPage.Lines.Page.Nothing();
        if What.Contains('G') then
            CurrPage.Lines.Page.SetFlag();
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('Y') then
            CurrPage.Lines.Page.FilterAndUpdate(true);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Z') then
            CurrPage.Update(false);
    end;
}

// local object: two parts, one with SaveValues and a link on a field outside the primary key, are what the tests compare.
page 72723 "LT PRV Host Two"
{
    PageType = ListPlus;
    SourceTable = "LT PRV Head";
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
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('v'); Step(Rec.Name); end; }
            }
            part(Lines; "LT PRV Part S") { ApplicationArea = All; SubPageLink = "Belongs To" = field("No."); Visible = ShowLines; }
            part(Others; "LT PRV Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowOthers; }
        }
    }

    var
        Log: Codeunit "LT PRV Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        ShowOthers: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        ShowOthers := not ShowLines;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    begin
        if What.Contains('V') then
            ShowLines := true;
        if What.Contains('H') then
            ShowLines := false;
        if What.Contains('W') then
            ShowOthers := true;
        if What.Contains('K') then
            ShowOthers := false;
        if What.Contains('F') then
            CurrPage.Lines.Page.FilterRec();
        if What.Contains('X') then
            CurrPage.Lines.Page.FilterAndUpdate(false);
        if What.Contains('U') then
            CurrPage.Lines.Page.UpdatePart();
        if What.Contains('O') then
            CurrPage.Others.Page.UpdatePart();
        if What.Contains('M') then
            CurrPage.Lines.Page.MoveLast();
        if What.Contains('Q') then begin
            CurrPage.Others.Page.UpdatePart();
            CurrPage.Lines.Page.UpdatePart();
        end;
    end;
}

codeunit 72706 "LT PRV Part Reads Again Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT PRV Log";
        Assert: Codeunit Assert;

    local procedure Seed(Rows: Integer; Show: Boolean; Guarded: Boolean; Steps: Text)
    var
        Head: Record "LT PRV Head";
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'A';
        Head.Insert();
        for I := 1 to Rows do begin
            Line.Head := 'A';
            Line."Belongs To" := 'A';
            Line."Line No." := I;
            if I in [2, 3] then
                Line.Kind := 'Y'
            else
                Line.Kind := 'X';
            Line.Insert();
        end;
        Log.Start(Show, Guarded, Steps);
    end;

    local procedure RunEdit(Hosts: Text; RecBound: Boolean; Rows: Integer; Show: Boolean; Guarded: Boolean; Steps: Text; Expected: Text)
    var
        Host: Text;
    begin
        foreach Host in Hosts.Split(',') do begin
            Seed(Rows, Show, Guarded, Steps);
            case Host of
                'LfT':
                    RunLfT(RecBound);
                'LuT':
                    RunLuT(RecBound);
                'LcT':
                    RunLcT(RecBound);
                'CfT':
                    RunCfT(RecBound);
                'DfT':
                    RunDfT(RecBound);
                'LfP':
                    RunLfP(RecBound);
                'CfP':
                    RunCfP(RecBound);
                'LfE':
                    RunLfE(RecBound);
                'Two':
                    RunTwo(RecBound);
            end;
            Assert.AreEqual(Expected, Log.GetAll(), Host);
        end;
    end;

    [Test]
    procedure Full_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, 'X', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_Y()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] Y[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, 'Y', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, 'U', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_M()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;pM4;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, 'M', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_FZ()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] FZ[v;pF;hC;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, 'FZ', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] H[v;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, 'H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_n_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, '>,X', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_n_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] U[v;pU;F=>t2;R2;N1=1;R3;N1=1;R4;N1=0;R2;N-1=-1;R1;N-1=0;R2;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, '>,U', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_n_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] H[v;] V[v;F=><t2;R2;N1=1;R3;N1=1;R4;N1=0;R2;N-1=-1;R1;N-1=0;R2;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, false, '>,H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]f val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'X', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'V', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VP()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VP[v;p;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'VP', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VF()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VF[v;pF;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'VF', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VX()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VX[v;pFU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'VX', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VU[v;pU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'VU', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VZ()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VZ[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;hC;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'VZ', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_V_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] H[v;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, false, 'V,H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_G()
    var
        Expected: Label 'open[hC;F=><off;C0;] G[v;pG;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, true, 'G', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_GU()
    var
        Expected: Label 'open[hC;F=><off;C0;] GU[v;pG;pU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, true, true, 'GU', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_V()
    var
        Expected: Label 'open[hC;F=><off;C0;] V[v;F=><off;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, true, 'V', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_VG()
    var
        Expected: Label 'open[hC;F=><off;C0;] VG[v;pG;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, true, 'VG', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_VG_H_V()
    var
        Expected: Label 'open[hC;F=><off;C0;] VG[v;pG;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] H[v;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT,LuT,LcT,CfT,DfT', false, 4, false, true, 'VG,H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_N()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'N', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_P()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] P[v;p;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'P', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'F', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_H()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] H[v;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'H', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_HP()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] HP[v;p;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'HP', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_HF()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] HF[v;pF;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'HF', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_PZ()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] PZ[v;p;hC;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'PZ', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_Z()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] Z[v;hC;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'Z', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_F_P()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] P[v;p;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'F,P', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_N()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'N', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'F', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_V_P()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] P[v;p;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'V,P', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_F_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'F,V', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_P()
    var
        Expected: Label 'open[hC;F=><off;C0;] P[v;p;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, true, 'P', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_H_VG()
    var
        Expected: Label 'open[hC;F=><off;C0;] H[v;] VG[v;pG;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, true, 'H,VG', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_G()
    var
        Expected: Label 'open[hC;F=><off;C0;] G[v;pG;] vis[]f val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, true, 'G', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_G_V()
    var
        Expected: Label 'open[hC;F=><off;C0;] G[v;pG;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, true, 'G,V', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_V_G()
    var
        Expected: Label 'open[hC;F=><off;C0;] V[v;F=><off;C0;] G[v;pG;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, true, 'V,G', Expected);
    end;

    [Test]
    procedure Full_0RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><f0;C0;] V[v;F=><f0;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 0, false, false, 'V', Expected);
    end;

    [Test]
    procedure Full_0RowsShown_U()
    var
        Expected: Label 'open[hC;F=><f0;C0;] U[v;pU;F=><f0;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 0, true, false, 'U', Expected);
    end;

    [Test]
    procedure Full_0RowsShown_X()
    var
        Expected: Label 'open[hC;F=><f0;C0;] X[v;pFU;F=><f0;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 0, true, false, 'X', Expected);
    end;

    [Test]
    procedure Full_1RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 1, false, false, 'V', Expected);
    end;

    [Test]
    procedure Full_1RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 1, true, false, 'U', Expected);
    end;

    [Test]
    procedure Full_1RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>f1;F=><f0;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 1, true, false, 'X', Expected);
    end;

    [Test]
    procedure Full_2RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 2, false, false, 'V', Expected);
    end;

    [Test]
    procedure Full_2RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 2, true, false, 'U', Expected);
    end;

    [Test]
    procedure Full_2RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=0;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 2, true, false, 'X', Expected);
    end;

    [Test]
    procedure Full_2RowsHidden_L_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R2;F=t2;R2;C2;true;] V[v;F=><t2;R2;N1=0;N-1=-1;R1;N-1=0;R2;F=t2;R2;C2;] vis[]t val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 2, false, false, 'L,V', Expected);
    end;

    [Test]
    procedure Full_2RowsShown_L_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R2;F=t2;R2;C2;true;] U[v;pU;F=>t2;R2;N1=0;N-1=-1;R1;N-1=0;R2;F=t2;R2;C2;] vis[]t val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 2, true, false, 'L,U', Expected);
    end;

    [Test]
    procedure Full_3RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 3, true, false, 'X', Expected);
    end;

    [Test]
    procedure Full_25RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 25, false, false, 'V', Expected);
    end;

    [Test]
    procedure Full_25RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 25, true, false, 'U', Expected);
    end;

    [Test]
    procedure Full_25RowsHidden_L_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] vis[]t val[]25 next[]f val[]25 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 25, false, false, 'L,V', Expected);
    end;

    [Test]
    procedure Full_25RowsShown_L_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] U[v;pU;F=>t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] vis[]t val[]25 next[]f val[]25 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 25, true, false, 'L,U', Expected);
    end;

    [Test]
    procedure Full_45RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 45, false, false, 'V', Expected);
    end;

    [Test]
    procedure Full_45RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 45, true, false, 'U', Expected);
    end;

    [Test]
    procedure Full_45RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 45, true, false, 'X', Expected);
    end;

    [Test]
    procedure Full_45RowsHidden_L_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=1;R26;N1=1;R27;N1=1;R28;N1=1;R29;N1=1;R30;N1=1;R31;N1=1;R32;N1=1;R33;N1=1;R34;N1=1;R35;N1=1;R36;N1=1;R37;N1=1;R38;N1=1;R39;N1=1;R40;N1=1;R41;N1=1;R42;N1=1;R43;N1=1;R44;N1=1;R45;N1=0;F=t45;R45;C45;true;] V[v;F=><t45;R45;N1=0;N-1=-1;R44;N-1=-1;R43;N-1=-1;R42;N-1=-1;R41;N-1=-1;R40;N-1=-1;R39;N-1=-1;R38;N-1=-1;R37;N-1=-1;R36;N-1=-1;R35;N-1=-1;R34;N-1=-1;R33;N-1=-1;R32;N-1=-1;R31;N-1=-1;R30;N-1=-1;R29;N-1=-1;R28;N-1=-1;R27;N-1=-1;R26;N-1=-1;R25;R45;F=t45;R45;C45;] vis[]t val[]45 next[]f val[]45 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 45, false, false, 'L,V', Expected);
    end;

    [Test]
    procedure Full_45RowsShown_L_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=1;R26;N1=1;R27;N1=1;R28;N1=1;R29;N1=1;R30;N1=1;R31;N1=1;R32;N1=1;R33;N1=1;R34;N1=1;R35;N1=1;R36;N1=1;R37;N1=1;R38;N1=1;R39;N1=1;R40;N1=1;R41;N1=1;R42;N1=1;R43;N1=1;R44;N1=1;R45;N1=0;F=t45;R45;C45;true;] U[v;pU;F=>t45;R45;N1=0;N-1=-1;R44;N-1=-1;R43;N-1=-1;R42;N-1=-1;R41;N-1=-1;R40;N-1=-1;R39;N-1=-1;R38;N-1=-1;R37;N-1=-1;R36;N-1=-1;R35;N-1=-1;R34;N-1=-1;R33;N-1=-1;R32;N-1=-1;R31;N-1=-1;R30;N-1=-1;R29;N-1=-1;R28;N-1=-1;R27;N-1=-1;R26;N-1=-1;R25;R45;F=t45;R45;C45;] vis[]t val[]45 next[]f val[]45 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 45, true, false, 'L,U', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_X_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] V[v;F=><t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'X,V', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VX_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VX[v;pFU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] H[v;] V[v;F=><t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'VX,H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_X_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] H[v;] V[v;F=><t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'X,H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_F_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] U[v;pU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]f val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'F,U', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_F_VU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] VU[v;pU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'F,VU', Expected);
    end;

    [Test]
    procedure Full_4RowsHidden_VF_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VF[v;pF;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, false, 'VF,U', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_F_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;pF;] U[v;pU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'F,U', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_UX()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] UX[v;pFU;pU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'UX', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_X_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] U[v;pU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'X,U', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_X_P()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] P[v;p;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'X,P', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_X_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] F[v;pF;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'X,F', Expected);
    end;

    [Test]
    procedure Full_4RowsShown_X_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] H[v;] V[v;F=><t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, false, 'X,H,V', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_U()
    var
        Expected: Label 'open[hC;F=><off;C0;] U[v;pU;F=><off;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, true, 'U', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_X()
    var
        Expected: Label 'open[hC;F=><off;C0;] X[v;pFU;F=><off;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, true, 'X', Expected);
    end;

    [Test]
    procedure Full_4RowsShownGuarded_G_U()
    var
        Expected: Label 'open[hC;F=><off;C0;] G[v;pG;] U[v;pU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, true, true, 'G,U', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_U()
    var
        Expected: Label 'open[hC;F=><off;C0;] U[v;pU;F=><off;C0;] vis[]f val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, true, 'U', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_VU()
    var
        Expected: Label 'open[hC;F=><off;C0;] VU[v;pU;F=><off;C0;F=><off;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, true, 'VU', Expected);
    end;

    [Test]
    procedure Full_4RowsHiddenGuarded_G_U()
    var
        Expected: Label 'open[hC;F=><off;C0;] G[v;pG;] U[v;pU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', false, 4, false, true, 'G,U', Expected);
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 ok[] closed[]', Locked = true;
    begin
        Seed(4, true, false, 'X');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 ok[] closed[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 ok[] closed[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsHidden_VX()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VX[v;pFU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 ok[] closed[]', Locked = true;
    begin
        Seed(4, false, false, 'VX');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsShownGuarded_GU()
    var
        Expected: Label 'open[hC;F=><off;C0;C0;] GU[v;pG;pU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 ok[] closed[]', Locked = true;
    begin
        Seed(4, true, true, 'GU');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsHiddenGuarded_V()
    var
        Expected: Label 'open[hC;F=><off;C0;C0;] V[v;F=><off;C0;C0;] vis[]t val[] next[]f val[] ok[] closed[]', Locked = true;
    begin
        Seed(4, false, true, 'V');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    [HandlerFunctions('HandleHostLfT')]
    procedure Modal_4RowsHiddenGuarded_VG()
    var
        Expected: Label 'open[hC;F=><off;C0;C0;] VG[v;pG;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 ok[] closed[]', Locked = true;
    begin
        Seed(4, false, true, 'VG');
        RunModalLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'modal');
    end;

    [Test]
    procedure RecBound_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfT', true, 4, true, false, 'X', Expected);
    end;

    [Test]
    procedure RecBound_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', true, 4, false, false, 'V', Expected);
    end;

    [Test]
    procedure RecBound_4RowsHidden_VP()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VP[v;p;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', true, 4, false, false, 'VP', Expected);
    end;

    [Test]
    procedure RecBound_4RowsHiddenGuarded_VG()
    var
        Expected: Label 'open[hC;F=><off;C0;] VG[v;pG;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfT', true, 4, false, true, 'VG', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_P()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] P[v;p;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'P', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] F[v;pF;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'F', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_X()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'X', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_Y()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] Y[v;pFU;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'Y', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'U', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_M()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] M[v;pM4;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'M', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_FZ()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] FZ[v;pF;hC;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'FZ', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] H[v;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'H,V', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_n_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] >[R2;R2;C2;true;] U[v;pU;R2;R3;R4;R2;R1;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, '>,U', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_n_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] >[R2;R2;C2;true;] H[v;] V[v;R2;R3;R4;R2;R1;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, '>,H,V', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_X()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] vis[]f val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'X', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'V', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_VF()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] VF[v;pF;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'VF', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_VX()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] VX[v;pFU;R1;R2;R3;R4;R1;R1;C1;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'VX', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_VU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] VU[v;pU;R1;R2;R3;R4;R1;R1;C1;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'VU', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_VZ()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] VZ[v;R1;R2;R3;R4;R1;R1;C1;hC;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'VZ', Expected);
    end;

    [Test]
    procedure Plain_0RowsHidden_V()
    var
        Expected: Label 'open[hC;C0;] V[v;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 0, false, false, 'V', Expected);
    end;

    [Test]
    procedure Plain_0RowsShown_U()
    var
        Expected: Label 'open[hC;C0;] U[v;pU;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 0, true, false, 'U', Expected);
    end;

    [Test]
    procedure Plain_0RowsShown_X()
    var
        Expected: Label 'open[hC;C0;] X[v;pFU;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 0, true, false, 'X', Expected);
    end;

    [Test]
    procedure Plain_1RowsShown_X()
    var
        Expected: Label 'open[hC;R1;R1;C1;] X[v;pFU;C0;] vis[]t val[] next[]f val[] close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 1, true, false, 'X', Expected);
    end;

    [Test]
    procedure Plain_2RowsShown_L_U()
    var
        Expected: Label 'open[hC;R1;R2;R1;R1;C1;] L[R2;R2;C2;true;] U[v;pU;R2;R1;R2;R2;C2;] vis[]t val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 2, true, false, 'L,U', Expected);
    end;

    [Test]
    procedure Plain_25RowsHidden_L_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] V[v;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] vis[]t val[]25 next[]f val[]25 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 25, false, false, 'L,V', Expected);
    end;

    [Test]
    procedure Plain_45RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] V[v;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 45, false, false, 'V', Expected);
    end;

    [Test]
    procedure Plain_45RowsShown_L_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R26;R27;R28;R29;R30;R31;R32;R33;R34;R35;R36;R37;R38;R39;R40;R41;R42;R43;R44;R45;R45;C45;true;] U[v;pU;R45;R44;R43;R42;R41;R40;R39;R38;R37;R36;R35;R34;R33;R32;R31;R30;R29;R28;R27;R26;R25;R45;R45;C45;] vis[]t val[]45 next[]f val[]45 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 45, true, false, 'L,U', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_X_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] V[v;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'X,V', Expected);
    end;

    [Test]
    procedure Plain_4RowsHidden_F_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] F[v;pF;] U[v;pU;R2;R3;R2;R2;C2;] vis[]f val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, false, false, 'F,U', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_X_P()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] P[v;p;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'X,P', Expected);
    end;

    [Test]
    procedure Plain_4RowsShown_UX()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] UX[v;pFU;pU;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfP,CfP', false, 4, true, false, 'UX', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_V()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'V', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VK()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VK[v;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VK', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VX()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VX[v;spFU;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;sR1;sF=>t2;sR2;sN1=0;sN-1=0;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VX', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VU()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VU[v;spU;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;sR1;sF=>t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VU', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VF()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VF[v;spF;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VF', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VW()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VW[v;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VW', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VWUO()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VWUO[v;spU;pU;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;sR1;sF=>t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VWUO', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_X()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;spFU;sR1;sF=>t2;sR2;sN1=0;sN-1=0;sR2;sF=t2;sR2;sC2;] vis[]f val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'X', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_U()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;spU;sR1;sF=>t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]f val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'U', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_n_U()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[sR2;sR2;sF=t2;sR2;sC2;true;] U[v;spU;sR2;sF=>t2;sR2;sN1=1;sR4;sN1=0;sR2;sN-1=-1;sR1;sN-1=0;sR2;sR2;sF=t2;sR2;sC2;] vis[]f val[]2 next[sR4;sR4;sF=t4;sR4;sC4;]t val[]4 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, '>,U', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_n_H_V()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[sR2;sR2;sF=t2;sR2;sC2;true;] H[v;] V[v;sF=><t2;sR2;sN1=1;sR4;sN1=0;sR2;sN-1=-1;sR1;sN-1=0;sR2;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[sR4;sR4;sF=t4;sR4;sC4;]t val[]4 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, '>,H,V', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_V_n_H_V()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] >[sR2;sR2;sF=t2;sR2;sC2;true;] H[v;] V[v;sF=><t2;sR2;sN1=1;sR4;sN1=0;sR2;sN-1=-1;sR1;sN-1=0;sR2;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[sR4;sR4;sF=t4;sR4;sC4;]t val[]4 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'V,>,H,V', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_F_V()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] F[v;spF;] V[v;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'F,V', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_N()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]f val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'N', Expected);
    end;

    [Test]
    procedure TwoParts_LinesHidden_VOK()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VOK[v;pU;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, false, false, 'VOK', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_W()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] W[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'W', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_HW()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] HW[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]f val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'HW', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_WU()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] WU[v;spU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;sR1;sF=>t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'WU', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_UO()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] UO[v;spU;pU;sR1;sF=>t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'UO', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_Q()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] Q[v;pU;spU;sR1;sF=>t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'Q', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_X()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;spFU;sR1;sF=>t2;sR2;sN1=0;sN-1=0;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[]f val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'X', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_M()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;spM4;] vis[]t val[]1 next[sR2;sR2;sF=t2;sR2;sC2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, 'M', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_n_U()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[sR2;sR2;sF=t2;sR2;sC2;true;] U[v;spU;sR2;sF=>t2;sR2;sN1=1;sR4;sN1=0;sR2;sN-1=-1;sR1;sN-1=0;sR2;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[sR4;sR4;sF=t4;sR4;sC4;]t val[]4 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, '>,U', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_n_H_V()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[sR2;sR2;sF=t2;sR2;sC2;true;] H[v;] V[v;sF=><t2;sR2;sN1=1;sR4;sN1=0;sR2;sN-1=-1;sR1;sN-1=0;sR2;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[sR4;sR4;sF=t4;sR4;sC4;]t val[]4 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, '>,H,V', Expected);
    end;

    [Test]
    procedure TwoParts_LinesShown_n_HW_V()
    var
        Expected: Label 'open[hC;sF=><t1;sR1;sN1=1;sR2;sN1=1;sR4;sN1=0;sR1;sN-1=0;sR1;sF=t1;sR1;sC1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[sR2;sR2;sF=t2;sR2;sC2;true;] HW[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;sF=><t2;sR2;sN1=1;sR4;sN1=0;sR2;sN-1=-1;sR1;sN-1=0;sR2;sR2;sF=t2;sR2;sC2;] vis[]t val[]2 next[sR4;sR4;sF=t4;sR4;sC4;]t val[]4 close[]', Locked = true;
    begin
        RunEdit('Two', false, 4, true, false, '>,HW,V', Expected);
    end;

    [Test]
    procedure Editable_0RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] V[v;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, false, false, 'V', Expected);
    end;

    [Test]
    procedure Editable_0RowsHidden_VF()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] VF[v;pF;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, false, false, 'VF', Expected);
    end;

    [Test]
    procedure Editable_0RowsHidden_VX()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] VX[v;pFU;F=><f0;new;C0;new;C0;new;C0;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, false, false, 'VX', Expected);
    end;

    [Test]
    procedure Editable_0RowsShown_U()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] U[v;pU;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, true, false, 'U', Expected);
    end;

    [Test]
    procedure Editable_0RowsShown_X()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] X[v;pFU;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, true, false, 'X', Expected);
    end;

    [Test]
    procedure Editable_0RowsShown_H_V()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] H[v;] V[v;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, true, false, 'H,V', Expected);
    end;

    [Test]
    procedure Editable_0RowsShown_M()
    var
        Expected: Label 'open[hC;F=><f0;new;C0;new;C0;new;C0;] M[v;pM0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 0, true, false, 'M', Expected);
    end;

    [Test]
    procedure Editable_1RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[new;C0;]t val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, false, false, 'V', Expected);
    end;

    [Test]
    procedure Editable_1RowsHidden_VF()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] VF[v;pF;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[new;C0;]t val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, false, false, 'VF', Expected);
    end;

    [Test]
    procedure Editable_1RowsHidden_VX()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] VX[v;pFU;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;F=>f1;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, false, false, 'VX', Expected);
    end;

    [Test]
    procedure Editable_1RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[new;C0;]t val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, true, false, 'U', Expected);
    end;

    [Test]
    procedure Editable_1RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>f1;F=><f0;new;C0;new;C0;new;C0;] vis[]t val[]0 next[]f val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, true, false, 'X', Expected);
    end;

    [Test]
    procedure Editable_1RowsShown_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] H[v;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[new;C0;]t val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, true, false, 'H,V', Expected);
    end;

    [Test]
    procedure Editable_1RowsShown_M()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] M[v;pM1;] vis[]t val[]1 next[new;C0;]t val[]0 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 1, true, false, 'M', Expected);
    end;

    [Test]
    procedure Editable_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, false, false, 'V', Expected);
    end;

    [Test]
    procedure Editable_4RowsHidden_VF()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VF[v;pF;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, false, false, 'VF', Expected);
    end;

    [Test]
    procedure Editable_4RowsHidden_VX()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VX[v;pFU;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, false, false, 'VX', Expected);
    end;

    [Test]
    procedure Editable_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, true, false, 'U', Expected);
    end;

    [Test]
    procedure Editable_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, true, false, 'X', Expected);
    end;

    [Test]
    procedure Editable_4RowsShown_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] H[v;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, true, false, 'H,V', Expected);
    end;

    [Test]
    procedure Editable_4RowsShown_M()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;pM4;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, true, false, 'M', Expected);
    end;

    [Test]
    procedure Editable_4RowsShown_n_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] U[v;pU;F=>t2;R2;N1=1;R3;N1=1;R4;N1=0;R2;N-1=-1;R1;N-1=0;R2;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, true, false, '>,U', Expected);
    end;

    [Test]
    procedure Editable_4RowsShown_n_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] >[R2;F=t2;R2;C2;true;] H[v;] V[v;F=><t2;R2;N1=1;R3;N1=1;R4;N1=0;R2;N-1=-1;R1;N-1=0;R2;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 close[]', Locked = true;
    begin
        RunEdit('LfE', false, 4, true, false, '>,H,V', Expected);
    end;

    local procedure RunLfT(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host LfT";
    begin
        Host.OpenEdit();
        UseLfT(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseLfT(var Host: TestPage "LT PRV Host LfT"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunLuT(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host LuT";
    begin
        Host.OpenEdit();
        UseLuT(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseLuT(var Host: TestPage "LT PRV Host LuT"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunLcT(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host LcT";
    begin
        Host.OpenEdit();
        UseLcT(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseLcT(var Host: TestPage "LT PRV Host LcT"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunCfT(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host CfT";
    begin
        Host.OpenEdit();
        UseCfT(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseCfT(var Host: TestPage "LT PRV Host CfT"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunDfT(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host DfT";
    begin
        Host.OpenEdit();
        UseDfT(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseDfT(var Host: TestPage "LT PRV Host DfT"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunLfP(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host LfP";
    begin
        Host.OpenEdit();
        UseLfP(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseLfP(var Host: TestPage "LT PRV Host LfP"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunCfP(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host CfP";
    begin
        Host.OpenEdit();
        UseCfP(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseCfP(var Host: TestPage "LT PRV Host CfP"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunLfE(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host LfE";
    begin
        Host.OpenEdit();
        UseLfE(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseLfE(var Host: TestPage "LT PRV Host LfE"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    local procedure RunTwo(RecBound: Boolean)
    var
        Host: TestPage "LT PRV Host Two";
    begin
        Host.OpenEdit();
        UseTwo(Host, RecBound);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseTwo(var Host: TestPage "LT PRV Host Two"; RecBound: Boolean)
    var
        S: Text;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case true of
                S = '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                S = 'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                RecBound:
                    Host.Name.SetValue(S);
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
    end;

    [ModalPageHandler]
    procedure HandleHostLfT(var Host: TestPage "LT PRV Host LfT")
    begin
        UseLfT(Host, false);
        Host.OK().Invoke();
        Log.Take('ok');
    end;

    local procedure RunModalLfT()
    var
        Head: Record "LT PRV Head";
        Host: Page "LT PRV Host LfT";
    begin
        Commit();
        Head.Get('A');
        Host.SetRecord(Head);
        Host.LookupMode(true);
        if Host.RunModal() = Action::LookupOK then;
        Log.Take('closed');
    end;
}
