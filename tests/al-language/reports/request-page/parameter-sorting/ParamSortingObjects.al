// Fixtures for ReportParameterSortingTests.al (codeunit 95601). Every report logs, per data item run, '[CurrentKey|Ascending]'
// in OnPreDataItem and then the "No." of each row, so one string shows the key, the direction and the row order.

table 95602 "PSO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Code[10]) { }
        field(3; Name; Code[10]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByGrp; Grp) { }
    }
}

table 95603 "PSO Group"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 95604 "PSO Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 95600 "PSO Log"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Reset()
    begin
        Log := '';
    end;

    procedure Add(T: Text)
    begin
        Log += T;
    end;

    procedure Get(): Text
    begin
        exit(Log);
    end;
}

// No DataItemTableView.
report 95600 "PSO Open"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            column(No; "No.") { }

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95601 "PSO Sort No"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = sorting("No.");
            column(No; "No.") { }

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95602 "PSO Where"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = where("No." = filter(1 .. 5));

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95603 "PSO Sort Grp Desc"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = sorting(Grp) order(descending);

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95604 "PSO Sort Where"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = sorting("No.") where("No." = filter(1 .. 5));

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

// Sorts by a field that no key starts with.
report 95605 "PSO Sort No Key"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = sorting(Name);

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95606 "PSO Order Only"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = order(descending);

            trigger OnPreDataItem()
            begin
                L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

// The parameters name the nested data item.
report 95607 "PSO Child Open"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Head; "PSO Group")
        {
            dataitem(Row; "PSO Row")
            {
                DataItemLink = Grp = field(Code);

                trigger OnPreDataItem()
                begin
                    L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
                end;

                trigger OnAfterGetRecord()
                begin
                    L.Add(Format(Row."No."));
                end;
            }
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95608 "PSO Child Sort"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Head; "PSO Group")
        {
            dataitem(Row; "PSO Row")
            {
                DataItemTableView = sorting("No.");
                DataItemLink = Grp = field(Code);

                trigger OnPreDataItem()
                begin
                    L.Add('[' + Row.CurrentKey + '|' + Format(Row.Ascending) + ']');
                end;

                trigger OnAfterGetRecord()
                begin
                    L.Add(Format(Row."No."));
                end;
            }
        }
    }

    var
        L: Codeunit "PSO Log";
}

// The two reports for Report.SaveAs: not ProcessingOnly, and they log the rows only.
report 95609 "PSO Save Sort No"
{
    dataset
    {
        dataitem(Row; "PSO Row")
        {
            DataItemTableView = sorting("No.");
            column(No; "No.") { }

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}

report 95610 "PSO Save Open"
{
    dataset
    {
        dataitem(Row; "PSO Row")
        {
            column(No; "No.") { }

            trigger OnAfterGetRecord()
            begin
                L.Add(Format(Row."No."));
            end;
        }
    }

    var
        L: Codeunit "PSO Log";
}
