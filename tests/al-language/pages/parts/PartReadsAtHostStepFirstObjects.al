// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Objects of PartReadsAtHostStepFirst.al: two tables, the trigger log, the data helper, two parts and the host pages.
// local object: the page types and their triggers are under test.
// BC versions: 28.5 local; other versions by the corpus CI.

table 70976 "LT PRZ Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Code"; Code[20]) { }
        field(3; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 70977 "LT PRZ Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Parent Entry No."; Integer) { }
        field(3; "Code"; Code[20]) { }
        field(4; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 70976 "LT PRZ Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    procedure Reset()
    begin
        Entries := '';
    end;
}

codeunit 70977 "LT PRZ Data"
{
    procedure Seed()
    var
        Parent: Record "LT PRZ Parent";
        Child: Record "LT PRZ Child";
        Log: Codeunit "LT PRZ Log";
        I: Integer;
        J: Integer;
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Log.Reset();
        for I := 1 to 3 do begin
            Parent.Init();
            Parent."Entry No." := I;
            Parent."Code" := 'P' + Format(I);
            Parent.Insert();
            for J := 1 to 2 do begin
                Child.Init();
                Child."Entry No." := 10 * I + J;
                Child."Parent Entry No." := I;
                Child."Code" := 'C' + Format(10 * I + J);
                Child.Insert();
            end;
        end;
    end;

    procedure KeepFirstParent()
    var
        Parent: Record "LT PRZ Parent";
        Child: Record "LT PRZ Child";
    begin
        Parent.SetFilter("Entry No.", '>1');
        Parent.DeleteAll();
        Child.SetFilter("Parent Entry No.", '>1');
        Child.DeleteAll();
    end;
}

page 70976 "LT PRZ Info"
{
    PageType = CardPart;

    layout
    {
        area(Content)
        {
            field(Shown; Shown) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "LT PRZ Log";
        Shown: Text;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('S.AGCR');
    end;
}

page 70977 "LT PRZ Lines"
{
    PageType = ListPart;
    SourceTable = "LT PRZ Child";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ChildNo; Rec."Entry No.") { ApplicationArea = All; }
                field(ChildCode; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "LT PRZ Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR' + Format(Rec."Entry No."));
    end;
}

page 70978 "LT PRZ List"
{
    PageType = List;
    SourceTable = "LT PRZ Parent";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT PRZ Info") { ApplicationArea = All; }
            part(Lines; "LT PRZ Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
    }

    var
        Log: Codeunit "LT PRZ Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;
}

page 70979 "LT PRZ Card"
{
    PageType = Card;
    SourceTable = "LT PRZ Parent";

    layout
    {
        area(Content)
        {
            field(ParentNo; Rec."Entry No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRZ Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT PRZ Info") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "LT PRZ Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;
}

page 70980 "LT PRZ Document"
{
    PageType = Document;
    SourceTable = "LT PRZ Parent";

    layout
    {
        area(Content)
        {
            field(ParentNo; Rec."Entry No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "LT PRZ Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
    }

    var
        Log: Codeunit "LT PRZ Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;
}

page 70981 "LT PRZ Last Card"
{
    PageType = Card;
    SourceTable = "LT PRZ Parent";

    layout
    {
        area(Content)
        {
            field(ParentNo; Rec."Entry No.") { ApplicationArea = All; }
            part(Lines; "LT PRZ Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
        }
    }

    var
        Log: Codeunit "LT PRZ Log";

    trigger OnOpenPage()
    begin
        Rec.FindLast();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR' + Format(Rec."Entry No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR' + Format(Rec."Entry No."));
    end;
}

page 70982 "LT PRZ Two Lines List"
{
    PageType = List;
    SourceTable = "LT PRZ Parent";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(ParentNo; Rec."Entry No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "LT PRZ Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Parent Entry No." = field("Entry No.");
            }
            part(Free; "LT PRZ Lines") { ApplicationArea = All; }
        }
    }
}
