// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-preview-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope (Cloud-compatible)
// Fixtures used: W3 Row (67698)
// local object: the triggers of a report's request page, its layouts and its extension are what is measured; the runs commit
// The reports of codeunit 89687 "RPT ReqPreview Tests". A trigger notes itself with CurrReport.Preview and then runs the body the
// test chose in codeunit 89656 "RPT ReqPreview Bodies".

codeunit 89656 "RPT ReqPreview Bodies"
{
    SingleInstance = true;

    var
        Entries: Text;
        QueryBody: Text;
        CloseBody: Text;
        PreBody: Text;

    procedure Reset(NewQueryBody: Text; NewCloseBody: Text; NewPreBody: Text)
    begin
        Entries := '';
        QueryBody := NewQueryBody;
        CloseBody := NewCloseBody;
        PreBody := NewPreBody;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure QueryClose(CloseAction: Action): Boolean
    var
        Kept: Action;
        Held: Variant;
    begin
        case QueryBody of
            'false':
                exit(false);
            'default':
                exit;
            'error':
                Error('query refuses');
            'false for no OK':
                exit(CloseAction = Action::OK);
            'false for Cancel':
                exit(CloseAction <> Action::Cancel);
            'true for Cancel':
                exit(CloseAction = Action::Cancel);
            'compare':
                begin
                    Add('None=' + Format(CloseAction = Action::None) + ' OK=' + Format(CloseAction = Action::OK) + ' Cancel=' + Format(CloseAction = Action::Cancel)
                      + ' LookupOK=' + Format(CloseAction = Action::LookupOK) + ' LookupCancel=' + Format(CloseAction = Action::LookupCancel)
                      + ' Yes=' + Format(CloseAction = Action::Yes) + ' No=' + Format(CloseAction = Action::No)
                      + ' RunObject=' + Format(CloseAction = Action::RunObject) + ' RunSystem=' + Format(CloseAction = Action::RunSystem));
                    Add('not OK=' + Format(CloseAction <> Action::OK) + ' in OK, LookupOK=' + Format(CloseAction in [Action::OK, Action::LookupOK]));
                    case CloseAction of
                        Action::OK, Action::LookupOK, Action::Yes:
                            Add('case confirmed');
                        Action::Cancel, Action::LookupCancel, Action::No:
                            Add('case cancelled');
                        else
                            Add('case else');
                    end;
                end;
            'write':
                begin
                    Kept := CloseAction;
                    Held := CloseAction;
                    Add('copy=' + Format(Kept) + ' same=' + Format(Kept = CloseAction) + ' variant=' + Format(Held)
                      + ' substitute=' + StrSubstNo('%1', CloseAction) + ' format0=' + Format(CloseAction, 0, 0) + ' format1=' + Format(CloseAction, 0, 1)
                      + ' format2=' + Format(CloseAction, 0, 2) + ' format9=' + Format(CloseAction, 0, 9) + ' length=' + Format(CloseAction, 12) + '|');
                end;
        end;
        exit(true);
    end;

    procedure ClosePage()
    begin
        if CloseBody = 'error' then
            Error('close refuses');
    end;

    procedure PreReport(): Boolean
    begin
        if PreBody = 'error' then
            Error('pre refuses');
        exit(PreBody = 'quit');
    end;

    procedure Column()
    begin
        if PreBody = 'column error' then
            Error('column refuses');
    end;
}

report 89657 "RPT ReqPreview Triggers"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewTriggers.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89658 "RPT ReqPreview Bare"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewBare.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89659 "RPT ReqPreview Query"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewQuery.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89660 "RPT ReqPreview Close"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewClose.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89661 "RPT ReqPreview Rdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewRdlc.rdl';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89662 "RPT ReqPreview Excel"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Excel;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89663 "RPT ReqPreview SaveValues"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewSaveValues.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure SetNum(NewNum: Integer)
    begin
        Num := NewNum;
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89664 "RPT ReqPreview Ext"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewExt.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89665 "RPT ReqPreview NoLayout"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89666 "RPT ReqPreview NoColumn"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89667 "RPT ReqPreview Proc"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89668 "RPT ReqPreview Nested"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            dataitem(Child; "W3 Row")
            {
                PrintOnlyIfDetail = false;

                column(ChildId; Id) { }
                column(ChildNoted; NoteColumn()) { }

                trigger OnAfterGetRecord()
                begin
                    Note('child ' + Format(Child.Id));
                end;
            }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewNested.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

report 89669 "RPT ReqPreview TwoItems"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            RequestFilterFields = Id;
            column(Id; Id) { }
            column(Noted; NoteColumn()) { }

            trigger OnPreDataItem()
            begin
                Note('item filter=[' + Row.GetFilter(Id) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Note('row ' + Format(Row.Id));
            end;
        }

        dataitem(Second; "W3 Row")
        {
            column(SecondId; Id) { }
            column(SecondNoted; NoteColumn()) { }

            trigger OnAfterGetRecord()
            begin
                Note('second ' + Format(Second.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(NumCtl; Num)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Note('open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Note('query ' + Format(CloseAction) + ' num=' + Format(Num));
            exit(Bodies.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Note('close num=' + Format(Num));
            Bodies.ClosePage();
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/RPTReqPreviewTwoItems.docx';
        }
    }

    trigger OnInitReport()
    begin
        Note('init');
    end;

    trigger OnPreReport()
    begin
        Note('pre num=' + Format(Num));
        if Bodies.PreReport() then
            CurrReport.Quit();
    end;

    trigger OnPostReport()
    begin
        Note('post');
    end;

    var
        Bodies: Codeunit "RPT ReqPreview Bodies";
        Num: Integer;

    local procedure Note(Where: Text)
    begin
        Bodies.Add(Where + ' preview=' + Format(CurrReport.Preview()));
    end;

    procedure NoteColumn(): Integer
    begin
        Note('column');
        Bodies.Column();
        exit(Num);
    end;
}

reportextension 89676 "RPT ReqPreview Ext Page" extends "RPT ReqPreview Ext"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Bodies2.Add('ext query ' + Format(CloseAction));
            exit(Bodies2.QueryClose(CloseAction));
        end;

        trigger OnClosePage()
        begin
            Bodies2.Add('ext close');
        end;
    }

    var
        Bodies2: Codeunit "RPT ReqPreview Bodies";
}

// One report statement in a codeunit of its own: Codeunit.Run catches its error.
codeunit 89686 "RPT ReqPreview Start"
{
    TableNo = "W3 Param";

    trigger OnRun()
    var
        Row: Record "W3 Row";
        Triggers: Report "RPT ReqPreview Triggers";
        SaveValues: Report "RPT ReqPreview SaveValues";
    begin
        case Rec.Text1 of
            'Run':
                Report.Run(Rec.ReportId);
            'Run true':
                Report.Run(Rec.ReportId, true);
            'Run true, false, Rec':
                begin
                    Row.SetRange(Id, 2);
                    Report.Run(Rec.ReportId, true, false, Row);
                end;
            'RunModal':
                Report.RunModal(Rec.ReportId);
            'RunModal true':
                Report.RunModal(Rec.ReportId, true);
            'RunModal true, false, Rec':
                begin
                    Row.SetRange(Id, 2);
                    Report.RunModal(Rec.ReportId, true, false, Row);
                end;
            'SaveValues Run':
                SaveValues.Run();
            'SaveValues RunModal':
                SaveValues.RunModal();
            'SaveValues view, Run':
                begin
                    Row.SetRange(Id, 2);
                    SaveValues.SetTableView(Row);
                    SaveValues.Run();
                end;
            'SaveValues view, RunModal':
                begin
                    Row.SetRange(Id, 2);
                    SaveValues.SetTableView(Row);
                    SaveValues.RunModal();
                end;
            'SaveValues global, Run':
                begin
                    SaveValues.SetNum(5);
                    SaveValues.Run();
                end;
            'SaveValues global, RunModal':
                begin
                    SaveValues.SetNum(5);
                    SaveValues.RunModal();
                end;
            'Variable Run':
                Triggers.Run();
            'Variable RunModal':
                Triggers.RunModal();
            'Variable view, UseRequestPage':
                begin
                    Row.SetRange(Id, 2);
                    Triggers.SetTableView(Row);
                    Triggers.UseRequestPage(true);
                    Triggers.Run();
                end;
        end;
    end;
}
