// @expect AL0162 | 'OnInit' is not a valid trigger
// Probe (al-runner issue 10580, issue 6924): OnInit is not a valid trigger of the request page of a reportextension.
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

reportextension 50101 "MNC Erq Ext Init" extends "MNC Erq Base"
{
    requestpage
    {
        trigger OnInit()
        begin
        end;
    }
}
