// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QCP Log (99633), LT QCP With Query Close (99635), LT QCP Without Query Close (99636)
//
// A [RequestPageHandler] that raises while the request page has an OnQueryClosePage trigger (runner issue 8194, repro by SShadowS).
// Cells: handler mode (SetValue(0D) so the field's OnValidate raises / valid SetValue then Error in the handler /
// asserterror around the failing SetValue inside the handler, then OK / valid SetValue and OK / Cancel) against a request page whose
// OnQueryClosePage answers false, answers true, or that has none. Each test records the error that reaches the asserterror around
// Report.Run (text and code) and the order of the page and report triggers.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted below is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

report 99635 "LT QCP With Query Close"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(EndingDateField; EndingDate)
                {
                    Caption = 'Ending Date';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QCP Log";
                    begin
                        Log.Add('OnValidate');
                        if EndingDate = 0D then
                            Error('You must specify an ending date.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QCP Log";
        begin
            Log.Add('OnOpenPage');
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QCP Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QCP Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));
            exit(Log.Answer());
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QCP Log";
    begin
        Log.Add('OnPreReport');
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QCP Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}

report 99636 "LT QCP Without Query Close"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(EndingDateField; EndingDate)
                {
                    Caption = 'Ending Date';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QCP Log";
                    begin
                        Log.Add('OnValidate');
                        if EndingDate = 0D then
                            Error('You must specify an ending date.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QCP Log";
        begin
            Log.Add('OnOpenPage');
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QCP Log";
        begin
            Log.Add('OnClosePage');
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QCP Log";
    begin
        Log.Add('OnPreReport');
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QCP Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}
