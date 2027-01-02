// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables of Data.al, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row matrix (second part); each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type (Card, Document, List, Worksheet, ListPlus), open route, page and repeater Editable, InsertAllowed,
//   SourceTableTemporary, OnFindRecord, error shape (Error text, empty, TestField, ErrorInfo), and the calls after the landing (First, Next, Previous,
//   Last, New, GoToRecord, filter, insert and delete of the last row, Value and SetValue on a row control and on a page variable, Close).
page 54345 "BRX W_Ext"
{
    PageType = Worksheet;
    SourceTable = "BRW Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = Gate <> 999999999;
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
        Log: Codeunit "BRX Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('Open');
        Gate := 999999999;
        if Log.Hide() then begin Rec.FilterGroup(2); Rec.SetRange(Id, 100, 200); Rec.FilterGroup(0); end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRX Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('AGR', Rec);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('AGCR', Rec);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('QClose', Rec);
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRX Log";
    begin
        Log.StepRec('Close', Rec);
    end;

    var
        Gate: Integer;
        PVar: Text[20];
}

pageextension 54300 "BRX W_Ext Ext" extends "BRX W_Ext"
{
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRX Log";
    begin
        Log.Step('ExtNew');
    end;
}
