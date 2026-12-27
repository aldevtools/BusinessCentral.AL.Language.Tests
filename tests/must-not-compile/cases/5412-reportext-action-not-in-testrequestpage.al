// @expect AL0132 | 'TestRequestPage MNC Erq Base' does not contain a definition for 'ExtAct'
// Probe (al-runner issue 10580, issue 6924): a TestRequestPage of the base report has no member for an action that a reportextension adds to the request page.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
report 50100 "MNC Erq Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(RowItem; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseTxt; BaseText)
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
        actions
        {
            area(Processing)
            {
                action(BaseAct)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        BaseText: Text[30];
}

reportextension 50101 "MNC Erq Ext Action" extends "MNC Erq Base"
{
    requestpage
    {
        actions
        {
            addlast(Processing)
            {
                action(ExtAct)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

codeunit 50102 "MNC Erq Test"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('RequestPageHandler')]
    procedure RunReport()
    begin
        Report.Run(Report::"MNC Erq Base");
    end;

    [RequestPageHandler]
    procedure RequestPageHandler(var RequestPage: TestRequestPage "MNC Erq Base")
    begin
        RequestPage.BaseAct.Invoke();
        RequestPage.ExtAct.Invoke();
    end;
}
