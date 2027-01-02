// Fixtures for QclFormTests.al (test codeunit 99855 "QCL Form Tests"): reports 99863 to 99865 and report extension 99863. The
// log codeunit "QCL Form State" (99854) is SingleInstance and used only by test codeunit 99855.

codeunit 99854 "QCL Form State"
{
    SingleInstance = true;

    var
        Trace: Text;
        Answer: Boolean;

    procedure Start(NewAnswer: Boolean)
    begin
        Trace := '';
        Answer := NewAnswer;
    end;

    procedure Says(): Boolean
    begin
        exit(Answer);
    end;

    procedure Add(Entry: Text)
    begin
        Trace += Entry + ';';
    end;

    procedure Log(): Text
    begin
        exit(Trace);
    end;
}

// The report's own trigger answers No through Clear.
report 99863 "QCL F Own"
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

        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Form State";
        begin
            State.Add('Q ' + Format(CloseAction));
            Clear(Result);
        end;
    }

    trigger OnPreReport()
    var
        State: Codeunit "QCL Form State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

// Only the report extension's trigger answers No through Clear.
report 99864 "QCL F Ext"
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
        State: Codeunit "QCL Form State";
    begin
        State.Add('Pre=' + Choice);
    end;

    var
        Choice: Text;
}

reportextension 99863 "QCL F Ext A" extends "QCL F Ext"
{
    requestpage
    {
        trigger OnQueryClosePage(CloseAction: Action) Result: Boolean
        var
            State: Codeunit "QCL Form State";
        begin
            State.Add('A ' + Format(CloseAction));
            Clear(Result);
        end;
    }
}

// A report with a data item. The trigger answers what the test asks for.
report 99865 "QCL F Rows"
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
            exit(State.Says());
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
        State: Codeunit "QCL Form State";
        Choice: Text;
}
