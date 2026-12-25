// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: tables 70022 70026, codeunit 70016, pages 70011 70013 (al-language-support, PnrNoRowBase.al); own tables 70030 70038,
//   codeunits 70017 70029, pages 70012 70014 70015 70069 70070 70071, page extensions 70043 70044 70045
// Fixtures of "PNR Tests" and "PNR Cross Tests": the ListPart linked through Provider = Lines, declared in the card, added by a page
// extension of the same app (in Content or in FactBoxes), or added by a page extension to a card of another app.
// local object: the Detail table, its parts, cards and page extensions are what the cells measure; only the two PNR test
//   codeunits use them.

table 70030 "PNR Detail"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Head No."; Code[10]) {  }
        field(3; "Task No."; Code[10]) {  }
        field(4; Note; Text[20]) {  }
    }
    keys
    {
        key(PK; "Head No.", "Task No.", "Entry No.") { Clustered = true; }
    }
}

codeunit 70017 "PNR Seen"
{
    procedure Link(var Detail: Record "PNR Detail") Result: Text
    begin
        Result := Detail.GetFilters();
        Detail.FilterGroup(4);
        Result += '|' + Detail.GetFilters();
        Detail.FilterGroup(0);
    end;
}

page 70012 "PNR Detail Part"
{
    PageType = ListPart;
    SourceTable = "PNR Detail";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
                field("Task No."; Rec."Task No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('d-open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        L: Codeunit "PNR Log";
        Seen: Codeunit "PNR Seen";
    begin
        L.Add('d-find(' + Which + ';' + Seen.Link(Rec) + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
        Seen: Codeunit "PNR Seen";
    begin
        L.Add('d-get(' + Rec.Note + ';' + Seen.Link(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('d-curr(' + Rec.Note + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        L: Codeunit "PNR Log";
        Seen: Codeunit "PNR Seen";
    begin
        L.Add('d-new(' + Rec."Head No." + ',' + Rec."Task No." + ';' + Seen.Link(Rec) + ')');
    end;

}

page 70014 "PNR Card Decl"
{
    PageType = Card;
    SourceTable = "PNR Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PNR Task Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
            part(Details; "PNR Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head No." = field("Head No."), "Task No." = field("Task No.");
            }
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-open');
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-get(' + Rec."No." + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-curr(' + Rec."No." + ')');
    end;

}

page 70015 "PNR Card Ext"
{
    PageType = Card;
    SourceTable = "PNR Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PNR Task Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-open');
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-get(' + Rec."No." + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-curr(' + Rec."No." + ')');
    end;

}

page 70069 "PNR Card FB"
{
    PageType = Card;
    SourceTable = "PNR Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PNR Task Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
        area(FactBoxes)
        {
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-open');
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-get(' + Rec."No." + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-curr(' + Rec."No." + ')');
    end;

}

pageextension 70043 "PNR Card Ext X" extends "PNR Card Ext"
{
    layout
    {
        addlast(Content)
        {
            part(Details; "PNR Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head No." = field("Head No."), "Task No." = field("Task No.");
            }
        }
    }
}

pageextension 70044 "PNR Card FB X" extends "PNR Card FB"
{
    layout
    {
        addlast(FactBoxes)
        {
            part(Details; "PNR Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head No." = field("Head No."), "Task No." = field("Task No.");
            }
        }
    }
}

table 70038 "PNR Detail NK"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Head No."; Code[10]) {  }
        field(3; "Task No."; Code[10]) {  }
        field(4; Note; Text[20]) {  }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 70070 "PNR Detail NK Part"
{
    PageType = ListPart;
    SourceTable = "PNR Detail NK";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Note; Rec.Note) { ApplicationArea = All; }
                field("Head No."; Rec."Head No.") { ApplicationArea = All; }
                field("Task No."; Rec."Task No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('d-open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        L: Codeunit "PNR Log";
        Seen: Codeunit "PNR Seen NK";
    begin
        L.Add('d-find(' + Which + ';' + Seen.Link(Rec) + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
        Seen: Codeunit "PNR Seen NK";
    begin
        L.Add('d-get(' + Rec.Note + ';' + Seen.Link(Rec) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('d-curr(' + Rec.Note + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        L: Codeunit "PNR Log";
        Seen: Codeunit "PNR Seen NK";
    begin
        L.Add('d-new(' + Rec."Head No." + ',' + Rec."Task No." + ';' + Seen.Link(Rec) + ')');
    end;

}

codeunit 70029 "PNR Seen NK"
{
    procedure Link(var Detail: Record "PNR Detail NK") Result: Text
    begin
        Result := Detail.GetFilters();
        Detail.FilterGroup(4);
        Result += '|' + Detail.GetFilters();
        Detail.FilterGroup(0);
    end;
}

page 70071 "PNR Card NK"
{
    PageType = Card;
    SourceTable = "PNR Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(Lines; "PNR Task Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
            part(Details; "PNR Detail NK Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head No." = field("Head No."), "Task No." = field("Task No.");
            }
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-open');
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-get(' + Rec."No." + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('h-curr(' + Rec."No." + ')');
    end;

}

pageextension 70045 "PNR Card Base X" extends "PNR Card Base"
{
    layout
    {
        addlast(Content)
        {
            part(Details; "PNR Detail Part")
            {
                ApplicationArea = All;
                Provider = Lines;
                SubPageLink = "Head No." = field("Head No."), "Task No." = field("Task No.");
            }
        }
    }
}
