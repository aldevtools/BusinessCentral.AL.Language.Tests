// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Part of ReportExtRequestPageTriggerOrder.al (see its header): the first file of "RXO Files2 Base", higher id, name B.
// BC versions: 27, 28, 29

reportextension 92774 "RXO Files2 B" extends "RXO Files2 Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('B 92774 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('B 92774 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B 92774 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B 92774 OnClosePage');
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('B 92774 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B 92774 OnPostReport');
    end;
}
