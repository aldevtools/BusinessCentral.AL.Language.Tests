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
