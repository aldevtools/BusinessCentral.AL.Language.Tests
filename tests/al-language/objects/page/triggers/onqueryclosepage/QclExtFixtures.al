// Fixtures for QclExtTests.al (test codeunit 99853 "QCL Ext Tests"): reports 99852 to 99862 and report extensions 99852 to
// 99862, reports 99866 and 99867. The log codeunit "QCL Ext State" (99852) is SingleInstance and used only by test codeunit 99853.

codeunit 99852 "QCL Ext State"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Start()
    begin
        Trace := '';
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure Log(): Text
    begin
        exit(Trace);
    end;

    procedure WriteFalse(var Value: Boolean)
    begin
        Add('got=' + Format(Value));
        Value := false;
    end;

    procedure ReadOnly(var Value: Boolean)
    begin
        Add('got=' + Format(Value));
    end;
}

// The extension's trigger only has a bare exit.
report 99852 "QCL X Plain"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99852 "QCL X Plain Ext" extends "QCL X Plain"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction));
            exit;
        end;
    }
}

// The extension's trigger calls Clear on its named return value.
report 99853 "QCL X Clear"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99853 "QCL X Clear Ext" extends "QCL X Clear"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction));
            Clear(Result);
            State.Add('now=' + Format(Result));
        end;
    }
}

// The extension's trigger passes its return value by reference to a procedure that sets it to false.
report 99854 "QCL X Writes"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99854 "QCL X Writes Ext" extends "QCL X Writes"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction));
            State.WriteFalse(Result);
        end;
    }
}

// The extension's trigger passes its return value by reference to a procedure that only reads it.
report 99855 "QCL X Reads"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99855 "QCL X Reads Ext" extends "QCL X Reads"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction));
            State.ReadOnly(Result);
        end;
    }
}

// The report's own trigger answers No. No report extension.
report 99856 "QCL X Veto"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if Choice = 'bad' then
                            Error('bad choice');
                    end;
                }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction) + ' ' + Choice);
            exit(false);
        end;

        trigger OnClosePage()
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('C');
        end;
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    trigger OnPostReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Post=' + Choice);
    end;

    var
        Choice: Text;
}

// The report's own trigger answers No. Its report extension has no requestpage section.
report 99857 "QCL X Veto Extended"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if Choice = 'bad' then
                            Error('bad choice');
                    end;
                }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction) + ' ' + Choice);
            exit(false);
        end;

        trigger OnClosePage()
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('C');
        end;
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    trigger OnPostReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Post=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99857 "QCL X Veto Extended Ext" extends "QCL X Veto Extended"
{
    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('XPre');
    end;
}

// Two report extensions with an OnQueryClosePage trigger each.
report 99858 "QCL X Two"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99858 "QCL X Two A" extends "QCL X Two"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('A ' + Format(CloseAction));
            Clear(Result);
        end;
    }
}

reportextension 99859 "QCL X Two B" extends "QCL X Two"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('B ' + Format(CloseAction));
            exit;
        end;
    }
}

// The report's own trigger answers Yes, the extension's trigger answers No.
report 99859 "QCL X Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('Q ' + Format(CloseAction));
            exit(true);
        end;
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99860 "QCL X Base Ext" extends "QCL X Base"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('A ' + Format(CloseAction));
            Clear(Result);
        end;
    }
}

// The extension adds a field and its trigger reads it.
report 99860 "QCL X Field"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99861 "QCL X Field Ext" extends "QCL X Field"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtCtl; ExtChoice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('A ' + Format(CloseAction) + ' ' + ExtChoice);
            Clear(Result);
        end;
    }

    var
        ExtChoice: Text;
}

// One extension whose trigger answers No, run with RunModal.
report 99861 "QCL X One"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99862 "QCL X One Ext" extends "QCL X One"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('A ' + Format(CloseAction));
            Clear(Result);
        end;
    }
}

// One extension whose trigger only has a bare exit, run with RunModal.
report 99862 "QCL X Yes"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Ext State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99856 "QCL X Yes Ext" extends "QCL X Yes"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            State: Codeunit "QCL Ext State";
        begin
            State.Add('A ' + Format(CloseAction));
            exit;
        end;
    }
}

// A report with a data item and its own trigger that answers No.
report 99866 "QCL X Rows"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Num; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                State.Add('PreItem=' + Num.GetFilters());
            end;

            trigger OnAfterGetRecord()
            begin
                State.Add('Rec' + Format(Num.Number));
            end;

            trigger OnPostDataItem()
            begin
                State.Add('PostItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            State.Add('Q ' + Format(CloseAction) + ' ' + Choice);
            exit(false);
        end;

        trigger OnClosePage()
        begin
            State.Add('C');
        end;
    }

    trigger OnInitReport()
    begin
        State.Add('Init');
    end;

    trigger OnPreReport()
    begin
        State.Add('Pre=' + Choice);
    end;

    trigger OnPostReport()
    begin
        State.Add('Post=' + Choice);
    end;

    var
        State: Codeunit "QCL Ext State";
        Choice: Text;
}

// A report without a dataset whose trigger answers No.
report 99867 "QCL X No Items"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            exit(false);
        end;
    }

    var
        Choice: Text;
}
