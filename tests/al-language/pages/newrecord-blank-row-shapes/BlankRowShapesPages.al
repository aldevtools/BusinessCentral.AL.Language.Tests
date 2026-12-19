// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: pages, tables and the SingleInstance log of the blank-row shapes probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924, pull request 10950 review findings; every literal asserted below is what BC produced on 27.5, 28.5 and 29.0.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row (open pull request) pins the empty-view open of the plain page types,
//   the held OnNewRecord error and the calls on the blank row. The cells here add what that folder does not hold: the calls after a row appears,
//   page variable and Rec field controls after the held error, InsertAllowed = false with the repeater Editable true and false, pages with a part,
//   a handed record whose filter excludes the blank row, OpenNew over a table with rows, TestField after a filter, a Card with Editable = false,
//   and the number of OnFindRecord reads under Page.Run and RunModal.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page; the trail records which page triggers run and in what order,
//   and each call after the open records its result or error text.
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it with Start() first and no test reads what another left
page 55050 "BRY Part"
{
    PageType = ListPart;
    SourceTable = "BRY Det";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('POpen');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('PNew');
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('PAGCR');
    end;
}

page 55051 "BRY C0"
{
    PageType = Card;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55053 "BRY W0"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55055 "BRY W0G"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Top)
            {
                field(PV; PVar) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55057 "BRY X0"
{
    PageType = ListPlus;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Top)
            {
                field(PV; PVar) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55059 "BRY X0R"
{
    PageType = ListPlus;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55061 "BRY L0"
{
    PageType = List;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55063 "BRY L_NI_T"
{
    PageType = List;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55065 "BRY L_NI_F"
{
    PageType = List;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55067 "BRY W_NI_T"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55069 "BRY W_NI_F"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55071 "BRY W_Den"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55073 "BRY L_Den"
{
    PageType = List;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55075 "BRY C_Part"
{
    PageType = Card;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
            part(Sub; "BRY Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55077 "BRY W_DenPart"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
            part(Sub; "BRY Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55079 "BRY L_NIPart"
{
    PageType = List;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
            part(Sub; "BRY Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55081 "BRY W_Part"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
            part(Sub; "BRY Part")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55083 "BRY C_PgEd"
{
    PageType = Card;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        PVar: Text[20];
}

page 55085 "BRY C_Find"
{
    PageType = Card;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Find');
        exit(Rec.Find(Which));
    end;

    var
        PVar: Text[20];
}

page 55087 "BRY L_Find"
{
    PageType = List;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Find');
        exit(Rec.Find(Which));
    end;

    var
        PVar: Text[20];
}

page 55089 "BRY W_Find"
{
    PageType = Worksheet;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(PV; PVar) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Find');
        exit(Rec.Find(Which));
    end;

    var
        PVar: Text[20];
}

page 55091 "BRY X_Find"
{
    PageType = ListPlus;
    SourceTable = "BRY Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Top)
            {
                field(PV; PVar) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Delete();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Open');
        if Log.Hide() then begin
            Rec.FilterGroup(2);
            Rec.SetRange(Id, 100, 200);
            Rec.FilterGroup(0);
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRY Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRY Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "BRY Log";
    begin
        Log.Step('Find');
        exit(Rec.Find(Which));
    end;

    var
        PVar: Text[20];
}
