// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: none (tables 70022 70026, codeunit 70016, pages 70011 70013)
// Base objects of the cells in testpage/parts/ProviderNoRowPart*: a Card with a ListPart Lines. One of those test files extends the
// card from another app, as a partner app extends a Microsoft card.
// singleinstance-shared-on-purpose: "PNR Log" is read by the pages of these cells; every test empties it before it opens a page.

table 70022 "PNR Head"
{
    fields
    {
        field(1; "No."; Code[10]) {  }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 70026 "PNR Task"
{
    fields
    {
        field(1; "Head No."; Code[10]) {  }
        field(2; "Task No."; Code[10]) {  }
        field(3; Info; Text[20]) {  }
    }
    keys
    {
        key(PK; "Head No.", "Task No.") { Clustered = true; }
    }
}

codeunit 70016 "PNR Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

page 70011 "PNR Task Part"
{
    PageType = ListPart;
    SourceTable = "PNR Task";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Task No."; Rec."Task No.") { ApplicationArea = All; }
                field(Info; Rec.Info) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('l-open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('l-find(' + Which + ';' + Rec.GetFilter("Head No.") + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('l-get(' + Rec."Task No." + ')');
    end;

    trigger OnAfterGetCurrRecord()
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('l-curr(' + Rec."Task No." + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        L: Codeunit "PNR Log";
    begin
        L.Add('l-new(' + Rec."Task No." + ')');
    end;

}

page 70013 "PNR Card Base"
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
