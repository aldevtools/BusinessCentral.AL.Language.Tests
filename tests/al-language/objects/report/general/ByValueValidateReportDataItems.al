// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); BVR Row, BVR Log and BVR Reader of ByValueReportCallerObjects.al; own reports
//   74415, 74416, 74418..74420 and codeunit 74429 "BVX Item Tests"
// local object: the by-value view when a report validates the record of its own data item (al-runner issue 10586). The OnValidate of
//   the field Code of BVR Row hands Rec on by value; ByValueValidateReportShapes.al measures the same Validate on a local variable.
// Rule pinned here: the copy has no filter, is not temporary, counts all five stored rows and holds the unsaved Code, whatever
//   view the data item has. The data item's record keeps its own view. BC 27.5, 28.5 and 29.0 give the same readings.

// Use(At): the OnAfterGetRecord call that validates; 0 = OnPostDataItem, -1 = OnPreDataItem.
report 74415 "BVX Item"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "BVR Row")
        {
            trigger OnPreDataItem()
            begin
                if At = -1 then
                    ValidateItem();
            end;

            trigger OnAfterGetRecord()
            begin
                Calls += 1;
                if Calls = At then
                    ValidateItem();
            end;

            trigger OnPostDataItem()
            begin
                if At = 0 then
                    ValidateItem();
            end;
        }
    }

    var
        At: Integer;
        Calls: Integer;

    procedure Use(NewAt: Integer)
    begin
        At := NewAt;
    end;

    local procedure ValidateItem()
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller before', Item);
        Item.Amount := 999;
        Item.Validate(Code, 'X');
        Reader.Record('caller after', Item);
    end;
}

// A dataset column, and a DataItemTableView with a sorting.
report 74416 "BVX Column"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "BVR Row")
        {
            column(Name; Name) { }

            trigger OnAfterGetRecord()
            var
                Reader: Codeunit "BVR Reader";
            begin
                Calls += 1;
                if Calls <> 1 then
                    exit;
                Reader.Record('caller before', Item);
                Item.Amount := 999;
                Item.Validate(Code, 'X');
                Reader.Record('caller after', Item);
            end;
        }
    }

    var
        Calls: Integer;
}

// Use(At): 1..3 = that call of the nested data item, 0 = its OnPostDataItem, 9 = OnPostDataItem of the upper one.
report 74418 "BVX Linked"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Upper; "BVR Row")
        {
            DataItemTableView = sorting(Id) where(Id = const(3));

            dataitem(Lower; "BVR Row")
            {
                DataItemLink = Status = field(Status);

                trigger OnAfterGetRecord()
                begin
                    Calls += 1;
                    if Calls = At then
                        ValidateLower();
                end;

                trigger OnPostDataItem()
                begin
                    if At = 0 then
                        ValidateLower();
                end;
            }

            trigger OnPostDataItem()
            var
                Reader: Codeunit "BVR Reader";
            begin
                if At <> 9 then
                    exit;
                Reader.Record('caller before', Upper);
                Upper.Amount := 999;
                Upper.Validate(Code, 'X');
                Reader.Record('caller after', Upper);
            end;
        }
    }

    var
        At: Integer;
        Calls: Integer;

    procedure Use(NewAt: Integer)
    begin
        At := NewAt;
    end;

    local procedure ValidateLower()
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller before', Lower);
        Lower.Amount := 999;
        Lower.Validate(Code, 'X');
        Reader.Record('caller after', Lower);
    end;
}

// A temporary data item with three rows. Use(At): the OnAfterGetRecord call, 0 = OnPostDataItem.
report 74419 "BVX Temp"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "BVR Row")
        {
            UseTemporary = true;

            trigger OnPreDataItem()
            var
                i: Integer;
            begin
                for i := 1 to 3 do begin
                    Item.Init();
                    Item.Id := 10 + i;
                    Item.Name := 'T';
                    Item.Insert();
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                Calls += 1;
                if Calls = At then
                    ValidateItem();
            end;

            trigger OnPostDataItem()
            begin
                if At = 0 then
                    ValidateItem();
            end;
        }
    }

    var
        At: Integer;
        Calls: Integer;

    procedure Use(NewAt: Integer)
    begin
        At := NewAt;
    end;

    local procedure ValidateItem()
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller before', Item);
        Item.Amount := 999;
        Item.Validate(Code, 'X');
        Reader.Record('caller after', Item);
    end;
}

// A data item with a where() in its DataItemTableView, or with the filter the user types on the request page.
report 74420 "BVX Where"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "BVR Row")
        {
            DataItemTableView = sorting(Id) where(Id = filter(> 1));

            trigger OnAfterGetRecord()
            var
                Reader: Codeunit "BVR Reader";
            begin
                Calls += 1;
                if Calls <> 1 then
                    exit;
                Reader.Record('caller before', Item);
                Item.Amount := 999;
                Item.Validate(Code, 'X');
                Reader.Record('caller after', Item);
            end;
        }
    }

    var
        Calls: Integer;
}

report 74421 "BVX Sorted"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "BVR Row")
        {
            DataItemTableView = sorting(Name) order(descending);

            trigger OnAfterGetRecord()
            var
                Reader: Codeunit "BVR Reader";
            begin
                Calls += 1;
                if Calls <> 1 then
                    exit;
                Reader.Record('caller before', Item);
                Item.Amount := 999;
                Item.Validate(Code, 'X');
                Reader.Record('caller after', Item);
            end;
        }
    }

    var
        Calls: Integer;
}

report 74422 "BVX Asked"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Item; "BVR Row")
        {
            trigger OnAfterGetRecord()
            var
                Reader: Codeunit "BVR Reader";
            begin
                Calls += 1;
                if Calls <> 1 then
                    exit;
                Reader.Record('caller before', Item);
                Item.Amount := 999;
                Item.Validate(Code, 'X');
                Reader.Record('caller after', Item);
            end;
        }
    }

    var
        Calls: Integer;
}

codeunit 74429 "BVX Item Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVR Row";
        Log: Codeunit "BVR Log";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init();
            Row.Id := i;
            Row.Name := CopyStr('ABCDE', i, 1);
            Row.Status := (i + 1) mod 2;
            Row.Amount := i * 10;
            Row.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    // View = the filters, group, count and key of the record the report validates; BeforeLoaded = AreFieldsLoaded of Name and
    // Amount before the Validate. The copy is the same in every cell.
    local procedure Check(BeforeLoaded: Text; View: Text; Id: Integer)
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Done: Text;
    begin
        Observer.Observe('caller before', Log.Take('caller before'));
        Observer.Observe('copy', Log.Take('copy'));
        Observer.Observe('copy find', Log.Take('copy find'));
        Observer.Observe('trigger rec', Log.Take('trigger rec'));
        Observer.Observe('caller after', Log.Take('caller after'));
        Done := 'loaded=true/true ' + View + ' id=' + Format(Id) + ' code=X';
        Observer.Expect('caller before', 'loaded=' + BeforeLoaded + ' ' + View + ' id=' + Format(Id) + ' code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=' + Format(Id) + ' code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', Done);
        Observer.Expect('caller after', Done);
        Observer.Verify();
    end;

    local procedure Item(At: Integer)
    var
        Rep: Report "BVX Item";
    begin
        Seed();
        Rep.Use(At);
        Rep.Run();
    end;

    local procedure Linked(At: Integer)
    var
        Rep: Report "BVX Linked";
    begin
        Seed();
        Rep.Use(At);
        Rep.Run();
    end;

    local procedure Temp(At: Integer)
    var
        Rep: Report "BVX Temp";
    begin
        Seed();
        Rep.Use(At);
        Rep.Run();
    end;

    // 1 group 0, 2 groups 0 and 2, 3 one row, 4 no row, 5 key Name descending.
    local procedure TableView(At: Integer; Filtered: Integer)
    var
        Row: Record "BVR Row";
        Rep: Report "BVX Item";
    begin
        Seed();
        if Filtered in [1, 2] then
            Row.SetRange(Status, Row.Status::Open);
        if Filtered = 2 then begin
            Row.FilterGroup(2);
            Row.SetFilter(Id, '>%1', 1);
            Row.FilterGroup(0);
        end;
        if Filtered = 3 then
            Row.SetRange(Id, 3);
        if Filtered = 4 then
            Row.SetRange(Id, 99);
        if Filtered = 5 then begin
            Row.SetCurrentKey(Name);
            Row.Ascending(false);
        end;
        Rep.SetTableView(Row);
        Rep.Use(At);
        Rep.Run();
    end;

    [Test]
    procedure BVX_Item_FirstRow()
    begin
        Item(1);
        Check('true/true', 'filters={} group=0 count=5 key=Id', 1);
    end;

    [Test]
    procedure BVX_Item_SecondRow()
    begin
        Item(2);
        Check('true/true', 'filters={} group=0 count=5 key=Id', 2);
    end;

    [Test]
    procedure BVX_Item_LastRow()
    begin
        Item(5);
        Check('true/true', 'filters={} group=0 count=5 key=Id', 5);
    end;

    [Test]
    procedure BVX_Item_PostDataItem()
    begin
        Item(0);
        Check('true/true', 'filters={} group=0 count=5 key=Id', 5);
    end;

    [Test]
    procedure BVX_Item_PreDataItem()
    begin
        Item(-1);
        Check('false/false', 'filters={} group=0 count=5 key=Id', 0);
    end;

    [Test]
    procedure BVX_Column()
    begin
        Seed();
        Report.Run(Report::"BVX Column");
        Check('true/false', 'filters={} group=0 count=5 key=Id', 1);
    end;

    [Test]
    procedure BVX_Linked_FirstRow()
    begin
        Linked(1);
        Check('true/true', 'filters={4:Status: Open;} group=0 count=3 key=Id', 1);
    end;

    [Test]
    procedure BVX_Linked_SecondRow()
    begin
        Linked(2);
        Check('true/true', 'filters={4:Status: Open;} group=0 count=3 key=Id', 3);
    end;

    [Test]
    procedure BVX_Linked_PostDataItem()
    begin
        Linked(0);
        Check('true/true', 'filters={4:Status: Open;} group=0 count=3 key=Id', 5);
    end;

    [Test]
    procedure BVX_Linked_UpperPostDataItem()
    begin
        Linked(9);
        Check('true/true', 'filters={2:Id: 3;} group=0 count=1 key=Id', 3);
    end;

    [Test]
    procedure BVX_TableView_Group0()
    begin
        TableView(1, 1);
        Check('true/true', 'filters={0:Status: Open;} group=0 count=3 key=Id', 1);
    end;

    [Test]
    procedure BVX_TableView_Group0And2()
    begin
        TableView(1, 2);
        Check('true/true', 'filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id', 3);
    end;

    [Test]
    procedure BVX_TableView_Group0And2_SecondRow()
    begin
        TableView(2, 2);
        Check('true/true', 'filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id', 5);
    end;

    [Test]
    procedure BVX_TableView_Group0And2_PostDataItem()
    begin
        TableView(0, 2);
        Check('true/true', 'filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id', 5);
    end;

    [Test]
    procedure BVX_TableView_OneRow()
    begin
        TableView(1, 3);
        Check('true/true', 'filters={0:Id: 3;} group=0 count=1 key=Id', 3);
    end;

    [Test]
    procedure BVX_TableView_NoRows_PostDataItem()
    begin
        TableView(0, 4);
        Check('false/false', 'filters={0:Id: 99;} group=0 count=0 key=Id', 0);
    end;

    [Test]
    procedure BVX_TableView_Sorting()
    begin
        TableView(1, 5);
        Check('true/true', 'filters={} group=0 count=5 key=Name descending', 5);
    end;

    [Test]
    procedure BVX_ReportRun_FilteredRecord()
    var
        Row: Record "BVR Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FilterGroup(2);
        Row.SetFilter(Id, '>%1', 1);
        Row.FilterGroup(0);
        Report.Run(Report::"BVX Column", false, false, Row);
        Check('true/false', 'filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id', 3);
    end;

    [Test]
    procedure BVX_ReportRun_PositionedRecord()
    var
        Row: Record "BVR Row";
    begin
        Seed();
        Row.Get(3);
        Row.SetRange(Id, 2, 4);
        Report.Run(Report::"BVX Column", false, false, Row);
        Check('true/false', 'filters={0:Id: 2..4;} group=0 count=3 key=Id', 2);
    end;

    [Test]
    procedure BVX_Temporary_FirstRow()
    begin
        Temp(1);
        Check('true/true', 'temporary filters={} group=0 count=3 key=Id', 11);
    end;

    [Test]
    procedure BVX_Temporary_SecondRow()
    begin
        Temp(2);
        Check('true/true', 'temporary filters={} group=0 count=3 key=Id', 12);
    end;

    [Test]
    procedure BVX_Temporary_LastRow()
    begin
        Temp(3);
        Check('true/true', 'temporary filters={} group=0 count=3 key=Id', 13);
    end;

    [Test]
    procedure BVX_Temporary_PostDataItem()
    begin
        Temp(0);
        Check('true/true', 'temporary filters={} group=0 count=3 key=Id', 13);
    end;

    [Test]
    procedure BVX_DataItemTableView_Where()
    begin
        Seed();
        Report.Run(Report::"BVX Where");
        Check('true/true', 'filters={2:Id: >1;} group=0 count=4 key=Id', 2);
    end;

    [Test]
    procedure BVX_DataItemTableView_Sorting()
    begin
        Seed();
        Report.Run(Report::"BVX Sorted");
        Check('true/true', 'filters={} group=0 count=5 key=Name descending', 5);
    end;

    [RequestPageHandler]
    procedure AskedHandler(var RP: TestRequestPage "BVX Asked")
    begin
        RP.Item.SetFilter(Status, 'Open');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('AskedHandler')]
    procedure BVX_RequestPageFilter()
    begin
        Seed();
        Report.Run(Report::"BVX Asked");
        Check('true/true', 'filters={0:Status: Open;} group=0 count=3 key=Id', 1);
    end;
}
