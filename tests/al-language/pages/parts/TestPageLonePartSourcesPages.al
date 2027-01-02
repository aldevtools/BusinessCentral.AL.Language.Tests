// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/devenv-page-part-object (a part without SubPageLink)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; the definitions below are what TestPageLonePartSources.al measures. BC versions: 27.5+
// local object: a host table and a line table that only these pages show
table 87928 "TP Lone Part2 Host"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: see the host table
table 87929 "TP Lone Part2 Line"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Kind; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the log is a SingleInstance codeunit, which one test codeunit must own
codeunit 87928 "TP Lone Part2 Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    // the entries of one part since the last call; those of the other parts are dropped
    procedure Take(PartName: Text) Result: Text
    var
        Entry: Text;
    begin
        foreach Entry in Entries.Split(';') do
            if Entry.StartsWith(PartName + ':') then
                Result += CopyStr(Entry, StrLen(PartName) + 2) + ';';
        Entries := '';
    end;
}

// local object: a part of the hosts below
page 87928 "TP Lone Part2 Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part2 Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }
}

// local object: a part of the hosts below
page 87930 "TP Lone Part2 Traced Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part2 Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Traced Lines:Open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('Traced Lines:Get' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Traced Lines:Curr' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('Traced Lines:New');
    end;

    var
        Log: Codeunit "TP Lone Part2 Log";
}

// local object: a part of the hosts below
page 87929 "TP Lone Part2 Temp Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part2 Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        AddLine('A1');
        AddLine('B2');
        AddLine('B3');
    end;

    local procedure AddLine(LineNo: Code[10])
    begin
        Rec."No." := LineNo;
        Rec.Insert();
    end;
}

// local object: a part of the hosts below
page 87931 "TP Lone Part2 Find Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part2 Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }

    trigger OnFindRecord(Which: Text) Found: Boolean
    begin
        Found := Rec.Find(Which);
        Log.Add('Find Lines:F' + Which + Rec."No.");
    end;

    trigger OnNextRecord(Steps: Integer) Moved: Integer
    begin
        Moved := Rec.Next(Steps);
        Log.Add('Find Lines:N' + Format(Steps) + Rec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('Find Lines:Get' + Rec."No.");
    end;

    var
        Log: Codeunit "TP Lone Part2 Log";
}

// local object: a part of the hosts below
page 87932 "TP Lone Part2 Host Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part2 Host";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."No.") { }
            }
        }
    }
}

// local object: a host and its parts are what is under test
page 87933 "TP Lone Part2 Card Host"
{
    PageType = Card;
    SourceTable = "TP Lone Part2 Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(TempLines; "TP Lone Part2 Temp Lines") { }
            part(FindLines; "TP Lone Part2 Find Lines") { }
            part(HostLines; "TP Lone Part2 Host Lines") { }
            part(FieldLines; "TP Lone Part2 Lines") { SubPageLink = Kind = field("No."); }
            part(TracedConst; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = const('B'); }
            part(TracedField; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = field("No."); }
        }
        area(FactBoxes)
        {

        }
    }
}

// local object: a host and its parts are what is under test
page 87934 "TP Lone Part2 Document Host"
{
    PageType = Document;
    SourceTable = "TP Lone Part2 Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(TempLines; "TP Lone Part2 Temp Lines") { }
            part(FindLines; "TP Lone Part2 Find Lines") { }
            part(HostLines; "TP Lone Part2 Host Lines") { }
            part(FieldLines; "TP Lone Part2 Lines") { SubPageLink = Kind = field("No."); }
            part(TracedConst; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = const('B'); }
            part(TracedField; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = field("No."); }
        }
        area(FactBoxes)
        {

        }
    }
}

// local object: a host and its parts are what is under test
page 87935 "TP Lone Part2 ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "TP Lone Part2 Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(TempLines; "TP Lone Part2 Temp Lines") { }
            part(FindLines; "TP Lone Part2 Find Lines") { }
            part(HostLines; "TP Lone Part2 Host Lines") { }
            part(FieldLines; "TP Lone Part2 Lines") { SubPageLink = Kind = field("No."); }
            part(TracedConst; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = const('B'); }
            part(TracedField; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = field("No."); }
        }
        area(FactBoxes)
        {

        }
    }
}

// local object: a host and its parts are what is under test
page 87936 "TP Lone Part2 List Host"
{
    PageType = List;
    SourceTable = "TP Lone Part2 Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(HostNo; Rec."No.") { }
            }
            part(TempLines; "TP Lone Part2 Temp Lines") { }
            part(FindLines; "TP Lone Part2 Find Lines") { }
            part(HostLines; "TP Lone Part2 Host Lines") { }
            part(FieldLines; "TP Lone Part2 Lines") { SubPageLink = Kind = field("No."); }
            part(TracedConst; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = const('B'); }
            part(TracedField; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = field("No."); }
        }
        area(FactBoxes)
        {

        }
    }
}

// local object: a host and its parts are what is under test
page 87937 "TP Lone Part2 TracedCard Host"
{
    PageType = Card;
    SourceTable = "TP Lone Part2 Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(TempLines; "TP Lone Part2 Temp Lines") { }
            part(FindLines; "TP Lone Part2 Find Lines") { }
            part(HostLines; "TP Lone Part2 Host Lines") { }
            part(FieldLines; "TP Lone Part2 Lines") { SubPageLink = Kind = field("No."); }
            part(TracedConst; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = const('B'); }
            part(TracedField; "TP Lone Part2 Traced Lines") { SubPageLink = Kind = field("No."); }
        }
        area(FactBoxes)
        {

        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Host:Open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('Host:Get' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Host:Curr' + Rec."No.");
    end;

    var
        Log: Codeunit "TP Lone Part2 Log";
}
