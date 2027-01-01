// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: the CEM fixtures of CemFixtures.al (codeunit 99503 "CEM Cfg" logs and fails on request)
// Area: errors and unhandled UI when a page closes: the lookup of a TableRelation field from a List page, when the lookup page carries
//   more code than the plain "CEM Codes" (an action and an OnOpenPage trigger, a page extension with triggers, an event subscriber)
// local object: the lookup pages need switchable code of their own; "CEM Codes" is shared by about a hundred other cells and stays plain
// BC versions: 27, 28, 29
// File: The fixtures of CemLookupPageCodeTests.al: a List page "CEM List X" over "CEM Row X" with three TableRelation fields, each to a code
//   table whose LookupPageId is a list page with other code: "CEM Codes A" (an action and OnOpenPage), "CEM Codes B" (extended by a page
//   extension with OnOpenPage and OnClosePage), "CEM Codes C" (an event subscriber codeunit on its OnOpenPage and OnClosePage).
//   Every page logs through "CEM Cfg" and fails on request, as the pages of CemFixtures.al do.

table 99655 "CEM Row X"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; RefA; Code[10]) { TableRelation = "CEM Code A"; }
        field(4; RefB; Code[10]) { TableRelation = "CEM Code B"; }
        field(5; RefC; Code[10]) { TableRelation = "CEM Code C"; }
        field(6; RefD; Code[10]) { TableRelation = "CEM Code D"; }
        field(7; RefE; Code[10]) { TableRelation = "CEM Code E"; }
        field(8; RefF; Code[10]) { TableRelation = "CEM Code F"; }
        field(9; RefG; Code[10]) { TableRelation = "CEM Code G"; }
        field(10; RefH; Code[10]) { TableRelation = "CEM Code H"; }
        field(11; RefI; Code[10]) { TableRelation = "CEM Code I"; }
        field(12; RefK; Code[10]) { TableRelation = "CEM Code K"; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99656 "CEM Code A"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes A";
    DrillDownPageId = "CEM Codes A";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99657 "CEM Code B"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes B";
    DrillDownPageId = "CEM Codes B";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99658 "CEM Code C"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes C";
    DrillDownPageId = "CEM Codes C";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 99659 "CEM List X"
{
    PageType = List;
    SourceTable = "CEM Row X";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(RefA; Rec.RefA) { ApplicationArea = All; }
                field(RefB; Rec.RefB) { ApplicationArea = All; }
                field(RefC; Rec.RefC) { ApplicationArea = All; }
                field(RefD; Rec.RefD) { ApplicationArea = All; }
                field(RefE; Rec.RefE) { ApplicationArea = All; }
                field(RefF; Rec.RefF) { ApplicationArea = All; }
                field(RefG; Rec.RefG) { ApplicationArea = All; }
                field(RefH; Rec.RefH) { ApplicationArea = All; }
                field(RefI; Rec.RefI) { ApplicationArea = All; }
                field(RefK; Rec.RefK) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('listx', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('listx');
    end;
}

page 99660 "CEM Codes A"
{
    PageType = List;
    SourceTable = "CEM Code A";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CemPing)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Cfg.Add('A-ping');
                end;
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesA');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesA', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesA');
    end;
}

page 99661 "CEM Codes B"
{
    PageType = List;
    SourceTable = "CEM Code B";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesB', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesB');
    end;
}

pageextension 99662 "CEM Codes B Ext" extends "CEM Codes B"
{
    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-extB');
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('extB');
    end;
}

page 99663 "CEM Codes C"
{
    PageType = List;
    SourceTable = "CEM Code C";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesC', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesC');
    end;
}

codeunit 99664 "CEM Codes C Subscribers"
{
    EventSubscriberInstance = StaticAutomatic;

    [EventSubscriber(ObjectType::Page, Page::"CEM Codes C", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpenCodesC()
    var
        Cfg: Codeunit "CEM Cfg";
    begin
        Cfg.Add('O-subC');
    end;

    [EventSubscriber(ObjectType::Page, Page::"CEM Codes C", 'OnClosePageEvent', '', false, false)]
    local procedure OnCloseCodesC()
    var
        Cfg: Codeunit "CEM Cfg";
    begin
        Cfg.Closed('subC');
    end;
}

// ---- the lookup pages that carry the triggers the platform schedules itself (al-runner 10499, review of the runner change) ----
// Pages D to I and K, each a List with Editable = false over its own code table, as page A above. They differ in the page code:
//   D: OnOpenPage, OnAfterGetRecord ('R:' + code), OnAfterGetCurrRecord ('C:' + code), OnQueryClosePage, OnClosePage
//   E: OnOpenPage that filters Rec in filter group 2 to the second row and on
//   F: OnOpenPage that calls FindLast
//   G: OnOpenPage; a page extension declares OnAfterGetRecord and OnAfterGetCurrRecord
//   H: OnOpenPage; a subscriber codeunit listens to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent
//   I: OnOpenPage and OnClosePage; two page extensions declare OnOpenPage and OnClosePage (both in this app)
//   K: as A, with CardPageID set
// "CEM Card X" is a Card over "CEM Row X" with the fields RefA and RefD, the origin of the control cells.

table 99704 "CEM Code D"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes D";
    DrillDownPageId = "CEM Codes D";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99705 "CEM Code E"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes E";
    DrillDownPageId = "CEM Codes E";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99706 "CEM Code F"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes F";
    DrillDownPageId = "CEM Codes F";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99707 "CEM Code G"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes G";
    DrillDownPageId = "CEM Codes G";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99708 "CEM Code H"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes H";
    DrillDownPageId = "CEM Codes H";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99709 "CEM Code I"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes I";
    DrillDownPageId = "CEM Codes I";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99710 "CEM Code K"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes K";
    DrillDownPageId = "CEM Codes K";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 99711 "CEM Codes D"
{
    PageType = List;
    SourceTable = "CEM Code D";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesD');
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Add('R:' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Add('C:' + Rec."Code");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesD', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesD');
    end;
}

page 99712 "CEM Codes E"
{
    PageType = List;
    SourceTable = "CEM Code E";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesE');
        Rec.FilterGroup(2);
        Rec.SetFilter("Code", 'E2..');
        Rec.FilterGroup(0);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesE', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesE');
    end;
}

page 99713 "CEM Codes F"
{
    PageType = List;
    SourceTable = "CEM Code F";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesF');
        Rec.FindLast();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesF', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesF');
    end;
}

page 99714 "CEM Codes G"
{
    PageType = List;
    SourceTable = "CEM Code G";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesG');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesG', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesG');
    end;
}

page 99715 "CEM Codes H"
{
    PageType = List;
    SourceTable = "CEM Code H";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesH');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesH', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesH');
    end;
}

page 99716 "CEM Codes I"
{
    PageType = List;
    SourceTable = "CEM Code I";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesI');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesI', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesI');
    end;
}

page 99717 "CEM Codes K"
{
    PageType = List;
    SourceTable = "CEM Code K";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    CardPageID = "CEM Code Card K";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-codesK');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('codesK', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('codesK');
    end;
}

page 99719 "CEM Code Card K"
{
    PageType = Card;
    SourceTable = "CEM Code K";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

page 99718 "CEM Card X"
{
    PageType = Card;
    SourceTable = "CEM Row X";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(RefA; Rec.RefA) { ApplicationArea = All; }
            field(RefD; Rec.RefD) { ApplicationArea = All; }
        }
    }
}

pageextension 99720 "CEM Codes G Ext" extends "CEM Codes G"
{
    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnAfterGetRecord()
    begin
        Cfg.Add('R-extG:' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.Add('C-extG:' + Rec."Code");
    end;
}

pageextension 99721 "CEM Codes I Ext One" extends "CEM Codes I"
{
    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-extI1');
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('extI1');
    end;
}

pageextension 99722 "CEM Codes I Ext Two" extends "CEM Codes I"
{
    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnOpenPage()
    begin
        Cfg.Add('O-extI2');
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('extI2');
    end;
}

codeunit 99723 "CEM Codes H Subscribers"
{
    EventSubscriberInstance = StaticAutomatic;

    [EventSubscriber(ObjectType::Page, Page::"CEM Codes H", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnGetRecordCodesH(var Rec: Record "CEM Code H")
    var
        Cfg: Codeunit "CEM Cfg";
    begin
        Cfg.Add('R-subH:' + Rec."Code");
    end;

    [EventSubscriber(ObjectType::Page, Page::"CEM Codes H", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnGetCurrRecordCodesH(var Rec: Record "CEM Code H")
    var
        Cfg: Codeunit "CEM Cfg";
    begin
        Cfg.Add('C-subH:' + Rec."Code");
    end;
}
