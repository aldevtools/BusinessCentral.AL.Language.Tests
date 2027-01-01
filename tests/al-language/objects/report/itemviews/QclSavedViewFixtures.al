// Table, log codeunit and SaveValues reports of QCL Saved View Tests. Each stored state has a report of its own: what one run
// stores stays for the next run of the same report.
table 99882 "QCL Saved Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Amount; Integer) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByAmount; Amount) { }
    }
}

codeunit 99872 "QCL Saved Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Clear()
    begin
        Trace := '';
    end;

    procedure Log(Line: Text)
    begin
        Trace += Line + ';';
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;
}

report 99877 "QCL Saved Earlier New"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(First; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Later.SetRange(Grp, 'X');
                Later.SetCurrentKey(Amount);
            end;
        }
        dataitem(Later; "QCL Saved Row")
        {
            RequestFilterFields = "Entry No.";

            trigger OnPreDataItem()
            begin
                State.Log('pre[' + Later.GetFilters() + '|' + Later.CurrentKey() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(Later."Entry No."));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    var
        State: Codeunit "QCL Saved Log";
}

report 99878 "QCL Saved Earlier Kept"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(First; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Later.SetRange(Grp, 'X');
                Later.SetCurrentKey(Amount);
            end;
        }
        dataitem(Later; "QCL Saved Row")
        {
            RequestFilterFields = "Entry No.";

            trigger OnPreDataItem()
            begin
                State.Log('pre[' + Later.GetFilters() + '|' + Later.CurrentKey() + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                State.Log(Format(Later."Entry No."));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    var
        State: Codeunit "QCL Saved Log";
}

report 99879 "QCL Saved Nested New"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Par; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            dataitem(Child; "QCL Saved Row")
            {
                RequestFilterFields = "Entry No.";

                trigger OnPreDataItem()
                begin
                    State.Log('pre' + Format(Par.Number) + '[' + Child.GetFilters() + '|' + Child.CurrentKey() + ']');
                    if Par.Number = 1 then begin
                        Child.SetRange(Grp, 'X');
                        Child.SetCurrentKey(Amount);
                    end;
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log(Format(Child."Entry No."));
                end;
            }
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    var
        State: Codeunit "QCL Saved Log";
}

report 99880 "QCL Saved Nested Kept"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Par; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            dataitem(Child; "QCL Saved Row")
            {
                RequestFilterFields = "Entry No.";

                trigger OnPreDataItem()
                begin
                    State.Log('pre' + Format(Par.Number) + '[' + Child.GetFilters() + '|' + Child.CurrentKey() + ']');
                    if Par.Number = 1 then begin
                        Child.SetRange(Grp, 'X');
                        Child.SetCurrentKey(Amount);
                    end;
                end;

                trigger OnAfterGetRecord()
                begin
                    State.Log(Format(Child."Entry No."));
                end;
            }
        }
    }

    requestpage
    {
        SaveValues = true;
    }

    var
        State: Codeunit "QCL Saved Log";
}
