// Facts: close-read shapes of a list part filled before its first read: stored row changed after the open, sorted view, rows
// left out by SubPageLink or SubPageView, a Provider link, a vetoed close, a close from a Confirm or Message handler.
// Fixtures: PartHostFilledOpenObjects.al (tables "PHF Host", "PHF Row", codeunit "PHF Log", pages "PHF Lines", "PHF Card"),
// PartHostFilledCloseObjects.al (page "PHF B Lines").
// local object: the parts' rows with a non-key field to change and a second key to sort on
table 65074 "PHF Val Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Host No."; Code[20]) { }
        field(3; Note; Text[20]) { }
        field(4; Sort; Integer) { }
    }
    keys
    {
        key(PK; "Line No.") { Clustered = true; }
        key(BySort; Sort) { }
    }
}

// local object: its triggers and properties are what the tests check (a part over a stored table that logs a non-key field)
page 65074 "PHF Val Stored Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Val Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PHF Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + '>' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PHF Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved) + '>' + Format(Rec."Line No."));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Rec.Note = '' then
            Log.Add('R' + Format(Rec."Line No."))
        else
            Log.Add('R' + Format(Rec."Line No.") + '=' + Rec.Note);
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
    begin
        Rec.Get(Log.Position());
        Log.Add('filled@' + Format(Rec."Line No."));
    end;
}

// local object: its triggers and properties are what the tests check (Card host of the stored part)
page 65075 "PHF Val Stored Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Val Stored Lines") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;
}

// local object: its triggers and properties are what the tests check (a SourceTableView that sorts on a second key)
page 65076 "PHF Sorted Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Val Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Sort) order(ascending);
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PHF Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + '>' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PHF Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved) + '>' + Format(Rec."Line No."));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Rec.Note = '' then
            Log.Add('R' + Format(Rec."Line No."))
        else
            Log.Add('R' + Format(Rec."Line No.") + '=' + Rec.Note);
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            case LineNo of
                1:
                    Rec.Sort := 40;
                2:
                    Rec.Sort := 10;
                3:
                    Rec.Sort := 30;
                4:
                    Rec.Sort := 50;
                5:
                    Rec.Sort := 20;
            end;
            if not Rec.Insert() then
                Rec.Modify();
        end;
        Rec.Get(Log.Position());
        Log.Add('filled@' + Format(Rec."Line No."));
    end;
}

// local object: its triggers and properties are what the tests check (Card host of the sorted part)
page 65077 "PHF Sorted Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Sorted Lines") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;
}

// local object: its triggers and properties are what the tests check (its first and last rows belong to another host, so a link or view leaves them out)
page 65078 "PHF Own Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Val Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "PHF Log";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + '>' + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "PHF Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved) + '>' + Format(Rec."Line No."));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Rec.Note = '' then
            Log.Add('R' + Format(Rec."Line No."))
        else
            Log.Add('R' + Format(Rec."Line No.") + '=' + Rec.Note);
    end;

    procedure Fill()
    begin
        FillMarked('');
    end;

    // Mark goes into Note, so that the row reads of this part show in a log next to another part's.
    procedure FillMarked(Mark: Text)
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            if (LineNo = 1) or (LineNo = Log.RowCount()) then
                Rec."Host No." := 'H2'
            else
                Rec."Host No." := 'H1';
            Rec.Note := CopyStr(Mark, 1, MaxStrLen(Rec.Note));
            if not Rec.Insert() then
                Rec.Modify();
        end;
        Rec.Get(Log.Position());
        Log.Add('filled@' + Format(Rec."Line No."));
    end;
}

// local object: its triggers and properties are what the tests check (Card host with a SubPageLink that leaves out rows)
page 65079 "PHF Own Link Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Own Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;
}

// local object: its triggers and properties are what the tests check (Card host with a SubPageView that leaves out rows)
page 65080 "PHF Own View Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Own Lines") { ApplicationArea = All; SubPageView = where("Host No." = const('H1')); }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;
}

// local object: its triggers and properties are what the tests check (a second part linked through Provider = the first part)
page 65081 "PHF Provider Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Lines") { ApplicationArea = All; }
            part(Child; "PHF Own Lines") { ApplicationArea = All; Provider = Lines; SubPageLink = "Host No." = field("Host No."); }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
            CurrPage.Child.Page.FillMarked('c');
        end;
    end;
}

// local object: its triggers and properties are what the tests check (a host whose OnQueryClosePage returns false the first time)
page 65082 "PHF Veto Card"
{
    PageType = Card;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(Lines; "PHF Lines") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then begin
            CurrPage.Lines.Page.Fill();
        end;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.Q');
        if Asked then
            exit(true);
        Asked := true;
        exit(false);
    end;

    var
        Asked: Boolean;
}
