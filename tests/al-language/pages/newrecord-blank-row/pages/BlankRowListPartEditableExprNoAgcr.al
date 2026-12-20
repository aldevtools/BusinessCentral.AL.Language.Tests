// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type, the repeater property Editable, the page's own Editable (property, CurrPage.Editable), open mode,
//   error shape, rows outside the view, AfterGetCurrRecord, system parts, CurrPage.Update, a subscriber that empties the view, calls after the open.
page 54263 "BRW P_E5"
{
    PageType = ListPart;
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
            }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('Init');
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('Open');
        Gate := 999999999;
        if Log.Hide() then begin Rec.FilterGroup(2); Rec.SetRange(Id, 100, 200); Rec.FilterGroup(0); end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BRW Log";
    begin
        Log.NewRec(Rec);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('AGR');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('Ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('QClose');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('Close');
    end;

    var
        Gate: Integer;
}

page 54264 "BRW H P_E5"
{
    PageType = Card;
    SourceTable = "BRW Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
            part(Sub; "BRW P_E5")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('H.Open');
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BRW Log";
    begin
        Log.Step('H.AGR');
    end;
}
