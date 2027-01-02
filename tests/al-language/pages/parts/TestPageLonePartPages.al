// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/devenv-page-part-object (a part without SubPageLink)
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; the definitions below are what TestPageLonePart.al measures. BC versions: 27.5+
// local object: a host table and a line table that only these pages show
table 87906 "TP Lone Part Host"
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
table 87907 "TP Lone Part Line"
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
codeunit 87906 "TP Lone Part Log"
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
page 87906 "TP Lone Part Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part Line";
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
page 87908 "TP Lone Part Traced Lines"
{
    PageType = ListPart;
    SourceTable = "TP Lone Part Line";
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
        Log: Codeunit "TP Lone Part Log";
}

// local object: a part of the hosts below
page 87907 "TP Lone Part Box"
{
    PageType = CardPart;
    SourceTable = "TP Lone Part Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(LineNo; Rec."No.") { }
        }
    }
}

// local object: a part of the hosts below
page 87909 "TP Lone Part Traced Box"
{
    PageType = CardPart;
    SourceTable = "TP Lone Part Line";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(LineNo; Rec."No.") { }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('Traced Box:Open');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('Traced Box:Get' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('Traced Box:Curr' + Rec."No.");
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('Traced Box:New');
    end;

    var
        Log: Codeunit "TP Lone Part Log";
}

// local object: a host and its parts are what is under test
page 87911 "TP Lone Part Card Host"
{
    PageType = Card;
    SourceTable = "TP Lone Part Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Part Lines") { }
            part(Box; "TP Lone Part Box") { }
            part(TracedLines; "TP Lone Part Traced Lines") { }
            part(TracedBox; "TP Lone Part Traced Box") { }
            part(ConstLines; "TP Lone Part Lines") { SubPageLink = Kind = const('B'); }
            part(ViewLines; "TP Lone Part Lines") { SubPageView = where(Kind = const('B')); }
        }
        area(FactBoxes)
        {
            part(FactBox; "TP Lone Part Box") { }
            part(FactLines; "TP Lone Part Lines") { }
        }
    }
}

// local object: a host and its parts are what is under test
page 87912 "TP Lone Part Document Host"
{
    PageType = Document;
    SourceTable = "TP Lone Part Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Part Lines") { }
            part(Box; "TP Lone Part Box") { }
            part(TracedLines; "TP Lone Part Traced Lines") { }
            part(TracedBox; "TP Lone Part Traced Box") { }
            part(ConstLines; "TP Lone Part Lines") { SubPageLink = Kind = const('B'); }
            part(ViewLines; "TP Lone Part Lines") { SubPageView = where(Kind = const('B')); }
        }
        area(FactBoxes)
        {
            part(FactBox; "TP Lone Part Box") { }
            part(FactLines; "TP Lone Part Lines") { }
        }
    }
}

// local object: a host and its parts are what is under test
page 87913 "TP Lone Part ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "TP Lone Part Host";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.") { }
            part(Lines; "TP Lone Part Lines") { }
            part(Box; "TP Lone Part Box") { }
            part(TracedLines; "TP Lone Part Traced Lines") { }
            part(TracedBox; "TP Lone Part Traced Box") { }
            part(ConstLines; "TP Lone Part Lines") { SubPageLink = Kind = const('B'); }
            part(ViewLines; "TP Lone Part Lines") { SubPageView = where(Kind = const('B')); }
        }
        area(FactBoxes)
        {
            part(FactBox; "TP Lone Part Box") { }
            part(FactLines; "TP Lone Part Lines") { }
        }
    }
}

// local object: a host and its parts are what is under test
page 87914 "TP Lone Part List Host"
{
    PageType = List;
    SourceTable = "TP Lone Part Host";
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
            part(Lines; "TP Lone Part Lines") { }
            part(Box; "TP Lone Part Box") { }
            part(TracedLines; "TP Lone Part Traced Lines") { }
            part(TracedBox; "TP Lone Part Traced Box") { }
            part(ConstLines; "TP Lone Part Lines") { SubPageLink = Kind = const('B'); }
            part(ViewLines; "TP Lone Part Lines") { SubPageView = where(Kind = const('B')); }
        }
        area(FactBoxes)
        {
            part(FactBox; "TP Lone Part Box") { }
            part(FactLines; "TP Lone Part Lines") { }
        }
    }
}
