// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Part of ReportExtRequestPageTriggerOrder.al (see its header): the first file of "RXO Files Base", higher id, name A.
// BC versions: 27, 28, 29

reportextension 92771 "RXO Files A" extends "RXO Files Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('A 92771 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('A 92771 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A 92771 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A 92771 OnClosePage');
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('A 92771 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A 92771 OnPostReport');
    end;
}
