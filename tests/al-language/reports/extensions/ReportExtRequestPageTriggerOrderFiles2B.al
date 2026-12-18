// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Part of ReportExtRequestPageTriggerOrder.al (see its header): the second file of "RXO Files2 Base", lower id, name A.
// BC versions: 27, 28, 29

reportextension 92773 "RXO Files2 A" extends "RXO Files2 Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('A 92773 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('A 92773 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A 92773 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A 92773 OnClosePage');
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('A 92773 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A 92773 OnPostReport');
    end;
}
