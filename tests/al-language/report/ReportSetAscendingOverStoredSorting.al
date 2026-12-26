// A run of a SaveValues report variable whose request page stored a descending sorting, when the caller gives the second
// data item a view with a descending direction (SetTableView) and a procedure of the report calls SetAscending.
// The expected text is the rows the run reads: '|' opens a data item, then one digit per row.
table 95562 "RSA Row Plain"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

table 95563 "RSA Row Sorted"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Grp; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByGrp; Grp) { }
    }
}

codeunit 95562 "RSA Rows"
{
    SingleInstance = true;

    var
        Rows: Text;

    procedure Clear()
    begin
        Rows := '';
    end;

    procedure Add(NewRows: Text)
    begin
        Rows += NewRows;
    end;

    procedure Get(): Text
    begin
        exit(Rows);
    end;
}

report 95562 "RSA Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Plain; "RSA Row Plain")
        {
            RequestFilterFields = "No.";

            trigger OnPreDataItem()
            begin
                Log.Add('|');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add(Format("No."));
            end;
        }
        dataitem(Sorted; "RSA Row Sorted")
        {
            DataItemTableView = sorting(Grp) where("No." = filter(<> 5));
            RequestFilterFields = "No.";

            trigger OnPreDataItem()
            begin
                Log.Add('|');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add(Format("No."));
            end;
        }
    }

    requestpage
    {
        SaveValues = true;
        layout
        {
            area(Content)
            {
                field(Qty; Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "RSA Rows";
        Qty: Integer;

    procedure SetDescending()
    begin
        Plain.SetAscending("No.", false);
        Sorted.SetAscending("No.", false);
    end;
}

codeunit 95563 "RSA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RSA Rows";

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure SetAscending_CallersDescendingView()
    var
        SortedRow: Record "RSA Row Sorted";
        Saved: Report "RSA Report";
    begin
        Store();
        SortedRow.SetCurrentKey(Grp);
        SortedRow.Ascending(false);
        Saved.SetTableView(SortedRow);
        Saved.SetDescending();
        Saved.UseRequestPage(false);
        Saved.RunModal();
        if Log.Get() <> '|54321|3142' then
            Error('rows %1, expected %2', Log.Get(), '|54321|3142');
    end;

    // Stores a request page whose caller gave both data items a descending view.
    local procedure Store()
    var
        PlainRow: Record "RSA Row Plain";
        SortedRow: Record "RSA Row Sorted";
        Saved: Report "RSA Report";
        ObjectOptions: Record "Object Options";
        No: Integer;
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"RSA Report");
        ObjectOptions.DeleteAll();
        for No := 1 to 5 do begin
            PlainRow."No." := No;
            PlainRow.Grp := 1 + No mod 2;
            PlainRow.Insert();
            SortedRow."No." := No;
            SortedRow.Grp := 1 + No mod 2;
            SortedRow.Insert();
        end;
        Commit();
        PlainRow.Ascending(false);
        SortedRow.Ascending(false);
        Saved.SetTableView(PlainRow);
        Saved.SetTableView(SortedRow);
        Saved.RunModal();
        Commit();
        Log.Clear();
    end;

    [RequestPageHandler]
    procedure PageHandler(var RequestPage: TestRequestPage "RSA Report")
    begin
        RequestPage.OK().Invoke();
    end;
}
