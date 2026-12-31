// Facts: what BC reads in a list part that its host filled before the part's first read, leaving the part's Rec past the first row.
// Fixtures: local objects (no fixture library page has a part with logging OnFindRecord and OnNextRecord).
// local object: its triggers and properties are what the tests check (the hosts' table)
table 68821 "PHF Host"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

// local object: its triggers and properties are what the tests check (rows of the parts)
table 68822 "PHF Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Host No."; Code[20]) { }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }
}

// local object: its triggers and properties are what the tests check (what the test configures and what the page triggers report)
codeunit 68821 "PHF Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Rows: Integer;
        Pos: Integer;
        At: Text;

    procedure Setup(NewRows: Integer; NewPos: Integer; NewAt: Text)
    begin
        Rows := NewRows;
        Pos := NewPos;
        At := NewAt;
        Entries := '';
    end;

    procedure RowCount(): Integer
    begin
        exit(Rows);
    end;

    procedure Position(): Integer
    begin
        exit(Pos);
    end;

    procedure FillsAt(FillTrigger: Text): Boolean
    begin
        exit(At = FillTrigger);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// local object: its triggers and properties are what the tests check (the part under measure, over a temporary table)
page 68821 "PHF Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Row";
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
        if Log.FillsAt('PartOpenPage') then
            Fill();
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
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        Rec.DeleteAll();
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            Rec."Host No." := 'H1';
            Rec.Insert();
        end;
        Rec.Get(Log.Position());
        Log.Add('filled@' + Format(Rec."Line No."));
    end;
}

// local object: its triggers and properties are what the tests check (the same part over a stored table)
page 68828 "PHF Stored Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Row";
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
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
    begin
        Rec.Get(Log.Position());
        Log.Add('filled@' + Format(Rec."Line No."));
    end;
}

// local object: its triggers and properties are what the tests check (the same part with inserts allowed)
page 68830 "PHF Edit Lines"
{
    PageType = ListPart;
    SourceTable = "PHF Row";
    SourceTableTemporary = true;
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
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Fill()
    var
        Log: Codeunit "PHF Log";
        LineNo: Integer;
    begin
        Rec.DeleteAll();
        for LineNo := 1 to Log.RowCount() do begin
            Rec."Line No." := LineNo;
            Rec."Host No." := 'H1';
            Rec.Insert();
        end;
        Rec.Get(Log.Position());
        Log.Add('filled@' + Format(Rec."Line No."));
    end;
}

// local object: its triggers and properties are what the tests check (Card host)
page 68822 "PHF Card"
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

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}

// local object: its triggers and properties are what the tests check (Document host)
page 68823 "PHF Document"
{
    PageType = Document;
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

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}

// local object: its triggers and properties are what the tests check (ListPlus host)
page 68824 "PHF ListPlus"
{
    PageType = ListPlus;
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

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}

// local object: its triggers and properties are what the tests check (List host with the part as a FactBox)
page 68825 "PHF List"
{
    PageType = List;
    SourceTable = "PHF Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "PHF Lines") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}

// local object: its triggers and properties are what the tests check (Card host with SubPageLink)
page 68826 "PHF Linked Card"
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
            part(Lines; "PHF Lines") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}

// local object: its triggers and properties are what the tests check (Card host of the stored-table part)
page 68827 "PHF Stored Card"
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
            part(Lines; "PHF Stored Lines") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}

// local object: its triggers and properties are what the tests check (Card host of the part with inserts allowed)
page 68829 "PHF Edit Card"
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
            part(Lines; "PHF Edit Lines") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostOpenPage') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        Log.Add('H.R');
        if Log.FillsAt('HostGetRecord') then
            CurrPage.Lines.Page.Fill();
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "PHF Log";
    begin
        if Log.FillsAt('HostGetCurrRecord') then
            CurrPage.Lines.Page.Fill();
    end;
}
