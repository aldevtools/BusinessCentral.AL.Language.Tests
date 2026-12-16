// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-test-requestpage
// Scope: in-scope
// Fixtures used: LT QR2 Log (96881), reports 96360 to 96363, test codeunit 96364
//
// Review round 2 of the request page handler error probe (runner issue 8194, runner PR 10885): the values the report reads from
// the request page (logged in OnPreReport and in OnAfterGetRecord) after a vetoed OK or Cancel, with OnQueryClosePage answering false.
// Fields of the type Date, Text, Decimal, Code, Boolean and Option, a Date field set in OnOpenPage, a data item with a request filter
// field, and an Integer and a DateTime field. Handler modes: OK, Cancel, a SetValue before and after the OK, none.
//
// Probe: written against a local BC 27.5, 28.5 and 29.0 service tier; every literal asserted is what those tiers produced.
// BC versions: 27, 28, 29 (identical on all three)

report 96360 "LT QR2 Vals"
{
    ProcessingOnly = true;
    UsageCategory = None;
    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = where(Number = filter(1));

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT QR2 Log";
            begin
                Log.Add('OnAfterGetRecord ' + Vals());
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate) { Caption = 'F1'; ApplicationArea = All; 
                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR2 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
 }
                field(F2; NameText) { Caption = 'F2'; ApplicationArea = All;  }
                field(F3; Amount) { Caption = 'F3'; ApplicationArea = All;  }
                field(F4; CodeVal) { Caption = 'F4'; ApplicationArea = All;  }
                field(F5; Flag) { Caption = 'F5'; ApplicationArea = All;  }
                field(F6; Opt) { Caption = 'F6'; ApplicationArea = All;  }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnOpenPage');
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPreReport ' + Vals());
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPostReport');
    end;

    local procedure Vals(): Text
    begin
        exit('D=' + Format(EndingDate, 0, 9) + ' T=' + NameText + ' N=' + Format(Amount, 0, 9) + ' C=' + CodeVal + ' B=' + Format(Flag, 0, 9) + ' O=' + Format(Opt));
    end;

    var
        EndingDate: Date;
        NameText: Text[30];
        Amount: Decimal;
        CodeVal: Code[10];
        Flag: Boolean;
        Opt: Option First,Second,Third;
}

report 96361 "LT QR2 ValsOpen"
{
    ProcessingOnly = true;
    UsageCategory = None;
    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = where(Number = filter(1));

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT QR2 Log";
            begin
                Log.Add('OnAfterGetRecord ' + Vals());
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate) { Caption = 'F1'; ApplicationArea = All; 
                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR2 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
 }
                field(F2; NameText) { Caption = 'F2'; ApplicationArea = All;  }
                field(F3; Amount) { Caption = 'F3'; ApplicationArea = All;  }
                field(F4; CodeVal) { Caption = 'F4'; ApplicationArea = All;  }
                field(F5; Flag) { Caption = 'F5'; ApplicationArea = All;  }
                field(F6; Opt) { Caption = 'F6'; ApplicationArea = All;  }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnOpenPage');
            EndingDate := DMY2Date(30, 6, 2025);
            NameText := 'init';
            Amount := 1.5;
            CodeVal := 'IN';
            Flag := true;
            Opt := Opt::First;
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPreReport ' + Vals());
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPostReport');
    end;

    local procedure Vals(): Text
    begin
        exit('D=' + Format(EndingDate, 0, 9) + ' T=' + NameText + ' N=' + Format(Amount, 0, 9) + ' C=' + CodeVal + ' B=' + Format(Flag, 0, 9) + ' O=' + Format(Opt));
    end;

    var
        EndingDate: Date;
        NameText: Text[30];
        Amount: Decimal;
        CodeVal: Code[10];
        Flag: Boolean;
        Opt: Option First,Second,Third;
}

report 96362 "LT QR2 Filter"
{
    ProcessingOnly = true;
    UsageCategory = None;
    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 3));
            RequestFilterFields = Number;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "LT QR2 Log";
            begin
                Log.Add('OnAfterGetRecord:' + Format(Int.Number) + ' ' + Vals());
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; EndingDate) { Caption = 'F1'; ApplicationArea = All; 
                    trigger OnValidate()
                    var
                        Log: Codeunit "LT QR2 Log";
                    begin
                        Log.Add('OnValidate:F1');
                        if EndingDate = 0D then
                            Error('You must specify a value.');
                    end;
 }
                field(F2; NameText) { Caption = 'F2'; ApplicationArea = All;  }
                field(F3; Amount) { Caption = 'F3'; ApplicationArea = All;  }
                field(F4; CodeVal) { Caption = 'F4'; ApplicationArea = All;  }
                field(F5; Flag) { Caption = 'F5'; ApplicationArea = All;  }
                field(F6; Opt) { Caption = 'F6'; ApplicationArea = All;  }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnOpenPage');
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPreReport ' + Vals() + ' filter[' + Int.GetFilter(Number) + ']');
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPostReport');
    end;

    local procedure Vals(): Text
    begin
        exit('D=' + Format(EndingDate, 0, 9) + ' T=' + NameText + ' N=' + Format(Amount, 0, 9) + ' C=' + CodeVal + ' B=' + Format(Flag, 0, 9) + ' O=' + Format(Opt));
    end;

    var
        EndingDate: Date;
        NameText: Text[30];
        Amount: Decimal;
        CodeVal: Code[10];
        Flag: Boolean;
        Opt: Option First,Second,Third;
}

report 96363 "LT QR2 Other"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Int; Integer)
        {
            DataItemTableView = where(Number = filter(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F1; Count) { Caption = 'F1'; ApplicationArea = All; }
                field(F2; Stamp) { Caption = 'F2'; ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnOpenPage');
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnClosePage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "LT QR2 Log";
        begin
            Log.Add('OnQueryClosePage:' + Format(CloseAction));
            exit(false);
        end;
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPreReport C=' + Format(Count, 0, 9) + ' S=' + Format(Stamp, 0, 9));
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT QR2 Log";
    begin
        Log.Add('OnPostReport');
    end;

    var
        Count: Integer;
        Stamp: DateTime;
}
