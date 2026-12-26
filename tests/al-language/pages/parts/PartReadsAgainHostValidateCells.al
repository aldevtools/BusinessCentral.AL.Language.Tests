// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-visible-property
// Scope: in-scope
// Fixtures used: the tables, log codeunit and parts T and P of PartReadsAgainHostValidate.al; own parts and hosts; Assert.
// Question: what decides the part's read after a host control's OnValidate, beyond the shapes of PartReadsAgainHostValidate.al?
// What BC does (BC 28.5):
//   - A filter the test sets on the part stays for the read of a Visible turn and of the part's Update.
//   - First() and GoToKey of the first row reach row 1 after such a read. With 25 rows, Previous() from the last row
//     returns false on row 5 after it, and reaches row 1 without it.
//   - After a part procedure moved Rec, the Visible turn reads from Rec's row, and the part's Update from the row the test
//     stands on.
//   - The Visible turn drops a sort direction and a key that a part procedure set. The part's Update keeps both.
//     MarkedOnly stays in both. A descending SourceTableView stays.
//   - Rows of the part's table written in the same validate are read once.
//   - A host run with Page.Run, UpdatePropagation = Both and SubPageView read as a host opened with OpenEdit.
//   - A group around the part that turns visible makes the part read nothing, with or without its own Visible.
// Test names: <H1..H6>_[Trap_|Handler_]<host>_<rows>Rows<Shown|Hidden>_<steps>. H1 test filter, H2 long list, H3 moved Rec,
//   H4 direction, key and marks, H5 writes, H6 route and part control. A host ending in T has OnFindRecord and OnNextRecord,
//   one ending in P has neither. Dsc/Asc = SourceTableView descending/ascending. Grp = the part is in a group whose Visible
//   turns, GrpOwn = the part also has a Visible that stays true.
//   Steps as in PartReadsAgainHostValidate.al, run in the order written. Also: A Ascending(false), K SetCurrentKey(Kind),
//   O Mark and MarkedOnly on the part's Rec; i Insert line 9, m Modify line 2, d Delete line 2, a ModifyAll in the host.
//   A step of the test: f filters Line No. to 3.., c clears it, L Last, F First, B Previous until false, G GoToKey of row 1.
//   After the steps the test reads Visible, the value, Next, the value, then every row from First.
// BC versions: 27, 28, 29

// local object: the row triggers of the part are what the tests read.
// The cells codeunit has its own log and its own copies of the two parts that write it: a SingleInstance codeunit
// belongs to one test codeunit. Otherwise they equal "LT PRV Log", "LT PRV Part T" and "LT PRV Part P".
codeunit 83102 "LT PRV Cells Log"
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

page 83100 "LT PRV Cells Part T"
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
        Log: Codeunit "LT PRV Cells Log";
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

page 83101 "LT PRV Cells Part P"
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
        Log: Codeunit "LT PRV Cells Log";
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

page 83000 "LT PRV Part D"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
    Editable = false;
    SourceTableView = sorting(Head, "Line No.") order(descending);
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
        Log: Codeunit "LT PRV Cells Log";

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
page 83001 "LT PRV Part DP"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
    Editable = false;
    SourceTableView = sorting(Head, "Line No.") order(descending);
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
        Log: Codeunit "LT PRV Cells Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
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
page 83002 "LT PRV Part A"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
    Editable = false;
    SourceTableView = sorting(Head, "Line No.");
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
        Log: Codeunit "LT PRV Cells Log";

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
page 83003 "LT PRV Part AP"
{
    PageType = ListPart;
    SourceTable = "LT PRV Line";
    Editable = false;
    SourceTableView = sorting(Head, "Line No.");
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
        Log: Codeunit "LT PRV Cells Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No."));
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
// local object: the page type and the part control of the host are what the tests compare.
page 83004 "LT PRV Host MLfT"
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
            }
            part(Lines; "LT PRV Cells Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83005 "LT PRV Host MLfP"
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
            }
            part(Lines; "LT PRV Cells Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83006 "LT PRV Host MDscT"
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
            }
            part(Lines; "LT PRV Part D") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83007 "LT PRV Host MDscP"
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
            }
            part(Lines; "LT PRV Part DP") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83008 "LT PRV Host MAscT"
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
            }
            part(Lines; "LT PRV Part A") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83009 "LT PRV Host MAscP"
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
            }
            part(Lines; "LT PRV Part AP") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83010 "LT PRV Host MBothT"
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
            }
            part(Lines; "LT PRV Cells Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); UpdatePropagation = Both; Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83014 "LT PRV Host MBothP"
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
            }
            part(Lines; "LT PRV Cells Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); UpdatePropagation = Both; Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83019 "LT PRV Host MViewT"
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
            }
            part(Lines; "LT PRV Cells Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); SubPageView = where("Line No." = filter('<>2')); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83021 "LT PRV Host MViewP"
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
            }
            part(Lines; "LT PRV Cells Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); SubPageView = where("Line No." = filter('<>2')); Visible = ShowLines; }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83023 "LT PRV Host MGrpT"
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
            }
            group(Holder)
            {
                Visible = ShowLines;
                part(Lines; "LT PRV Cells Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); }
            }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83025 "LT PRV Host MGrpP"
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
            }
            group(Holder)
            {
                Visible = ShowLines;
                part(Lines; "LT PRV Cells Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); }
            }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83026 "LT PRV Host MGrpOwnT"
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
            }
            group(Holder)
            {
                Visible = ShowLines;
                part(Lines; "LT PRV Cells Part T") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = Always; }
            }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}
// local object: the page type and the part control of the host are what the tests compare.
page 83028 "LT PRV Host MGrpOwnP"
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
            }
            group(Holder)
            {
                Visible = ShowLines;
                part(Lines; "LT PRV Cells Part P") { ApplicationArea = All; SubPageLink = Head = field("No."); Visible = Always; }
            }
        }
    }

    var
        Log: Codeunit "LT PRV Cells Log";
        Ctl: Text[30];
        ShowLines: Boolean;
        Always: Boolean;

    trigger OnOpenPage()
    begin
        ShowLines := Log.GetShow();
        Always := true;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    local procedure Step(What: Text)
    var
        Line: Record "LT PRV Line";
        I: Integer;
    begin
        for I := 1 to StrLen(What) do
            case CopyStr(What, I, 1) of
                'V':
                    ShowLines := true;
                'H':
                    ShowLines := false;
                'X':
                    CurrPage.Lines.Page.FilterAndUpdate(false);
                'U':
                    CurrPage.Lines.Page.UpdatePart();
                'M':
                    CurrPage.Lines.Page.MoveLast();
                'A':
                    CurrPage.Lines.Page.SortDown();
                'K':
                    CurrPage.Lines.Page.SortKind();
                'O':
                    CurrPage.Lines.Page.MarkOnly();
                'i':
                    begin
                        Line.Head := 'A';
                        Line."Line No." := 9;
                        Line.Kind := 'X';
                        Line.Insert();
                    end;
                'm':
                    begin
                        Line.Get('A', 2);
                        Line.Kind := 'Z';
                        Line.Modify();
                    end;
                'd':
                    begin
                        Line.Get('A', 2);
                        Line.Delete();
                    end;
                'a':
                    begin
                        Line.SetRange(Head, 'A');
                        Line.ModifyAll(Kind, 'Z');
                    end;
            end;
    end;
}

// local object: the steps of the new hosts and their routes are what the tests compare.
codeunit 83000 "LT PRV Part Reads Cells Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT PRV Cells Log";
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

    [Test]
    procedure H1_LfT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsHidden_f_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] f[F-t3;R3;N1=1;R4;N1=0;R3;F=t3;R3;C3;] V[v;F=><t3;R3;N1=1;R4;N1=0;R3;N-1=0;F=t3;R3;C3;] vis[]t val[]3 next[R4;F=t4;R4;C4;]t val[]4 rows[R3;F=t3;R3;C3;R4;F=t4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'f,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsHidden_f_c_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] f[F-t3;R3;N1=1;R4;N1=0;R3;F=t3;R3;C3;] c[F-t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'f,c,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] H[v;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'H,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_f_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] f[F-t3;R3;N1=1;R4;N1=0;R3;F=t3;R3;C3;] H[v;] V[v;F=><t3;R3;N1=1;R4;N1=0;R3;N-1=0;F=t3;R3;C3;] vis[]t val[]3 next[R4;F=t4;R4;C4;]t val[]4 rows[R3;F=t3;R3;C3;R4;F=t4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'f,H,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_X_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] H[v;] V[v;F=><t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 rows[R2;F=t2;R2;C2;R3;F=t3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'X,H,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_X_f_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] f[F-t3;R3;N1=0;F=t3;R3;C3;] H[v;] V[v;F=><t3;R3;N1=0;N-1=0;F=t3;R3;C3;] vis[]t val[]3 next[]f val[]3 rows[]3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'X,f,H,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_f()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] f[F-t3;R3;N1=1;R4;N1=0;R3;F=t3;R3;C3;] vis[]t val[]3 next[R4;F=t4;R4;C4;]t val[]4 rows[R3;F=t3;R3;C3;R4;F=t4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'f');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_f_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] f[F-t3;R3;N1=1;R4;N1=0;R3;F=t3;R3;C3;] U[v;pU;F=>t3;R3;N1=1;R4;N1=0;R3;N-1=0;F=t3;R3;C3;] vis[]t val[]3 next[R4;F=t4;R4;C4;]t val[]4 rows[R3;F=t3;R3;C3;R4;F=t4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'f,U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] V[v;F=><t19;R19;N1=0;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R19;F=t19;R19;C19;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, false, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] U[v;pU;F=>t19;R19;N1=0;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R19;F=t19;R19;C19;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsShown_L_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] V[v;F=><t19;R19;N1=0;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R19;F=t19;R19;C19;] B[R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n18at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, false, false, 'L,V,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] U[v;pU;F=>t19;R19;N1=0;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R19;F=t19;R19;C19;] B[R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n18at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,U,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsShown_L_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] B[R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n18at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] V[v;F=><t19;R19;N1=0;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R19;F=t19;R19;C19;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, false, false, 'L,V,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] U[v;pU;F=>t19;R19;N1=0;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R19;F=t19;R19;C19;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,U,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_19RowsShown_L_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=0;R1;N-1=0;F=t1;R1;C1;] L[R19;F=t19;R19;C19;true;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] V[v;F=><t20;R20;N1=0;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R20;F=t20;R20;C20;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, false, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] U[v;pU;F=>t20;R20;N1=0;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R20;F=t20;R20;C20;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsShown_L_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] V[v;F=><t20;R20;N1=0;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R20;F=t20;R20;C20;] B[R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n19at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, false, false, 'L,V,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] U[v;pU;F=>t20;R20;N1=0;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R20;F=t20;R20;C20;] B[R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n19at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,U,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsShown_L_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] B[R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n19at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] V[v;F=><t20;R20;N1=0;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R20;F=t20;R20;C20;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, false, false, 'L,V,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] U[v;pU;F=>t20;R20;N1=0;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R20;F=t20;R20;C20;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,U,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_20RowsShown_L_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=0;R20;F=t20;R20;C20;true;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] V[v;F=><t21;R21;N1=0;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;R21;F=t21;R21;C21;] F[R1;N-1=0;R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, false, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] U[v;pU;F=>t21;R21;N1=0;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;R21;F=t21;R21;C21;] F[R1;N-1=0;R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsShown_L_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] V[v;F=><t21;R21;N1=0;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;R21;F=t21;R21;C21;] B[R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;N-1=0;n20at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, false, false, 'L,V,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] U[v;pU;F=>t21;R21;N1=0;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;R21;F=t21;R21;C21;] B[R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;N-1=0;n20at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,U,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsShown_L_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] B[R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n20at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] V[v;F=><t21;R21;N1=0;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;R21;F=t21;R21;C21;] G[R1;N-1=0;R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, false, false, 'L,V,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] U[v;pU;F=>t21;R21;N1=0;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;R21;F=t21;R21;C21;] G[R1;N-1=0;R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,U,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_21RowsShown_L_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=0;F=t21;R21;C21;true;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] F[R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, false, false, 'L,V,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] U[v;pU;F=>t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] F[R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,U,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsShown_L_F()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] F[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,F');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] B[R24;F=t24;R24;C24;R23;F=t23;R23;C23;R22;F=t22;R22;C22;R21;F=t21;R21;C21;R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;n20at5;] vis[]t val[]5 next[R6;F=t6;R6;C6;]t val[]6 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, false, false, 'L,V,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] U[v;pU;F=>t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] B[R24;F=t24;R24;C24;R23;F=t23;R23;C23;R22;F=t22;R22;C22;R21;F=t21;R21;C21;R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;n20at5;] vis[]t val[]5 next[R6;F=t6;R6;C6;]t val[]6 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,U,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsShown_L_B()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] B[R24;F=t24;R24;C24;R23;F=t23;R23;C23;R22;F=t22;R22;C22;R21;F=t21;R21;C21;R20;F=t20;R20;C20;R19;F=t19;R19;C19;R18;F=t18;R18;C18;R17;F=t17;R17;C17;R16;F=t16;R16;C16;R15;F=t15;R15;C15;R14;F=t14;R14;C14;R13;F=t13;R13;C13;R12;F=t12;R12;C12;R11;F=t11;R11;C11;R10;F=t10;R10;C10;R9;F=t9;R9;C9;R8;F=t8;R8;C8;R7;F=t7;R7;C7;R6;F=t6;R6;C6;R5;F=t5;R5;C5;R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;n24at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,B');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] V[v;F=><t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] G[R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, false, false, 'L,V,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] U[v;pU;F=>t25;R25;N1=0;N-1=-1;R24;N-1=-1;R23;N-1=-1;R22;N-1=-1;R21;N-1=-1;R20;N-1=-1;R19;N-1=-1;R18;N-1=-1;R17;N-1=-1;R16;N-1=-1;R15;N-1=-1;R14;N-1=-1;R13;N-1=-1;R12;N-1=-1;R11;N-1=-1;R10;N-1=-1;R9;N-1=-1;R8;N-1=-1;R7;N-1=-1;R6;N-1=-1;R5;R25;F=t25;R25;C25;] G[R5;N-1=-1;R4;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,U,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H2_LfT_25RowsShown_L_G()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R5;N1=1;R6;N1=1;R7;N1=1;R8;N1=1;R9;N1=1;R10;N1=1;R11;N1=1;R12;N1=1;R13;N1=1;R14;N1=1;R15;N1=1;R16;N1=1;R17;N1=1;R18;N1=1;R19;N1=1;R20;R1;N-1=0;F=t1;R1;C1;] L[R20;N1=1;R21;N1=1;R22;N1=1;R23;N1=1;R24;N1=1;R25;N1=0;F=t25;R25;C25;true;] G[R1;F=t1;R1;C1;true;at1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R5;F=t5;R5;C5;R6;F=t6;R6;C6;R7;F=t7;R7;C7;R8;F=t8;R8;C8;R9;F=t9;R9;C9;R10;F=t10;R10;C10;R11;F=t11;R11;C11;R12;F=t12;R12;C12;R13;F=t13;R13;C13;R14;F=t14;R14;C14;R15;F=t15;R15;C15;R16;F=t16;R16;C16;R17;F=t17;R17;C17;R18;F=t18;R18;C18;R19;F=t19;R19;C19;R20;F=t20;R20;C20;R21;F=t21;R21;C21;R22;F=t22;R22;C22;R23;F=t23;R23;C23;R24;F=t24;R24;C24;R25;F=t25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,G');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsHidden_M()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;pM4;] vis[]f val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'M');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsHidden_VM()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] VM[v;pM4;F=><t4;R4;N1=0;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R4;F=t4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'VM');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsHidden_MV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] MV[v;pM4;F=><t4;R4;N1=0;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R4;F=t4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'MV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsHidden_M_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;pM4;] V[v;F=><t4;R4;N1=0;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R4;F=t4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'M,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_MU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] MU[v;pM4;pU;R1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'MU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_UM()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] UM[v;pU;pM4;R1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'UM');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_M_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;pM4;] U[v;pU;R1;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'M,U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_X()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] X[v;pFU;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 rows[R2;F=t2;R2;C2;R3;F=t3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'X');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_MX()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] MX[v;pM4;pFU;R1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 rows[R2;F=t2;R2;C2;R3;F=t3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'MX');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_XM()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] XM[v;pFU;pM3;R1;F=>t2;R2;N1=1;R3;N1=0;R2;N-1=0;F=t2;R2;C2;] vis[]t val[]2 next[R3;F=t3;R3;C3;]t val[]3 rows[R2;F=t2;R2;C2;R3;F=t3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'XM');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H3_LfT_4RowsShown_M_H_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] M[v;pM4;] H[v;] V[v;F=><t4;R4;N1=0;N-1=-1;R3;N-1=-1;R2;N-1=-1;R1;N-1=0;R4;F=t4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'M,H,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsHidden_AV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] AV[v;pA1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'AV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsHidden_A_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] A[v;pA1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'A,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_AU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] AU[v;pA1;pU;F=<t1;R1;N1=0;N-1=-1;R2;N-1=-1;R3;N-1=-1;R4;N-1=0;R1;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'AU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_A_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] A[v;pA1;] U[v;pU;F=<t1;R1;N1=0;N-1=-1;R2;N-1=-1;R3;N-1=-1;R4;N-1=0;R1;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'A,U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_A()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] A[v;pA1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'A');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsHidden_KV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] KV[v;pK1;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'KV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsHidden_K_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] K[v;pK1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'K,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_KU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] KU[v;pK1;pU;R1;F=>t1;R1;N1=1;R4;N1=1;R2;N1=1;R3;N1=0;R1;N-1=0;R1;F=t1;R1;C1;] vis[]t val[]1 next[R4;R4;F=t4;R4;C4;]t val[]4 rows[R1;R1;F=t1;R1;C1;R4;R4;F=t4;R4;C4;R2;R2;F=t2;R2;C2;R3;R3;F=t3;R3;C3;]1X,4X,2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'KU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_K_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] K[v;pK1;] U[v;pU;R1;F=>t1;R1;N1=1;R4;N1=1;R2;N1=1;R3;N1=0;R1;N-1=0;R1;F=t1;R1;C1;] vis[]t val[]1 next[R4;R4;F=t4;R4;C4;]t val[]4 rows[R1;R1;F=t1;R1;C1;R4;R4;F=t4;R4;C4;R2;R2;F=t2;R2;C2;R3;R3;F=t3;R3;C3;]1X,4X,2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'K,U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_K()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] K[v;pK1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'K');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsHidden_OV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] OV[v;pO1;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'OV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsHidden_O_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] O[v;pO1;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'O,V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_OU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] OU[v;pO1;pU;F=>t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'OU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_O_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] O[v;pO1;] U[v;pU;F=>t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'O,U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_4RowsShown_O()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] O[v;pO1;] vis[]t val[]1 next[R2;F=f2;R1;F=t1;R1;C1;]t val[]1 rows[R3;F=f3;R1;F=t1;R1;C1;R4;F=f4;R1;F=t1;R1;C1;]1X,1X,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'O');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_i()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] i[v;R9;F=t9;R9;C9;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R9;F=t9;R9;C9;]1X,2Y,3Y,4X,9X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'i');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsHidden_iV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] iV[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R9;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R9;F=t9;R9;C9;]1X,2Y,3Y,4X,9X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'iV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_iU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] iU[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=1;R9;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;R9;F=t9;R9;C9;]1X,2Y,3Y,4X,9X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'iU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_m()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] m[v;R2;F=t2;R2;C2;] vis[]t val[]1 next[F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Z,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'm');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsHidden_mV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] mV[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Z,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'mV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_mU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] mU[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Z,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'mU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_d()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] d[v;] vis[]t val[]1 next[R3;F=t3;R3;C3;]t val[]3 rows[R1;F=t1;R1;C1;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'd');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsHidden_dV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] dV[v;F=><t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R3;F=t3;R3;C3;]t val[]3 rows[R1;F=t1;R1;C1;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'dV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_dU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] dU[v;pU;F=>t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R3;F=t3;R3;C3;]t val[]3 rows[R1;F=t1;R1;C1;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'dU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_a()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] a[v;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1Z,2Z,3Z,4Z, close[]', Locked = true;
    begin
        Seed(4, true, false, 'a');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsHidden_aV()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] aV[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1Z,2Z,3Z,4Z, close[]', Locked = true;
    begin
        Seed(4, false, false, 'aV');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H5_LfT_4RowsShown_aU()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] aU[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1Z,2Z,3Z,4Z, close[]', Locked = true;
    begin
        Seed(4, true, false, 'aU');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H1_LfP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsHidden_f_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] f[R3;R4;R3;R3;C3;] V[v;R3;R4;R3;R3;C3;] vis[]t val[]3 next[R4;R4;C4;]t val[]4 rows[R3;R3;C3;R4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'f,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsHidden_f_c_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] f[R3;R4;R3;R3;C3;] c[R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'f,c,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] H[v;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'H,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_f_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] f[R3;R4;R3;R3;C3;] H[v;] V[v;R3;R4;R3;R3;C3;] vis[]t val[]3 next[R4;R4;C4;]t val[]4 rows[R3;R3;C3;R4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'f,H,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_X_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] H[v;] V[v;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 rows[R2;R2;C2;R3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'X,H,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_X_f_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] f[R3;R3;C3;] H[v;] V[v;R3;R3;C3;] vis[]t val[]3 next[]f val[]3 rows[]3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'X,f,H,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_f()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] f[R3;R4;R3;R3;C3;] vis[]t val[]3 next[R4;R4;C4;]t val[]4 rows[R3;R3;C3;R4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'f');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_f_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] f[R3;R4;R3;R3;C3;] U[v;pU;R3;R4;R3;R3;C3;] vis[]t val[]3 next[R4;R4;C4;]t val[]4 rows[R3;R3;C3;R4;R4;C4;]3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'f,U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H1_LfP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] V[v;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R19;R19;C19;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, false, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] U[v;pU;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R19;R19;C19;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsShown_L_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] V[v;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R19;R19;C19;] B[R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n18at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, false, false, 'L,V,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] U[v;pU;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R19;R19;C19;] B[R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n18at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,U,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsShown_L_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] B[R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n18at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] V[v;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R19;R19;C19;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, false, false, 'L,V,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] U[v;pU;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R19;R19;C19;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,U,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_19RowsShown_L_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R1;R1;C1;] L[R19;R19;C19;true;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X, close[]', Locked = true;
    begin
        Seed(19, true, false, 'L,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] V[v;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R20;R20;C20;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, false, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] U[v;pU;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R20;R20;C20;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsShown_L_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] V[v;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R20;R20;C20;] B[R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n19at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, false, false, 'L,V,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] U[v;pU;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R20;R20;C20;] B[R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n19at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,U,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsShown_L_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] B[R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n19at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] V[v;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R20;R20;C20;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, false, false, 'L,V,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] U[v;pU;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R20;R20;C20;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,U,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_20RowsShown_L_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R20;C20;true;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X, close[]', Locked = true;
    begin
        Seed(20, true, false, 'L,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] V[v;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R21;C21;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, false, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] U[v;pU;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R21;C21;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsShown_L_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] V[v;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R21;C21;] B[R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n20at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, false, false, 'L,V,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] U[v;pU;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R21;C21;] B[R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n20at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,U,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsShown_L_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] B[R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n20at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] V[v;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R21;C21;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, false, false, 'L,V,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] U[v;pU;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R4;R3;R2;R1;R21;R21;C21;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,U,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_21RowsShown_L_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R21;C21;true;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X, close[]', Locked = true;
    begin
        Seed(21, true, false, 'L,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsHidden_L_V_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] V[v;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] F[R5;R4;R3;R2;R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, false, false, 'L,V,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsShown_L_U_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] U[v;pU;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] F[R5;R4;R3;R2;R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,U,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsShown_L_F()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] F[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,F');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsHidden_L_V_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] V[v;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] B[R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R3;R2;R1;n20at5;] vis[]t val[]5 next[R6;R6;C6;]t val[]6 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, false, false, 'L,V,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsShown_L_U_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] U[v;pU;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] B[R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R3;R2;R1;n20at5;] vis[]t val[]5 next[R6;R6;C6;]t val[]6 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,U,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsShown_L_B()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] B[R24;R24;C24;R23;R23;C23;R22;R22;C22;R21;R21;C21;R20;R20;C20;R19;R19;C19;R18;R18;C18;R17;R17;C17;R16;R16;C16;R15;R15;C15;R14;R14;C14;R13;R13;C13;R12;R12;C12;R11;R11;C11;R10;R10;C10;R9;R9;C9;R8;R8;C8;R7;R7;C7;R6;R6;C6;R5;R5;C5;R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;n24at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,B');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsHidden_L_V_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] V[v;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] G[R5;R4;R3;R2;R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, false, false, 'L,V,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsShown_L_U_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] U[v;pU;R25;R24;R23;R22;R21;R20;R19;R18;R17;R16;R15;R14;R13;R12;R11;R10;R9;R8;R7;R6;R5;R25;R25;C25;] G[R5;R4;R3;R2;R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,U,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H2_LfP_25RowsShown_L_G()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R5;R6;R7;R8;R9;R10;R11;R12;R13;R14;R15;R16;R17;R18;R19;R20;R1;R1;C1;] L[R20;R21;R22;R23;R24;R25;R25;C25;true;] G[R1;R1;C1;true;at1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R5;R5;C5;R6;R6;C6;R7;R7;C7;R8;R8;C8;R9;R9;C9;R10;R10;C10;R11;R11;C11;R12;R12;C12;R13;R13;C13;R14;R14;C14;R15;R15;C15;R16;R16;C16;R17;R17;C17;R18;R18;C18;R19;R19;C19;R20;R20;C20;R21;R21;C21;R22;R22;C22;R23;R23;C23;R24;R24;C24;R25;R25;C25;]1X,2Y,3Y,4X,5X,6X,7X,8X,9X,10X,11X,12X,13X,14X,15X,16X,17X,18X,19X,20X,21X,22X,23X,24X,25X, close[]', Locked = true;
    begin
        Seed(25, true, false, 'L,G');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsHidden_M()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] M[v;pM4;] vis[]f val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'M');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsHidden_VM()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] VM[v;pM4;R4;R3;R2;R1;R4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'VM');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsHidden_MV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] MV[v;pM4;R4;R3;R2;R1;R4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'MV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsHidden_M_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] M[v;pM4;] V[v;R4;R3;R2;R1;R4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'M,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_MU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] MU[v;pM4;pU;R1;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'MU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_UM()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] UM[v;pU;pM4;R1;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'UM');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_M_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] M[v;pM4;] U[v;pU;R1;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'M,U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_X()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] X[v;pFU;R2;R3;R2;R2;C2;] vis[]t val[]2 next[R3;R3;C3;]t val[]3 rows[R2;R2;C2;R3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'X');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_MX()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] MX[v;pM4;pFU;R3;R2;R3;R3;C3;] vis[]t val[]3 next[]f val[]3 rows[R2;R2;C2;R3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'MX');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_XM()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] XM[v;pFU;pM3;R3;R2;R3;R3;C3;] vis[]t val[]3 next[]f val[]3 rows[R2;R2;C2;R3;R3;C3;]2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'XM');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H3_LfP_4RowsShown_M_H_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] M[v;pM4;] H[v;] V[v;R4;R3;R2;R1;R4;R4;C4;] vis[]t val[]4 next[]f val[]4 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'M,H,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsHidden_AV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] AV[v;pA1;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'AV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsHidden_A_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] A[v;pA1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'A,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_AU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] AU[v;pA1;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'AU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_A_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] A[v;pA1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'A,U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_A()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] A[v;pA1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'A');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsHidden_KV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] KV[v;pK1;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'KV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsHidden_K_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] K[v;pK1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'K,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_KU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] KU[v;pK1;pU;R1;R1;R4;R2;R3;R1;R1;R1;C1;] vis[]t val[]1 next[R4;R4;R4;C4;]t val[]4 rows[R1;R1;R1;C1;R4;R4;R4;C4;R2;R2;R2;C2;R3;R3;R3;C3;]1X,4X,2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'KU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_K_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] K[v;pK1;] U[v;pU;R1;R1;R4;R2;R3;R1;R1;R1;C1;] vis[]t val[]1 next[R4;R4;R4;C4;]t val[]4 rows[R1;R1;R1;C1;R4;R4;R4;C4;R2;R2;R2;C2;R3;R3;R3;C3;]1X,4X,2Y,3Y, close[]', Locked = true;
    begin
        Seed(4, true, false, 'K,U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_K()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] K[v;pK1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'K');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsHidden_OV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] OV[v;pO1;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'OV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsHidden_O_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] O[v;pO1;] V[v;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'O,V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_OU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] OU[v;pO1;pU;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'OU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_O_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] O[v;pO1;] U[v;pU;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'O,U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_4RowsShown_O()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] O[v;pO1;] vis[]t val[]1 next[R2;R1;R1;C1;]t val[]1 rows[R3;R1;R1;C1;R4;R1;R1;C1;]1X,1X,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'O');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_i()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] i[v;R9;R9;C9;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R9;R9;C9;]1X,2Y,3Y,4X,9X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'i');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsHidden_iV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] iV[v;R1;R2;R3;R4;R9;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R9;R9;C9;]1X,2Y,3Y,4X,9X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'iV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_iU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] iU[v;pU;R1;R2;R3;R4;R9;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;R9;R9;C9;]1X,2Y,3Y,4X,9X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'iU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_m()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] m[v;R2;R2;C2;] vis[]t val[]1 next[R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Z,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'm');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsHidden_mV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] mV[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Z,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'mV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_mU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] mU[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Z,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'mU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_d()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] d[v;] vis[]t val[]1 next[R3;R3;C3;]t val[]3 rows[R1;R1;C1;R3;R3;C3;R4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'd');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsHidden_dV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] dV[v;R1;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R3;R3;C3;]t val[]3 rows[R1;R1;C1;R3;R3;C3;R4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'dV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_dU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] dU[v;pU;R1;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R3;R3;C3;]t val[]3 rows[R1;R1;C1;R3;R3;C3;R4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'dU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_a()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] a[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1Z,2Z,3Z,4Z, close[]', Locked = true;
    begin
        Seed(4, true, false, 'a');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsHidden_aV()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] aV[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1Z,2Z,3Z,4Z, close[]', Locked = true;
    begin
        Seed(4, false, false, 'aV');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H5_LfP_4RowsShown_aU()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] aU[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1Z,2Z,3Z,4Z, close[]', Locked = true;
    begin
        Seed(4, true, false, 'aU');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_DscT_1RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, false, false, 'V');
        RunDscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscT');
    end;

    [Test]
    procedure H4_DscT_1RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] U[v;pU;F=<t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, true, false, 'U');
        RunDscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscT');
    end;

    [Test]
    procedure H4_DscT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=-1;R2;N-1=-1;R3;N-1=-1;R4;N-1=0;R1;F=t1;R1;C1;] V[v;F=><t1;R1;N1=0;N-1=-1;R2;N-1=-1;R3;N-1=-1;R4;N-1=0;R1;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunDscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscT');
    end;

    [Test]
    procedure H4_DscT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=-1;R2;N-1=-1;R3;N-1=-1;R4;N-1=0;R1;F=t1;R1;C1;] U[v;pU;F=<t1;R1;N1=0;N-1=-1;R2;N-1=-1;R3;N-1=-1;R4;N-1=0;R1;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[R4;F=t4;R4;C4;R3;F=t3;R3;C3;R2;F=t2;R2;C2;R1;F=t1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunDscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscT');
    end;

    [Test]
    procedure H4_DscP_1RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R1;C1;] V[v;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, false, false, 'V');
        RunDscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscP');
    end;

    [Test]
    procedure H4_DscP_1RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R1;C1;] U[v;pU;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, true, false, 'U');
        RunDscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscP');
    end;

    [Test]
    procedure H4_DscP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R4;R3;R2;R1;R4;R4;C4;] V[v;R4;R3;R2;R1;R4;R4;C4;] vis[]t val[]4 next[R3;R3;C3;]t val[]3 rows[R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunDscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscP');
    end;

    [Test]
    procedure H4_DscP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R4;R3;R2;R1;R4;R4;C4;] U[v;pU;R4;R3;R2;R1;R4;R4;C4;] vis[]t val[]4 next[R3;R3;C3;]t val[]3 rows[R4;R4;C4;R3;R3;C3;R2;R2;C2;R1;R1;C1;]4X,3Y,2Y,1X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunDscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'DscP');
    end;

    [Test]
    procedure H4_AscT_1RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, false, false, 'V');
        RunAscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscT');
    end;

    [Test]
    procedure H4_AscT_1RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, true, false, 'U');
        RunAscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscT');
    end;

    [Test]
    procedure H4_AscT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunAscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscT');
    end;

    [Test]
    procedure H4_AscT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunAscT();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscT');
    end;

    [Test]
    procedure H4_AscP_1RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R1;C1;] V[v;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, false, false, 'V');
        RunAscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscP');
    end;

    [Test]
    procedure H4_AscP_1RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R1;C1;] U[v;pU;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, true, false, 'U');
        RunAscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscP');
    end;

    [Test]
    procedure H4_AscP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunAscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscP');
    end;

    [Test]
    procedure H4_AscP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunAscP();
        Assert.AreEqual(Expected, Log.GetAll(), 'AscP');
    end;

    [Test]
    procedure H4_LfT_1RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, false, false, 'V');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfT_1RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=0;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=0;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, true, false, 'U');
        RunLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H4_LfP_1RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R1;C1;] V[v;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, false, false, 'V');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H4_LfP_1RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R1;C1;] U[v;pU;R1;R1;C1;] vis[]t val[]1 next[]f val[]1 rows[]1X, close[]', Locked = true;
    begin
        Seed(1, true, false, 'U');
        RunLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H6_Trap_LfT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        TrapLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H6_Trap_LfT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        TrapLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    [HandlerFunctions('HandleLfT')]
    procedure H6_Handler_LfT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        HandledLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    [HandlerFunctions('HandleLfT')]
    procedure H6_Handler_LfT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        HandledLfT();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfT');
    end;

    [Test]
    procedure H6_Trap_LfP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        TrapLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H6_Trap_LfP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        TrapLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    [HandlerFunctions('HandleLfP')]
    procedure H6_Handler_LfP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        HandledLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    [HandlerFunctions('HandleLfP')]
    procedure H6_Handler_LfP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        HandledLfP();
        Assert.AreEqual(Expected, Log.GetAll(), 'LfP');
    end;

    [Test]
    procedure H6_BothT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunBothT();
        Assert.AreEqual(Expected, Log.GetAll(), 'BothT');
    end;

    [Test]
    procedure H6_BothT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunBothT();
        Assert.AreEqual(Expected, Log.GetAll(), 'BothT');
    end;

    [Test]
    procedure H6_BothT_4RowsShown_N()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunBothT();
        Assert.AreEqual(Expected, Log.GetAll(), 'BothT');
    end;

    [Test]
    procedure H6_BothP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunBothP();
        Assert.AreEqual(Expected, Log.GetAll(), 'BothP');
    end;

    [Test]
    procedure H6_BothP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] U[v;pU;R1;R2;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunBothP();
        Assert.AreEqual(Expected, Log.GetAll(), 'BothP');
    end;

    [Test]
    procedure H6_BothP_4RowsShown_N()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] N[v;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunBothP();
        Assert.AreEqual(Expected, Log.GetAll(), 'BothP');
    end;

    [Test]
    procedure H6_ViewT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;F=><t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R3;F=t3;R3;C3;]t val[]3 rows[R1;F=t1;R1;C1;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunViewT();
        Assert.AreEqual(Expected, Log.GetAll(), 'ViewT');
    end;

    [Test]
    procedure H6_ViewT_4RowsShown_U()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] U[v;pU;F=>t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] vis[]t val[]1 next[R3;F=t3;R3;C3;]t val[]3 rows[R1;F=t1;R1;C1;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunViewT();
        Assert.AreEqual(Expected, Log.GetAll(), 'ViewT');
    end;

    [Test]
    procedure H6_ViewT_4RowsShown_N()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]t val[]1 next[R3;F=t3;R3;C3;]t val[]3 rows[R1;F=t1;R1;C1;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunViewT();
        Assert.AreEqual(Expected, Log.GetAll(), 'ViewT');
    end;

    [Test]
    procedure H6_ViewP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R3;R4;R1;R1;C1;] V[v;R1;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R3;R3;C3;]t val[]3 rows[R1;R1;C1;R3;R3;C3;R4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunViewP();
        Assert.AreEqual(Expected, Log.GetAll(), 'ViewP');
    end;

    [Test]
    procedure H6_ViewP_4RowsShown_U()
    var
        Expected: Label 'open[hC;R1;R3;R4;R1;R1;C1;] U[v;pU;R1;R3;R4;R1;R1;C1;] vis[]t val[]1 next[R3;R3;C3;]t val[]3 rows[R1;R1;C1;R3;R3;C3;R4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'U');
        RunViewP();
        Assert.AreEqual(Expected, Log.GetAll(), 'ViewP');
    end;

    [Test]
    procedure H6_ViewP_4RowsShown_N()
    var
        Expected: Label 'open[hC;R1;R3;R4;R1;R1;C1;] N[v;] vis[]t val[]1 next[R3;R3;C3;]t val[]3 rows[R1;R1;C1;R3;R3;C3;R4;R4;C4;]1X,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunViewP();
        Assert.AreEqual(Expected, Log.GetAll(), 'ViewP');
    end;

    [Test]
    procedure H6_GrpT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunGrpT();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpT');
    end;

    [Test]
    procedure H6_GrpT_4RowsShown_N()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunGrpT();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpT');
    end;

    [Test]
    procedure H6_GrpP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunGrpP();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpP');
    end;

    [Test]
    procedure H6_GrpP_4RowsShown_N()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] N[v;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunGrpP();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpP');
    end;

    [Test]
    procedure H6_GrpOwnT_4RowsHidden_V()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] V[v;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunGrpOwnT();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpOwnT');
    end;

    [Test]
    procedure H6_GrpOwnT_4RowsShown_N()
    var
        Expected: Label 'open[hC;F=><t1;R1;N1=1;R2;N1=1;R3;N1=1;R4;N1=0;R1;N-1=0;F=t1;R1;C1;] N[v;] vis[]t val[]1 next[R2;F=t2;R2;C2;]t val[]2 rows[R1;F=t1;R1;C1;R2;F=t2;R2;C2;R3;F=t3;R3;C3;R4;F=t4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunGrpOwnT();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpOwnT');
    end;

    [Test]
    procedure H6_GrpOwnP_4RowsHidden_V()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] V[v;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, false, false, 'V');
        RunGrpOwnP();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpOwnP');
    end;

    [Test]
    procedure H6_GrpOwnP_4RowsShown_N()
    var
        Expected: Label 'open[hC;R1;R2;R3;R4;R1;R1;C1;] N[v;] vis[]t val[]1 next[R2;R2;C2;]t val[]2 rows[R1;R1;C1;R2;R2;C2;R3;R3;C3;R4;R4;C4;]1X,2Y,3Y,4X, close[]', Locked = true;
    begin
        Seed(4, true, false, 'N');
        RunGrpOwnP();
        Assert.AreEqual(Expected, Log.GetAll(), 'GrpOwnP');
    end;

    local procedure UseLfT(var Host: TestPage "LT PRV Host MLfT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunLfT()
    var
        Host: TestPage "LT PRV Host MLfT";
    begin
        Host.OpenEdit();
        UseLfT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure TrapLfT()
    var
        Head: Record "LT PRV Head";
        Host: TestPage "LT PRV Host MLfT";
    begin
        Head.Get('A');
        Host.Trap();
        Page.Run(Page::"LT PRV Host MLfT", Head);
        UseLfT(Host);
        Host.Close();
        Log.Take('close');
    end;

    [PageHandler]
    procedure HandleLfT(var Host: TestPage "LT PRV Host MLfT")
    begin
        UseLfT(Host);
        Host.Close();
    end;

    local procedure HandledLfT()
    var
        Head: Record "LT PRV Head";
    begin
        Head.Get('A');
        Page.Run(Page::"LT PRV Host MLfT", Head);
        Log.Take('close');
    end;

    local procedure UseLfP(var Host: TestPage "LT PRV Host MLfP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunLfP()
    var
        Host: TestPage "LT PRV Host MLfP";
    begin
        Host.OpenEdit();
        UseLfP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure TrapLfP()
    var
        Head: Record "LT PRV Head";
        Host: TestPage "LT PRV Host MLfP";
    begin
        Head.Get('A');
        Host.Trap();
        Page.Run(Page::"LT PRV Host MLfP", Head);
        UseLfP(Host);
        Host.Close();
        Log.Take('close');
    end;

    [PageHandler]
    procedure HandleLfP(var Host: TestPage "LT PRV Host MLfP")
    begin
        UseLfP(Host);
        Host.Close();
    end;

    local procedure HandledLfP()
    var
        Head: Record "LT PRV Head";
    begin
        Head.Get('A');
        Page.Run(Page::"LT PRV Host MLfP", Head);
        Log.Take('close');
    end;

    local procedure UseDscT(var Host: TestPage "LT PRV Host MDscT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunDscT()
    var
        Host: TestPage "LT PRV Host MDscT";
    begin
        Host.OpenEdit();
        UseDscT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseDscP(var Host: TestPage "LT PRV Host MDscP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunDscP()
    var
        Host: TestPage "LT PRV Host MDscP";
    begin
        Host.OpenEdit();
        UseDscP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseAscT(var Host: TestPage "LT PRV Host MAscT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunAscT()
    var
        Host: TestPage "LT PRV Host MAscT";
    begin
        Host.OpenEdit();
        UseAscT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseAscP(var Host: TestPage "LT PRV Host MAscP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunAscP()
    var
        Host: TestPage "LT PRV Host MAscP";
    begin
        Host.OpenEdit();
        UseAscP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseBothT(var Host: TestPage "LT PRV Host MBothT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunBothT()
    var
        Host: TestPage "LT PRV Host MBothT";
    begin
        Host.OpenEdit();
        UseBothT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseBothP(var Host: TestPage "LT PRV Host MBothP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunBothP()
    var
        Host: TestPage "LT PRV Host MBothP";
    begin
        Host.OpenEdit();
        UseBothP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseViewT(var Host: TestPage "LT PRV Host MViewT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunViewT()
    var
        Host: TestPage "LT PRV Host MViewT";
    begin
        Host.OpenEdit();
        UseViewT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseViewP(var Host: TestPage "LT PRV Host MViewP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunViewP()
    var
        Host: TestPage "LT PRV Host MViewP";
    begin
        Host.OpenEdit();
        UseViewP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseGrpT(var Host: TestPage "LT PRV Host MGrpT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunGrpT()
    var
        Host: TestPage "LT PRV Host MGrpT";
    begin
        Host.OpenEdit();
        UseGrpT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseGrpP(var Host: TestPage "LT PRV Host MGrpP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunGrpP()
    var
        Host: TestPage "LT PRV Host MGrpP";
    begin
        Host.OpenEdit();
        UseGrpP(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseGrpOwnT(var Host: TestPage "LT PRV Host MGrpOwnT")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunGrpOwnT()
    var
        Host: TestPage "LT PRV Host MGrpOwnT";
    begin
        Host.OpenEdit();
        UseGrpOwnT(Host);
        Host.Close();
        Log.Take('close');
    end;

    local procedure UseGrpOwnP(var Host: TestPage "LT PRV Host MGrpOwnP")
    var
        S: Text;
        Rows: Text;
        N: Integer;
    begin
        Log.Take('open');
        foreach S in Log.GetSteps().Split(',') do begin
            case S of
                '>':
                    Log.Add(Format(Host.Lines.Next(), 0, 9));
                'L':
                    Log.Add(Format(Host.Lines.Last(), 0, 9));
                'F':
                    begin
                        Log.Add(Format(Host.Lines.First(), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'B':
                    begin
                        N := 0;
                        while (N < 60) and Host.Lines.Previous() do
                            N += 1;
                        Log.Add('n' + Format(N) + 'at' + Host.Lines.LineNo.Value());
                    end;
                'G':
                    begin
                        Log.Add(Format(Host.Lines.GoToKey('A', 1), 0, 9));
                        Log.Add('at' + Host.Lines.LineNo.Value());
                    end;
                'f':
                    Host.Lines.Filter.SetFilter("Line No.", '3..');
                'c':
                    Host.Lines.Filter.SetFilter("Line No.", '');
                else
                    Host.Ctl.SetValue(S);
            end;
            Log.Take(S);
        end;
        Log.Answer('vis', Format(Host.Lines.Visible(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Log.Answer('next', Format(Host.Lines.Next(), 0, 9).Substring(1, 1));
        Log.Answer('val', Host.Lines.LineNo.Value());
        Rows := '';
        N := 0;
        if Host.Lines.First() then
            repeat
                Rows += Host.Lines.LineNo.Value() + Host.Lines.Kind.Value() + ',';
                N += 1;
            until (N > 60) or not Host.Lines.Next();
        Log.Answer('rows', Rows);
    end;

    local procedure RunGrpOwnP()
    var
        Host: TestPage "LT PRV Host MGrpOwnP";
    begin
        Host.OpenEdit();
        UseGrpOwnP(Host);
        Host.Close();
        Log.Take('close');
    end;
}
