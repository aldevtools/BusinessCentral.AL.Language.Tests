// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QR1 Log (96820), LT QR1 Row (96821), reports 96823 to 96829, report extension 96830, test codeunit 96822
//
// Review round 1 of the request page handler error probe (runner issue 8194, runner PR 10885): neighbors of the pinned shape.
// Handler errors and vetoed OK or Cancel against an OnQueryClosePage that answers false, with one fact changed per report:
// a Text field, a value set in OnOpenPage, a state write in OnQueryClosePage, two fields, a dataset, a report extension.
// Handler modes: OK, Cancel, a caught then an uncaught validation error, a direct Error, a text that is not a date, Value assign,
// an error in a procedure, language 1033 and 1031, and writes to a table in the handler with and without Commit.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

report 96823 "LT QR1 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');

        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));

            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');

    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}

report 96824 "LT QR1 Text"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; NameText)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if NameText = '' then
                            Error('You must specify a value.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');

        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));

            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');

    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        NameText: Text[30];
}

report 96825 "LT QR1 OpenSets"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');
            EndingDate := DMY2Date(1, 1, 2026);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));

            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');

    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}

report 96826 "LT QR1 QcpWrites"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');

        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));
            Log.SetState('qcp-ran-' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');
        Log.Add('state=' + Log.State());
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}

report 96827 "LT QR1 Two"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
                }
                field(F2; Other)
                {
                    Caption = 'F2';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F2');

                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');

        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));

            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');

    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
        Other: Integer;
}

report 96828 "LT QR1 Data"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT QR1 Log";
            begin
                Log.Add('OnAfterGetRecord');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');

        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));

            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');

    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}

report 96829 "LT QR1 RepExt"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate)
                {
                    Caption = 'F1';
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR1 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnOpenPage');

        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR1 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));

            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPreReport');

    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        EndingDate: Date;
}

reportextension 96830 "LT QR1 RepExt Ext" extends "LT QR1 RepExt"
{
    trigger OnPreReport()
    var
        Log: Codeunit "LT QR1 Log";
    begin
        Log.Add('ExtOnPreReport');
    end;
}
