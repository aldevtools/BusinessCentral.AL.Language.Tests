// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-dataitemtableview-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160); own objects 95858..95868 (names "RPT ItemView ...")
// local object: the data items, their DataItemTableView and the reports' procedures are what is under test; the tests commit, because
//   RunRequestPage refuses to start in a write transaction.
// Area: which filters a data item with a DataItemTableView holds when its run starts, and in which filter group.
//   - Item: a stored item, a temporary item, an item a report extension adds, a child item with a DataItemLink.
//   - Filters it meets: none; a SetTableView filter in group 2 on another field, on a field of the view (identical, different), on
//     both; the same field in groups 0, 3, 4 and 5; a view that another report's item holds; a filter that a procedure of the report
//     or OnInitReport writes, alone and after SetTableView.
//   - Route: Run, Run and RunModal with a record argument, RunModal with a request page, Execute, SaveAs to Xml, RunRequestPage (confirmed, cancelled); two calls on one
//     variable, with nothing, a SetTableView or a procedure write in between.
//   Each reading: the filters of groups 0 to 6, the current group, Count, and the rows of the run.
// Facts (observed on a local BC 28.5.54976 W1; 27.5 and 29.0 by the corpus CI):
//   - the filters of the DataItemTableView are in filter group 2, for every item and route above;
//   - a SetTableView filter in group 2 stays when the view does not filter its field, and gives way to the view's filter when it does,
//     whatever the two hold. Fields without a clash are not affected. A filter of another group applies beside the view;
//   - what a procedure of the report or OnInitReport wrote before the run (groups 0, 2 and 5) is gone when the run starts, and a
//     SetTableView filter it replaced or cleared is back;
//   - the parameters RunRequestPage returns name no group 2 filter, but the group 0 filters; the request page shows both;
//   - after RunRequestPage, confirmed or cancelled, a second RunRequestPage or a Run on the same variable raises "The object has been run"; a second Run after
//     a Run without a request page puts the view in force again.
// Left out: a view that only sorts, and an item without a DataItemTableView.
// BC versions: 27.5, 28.5, 29.0
table 95858 "RPT ItemView Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Code[10]) { }
        field(3; State; Integer) { }
        field(4; Amt; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 95859 "RPT ItemView Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += '; ';
        Entries += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Describe(var Row: Record "RPT ItemView Row") Result: Text
    var
        Group: Integer;
        Old: Integer;
    begin
        Old := Row.FilterGroup();
        for Group := 0 to 6 do begin
            Row.FilterGroup(Group);
            if Row.GetFilters() <> '' then
                Result += 'g' + Format(Group) + '={' + Row.GetFilters() + '} ';
        end;
        Row.FilterGroup(Old);
        Result += 'grp=' + Format(Old) + ' n=' + Format(Row.Count());
    end;

    procedure Put(var Row: Record "RPT ItemView Row"; Group: Integer; StateFilter: Text; AmtFilter: Text; KindFilter: Text)
    begin
        Row.FilterGroup(Group);
        if StateFilter <> '' then
            Row.SetFilter(State, StateFilter);
        if AmtFilter <> '' then
            Row.SetFilter(Amt, AmtFilter);
        if KindFilter <> '' then
            Row.SetFilter(Kind, KindFilter);
        Row.FilterGroup(0);
    end;
}

report 95860 "RPT ItemView Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RPT ItemView Row")
        {
            DataItemTableView = sorting(Id) where(State = const(1), Amt = filter(< 50));
            RequestFilterFields = State, Amt, Kind;

            trigger OnPreDataItem()
            begin
                Log.Add('pre ' + Log.Describe(Row));
                if Replacement <> '' then begin
                    Log.Put(Row, 2, '', Replacement, '');
                    Log.Add('written ' + Log.Describe(Row));
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    var
        Log: Codeunit "RPT ItemView Log";
        Replacement: Text;

    procedure SetReplacement(AmtFilter: Text)
    begin
        Replacement := AmtFilter;
    end;

    procedure Put(Group: Integer; StateFilter: Text; AmtFilter: Text; KindFilter: Text)
    begin
        Log.Put(Row, Group, StateFilter, AmtFilter, KindFilter);
    end;

    procedure ClearKind()
    begin
        Row.FilterGroup(2);
        Row.SetRange(Kind);
        Row.FilterGroup(0);
    end;

    procedure ResetItem()
    begin
        Row.Reset();
    end;

    procedure Describe(): Text
    begin
        exit(Log.Describe(Row));
    end;
}

report 95861 "RPT ItemView Temporary"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ItemView Row")
        {
            UseTemporary = true;
            DataItemTableView = sorting(Id) where(State = const(1), Amt = filter(< 50));

            trigger OnPreDataItem()
            begin
                Log.Add('pre ' + Log.Describe(Row));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    trigger OnPreReport()
    var
        Stored: Record "RPT ItemView Row";
    begin
        if Stored.FindSet() then
            repeat
                Row := Stored;
                Row.Insert();
            until Stored.Next() = 0;
    end;

    var
        Log: Codeunit "RPT ItemView Log";

    procedure Put(Group: Integer; StateFilter: Text; AmtFilter: Text; KindFilter: Text)
    begin
        Log.Put(Row, Group, StateFilter, AmtFilter, KindFilter);
    end;
}

report 95862 "RPT ItemView Host"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }
}

reportextension 95863 "RPT ItemView Added" extends "RPT ItemView Host"
{
    dataset
    {
        addlast(Number)
        {
            dataitem(Row; "RPT ItemView Row")
            {
                DataItemTableView = sorting(Id) where(State = const(1), Amt = filter(< 50));

                trigger OnPreDataItem()
                begin
                    AddedLog.Add('pre ' + AddedLog.Describe(Row));
                end;

                trigger OnAfterGetRecord()
                begin
                    AddedLog.Add('row ' + Format(Row.Id));
                end;
            }
        }
    }

    var
        AddedLog: Codeunit "RPT ItemView Log";
}

report 95864 "RPT ItemView Linked"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Number; Integer)
        {
            DataItemTableView = where(Number = filter(3 .. 4));

            dataitem(Row; "RPT ItemView Row")
            {
                DataItemLink = Id = field(Number);
                DataItemTableView = sorting(Id) where(State = const(1), Amt = filter(< 50));

                trigger OnPreDataItem()
                begin
                    Log.Add('pre ' + Log.Describe(Row));
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('row ' + Format(Row.Id));
                end;
            }
        }
    }

    var
        Log: Codeunit "RPT ItemView Log";
}

report 95865 "RPT ItemView Sender"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ItemView Row")
        {
            DataItemTableView = sorting(Id) where(State = filter(0 | 1), Kind = filter(<> 'A'));

            trigger OnPreDataItem()
            var
                Receiver: Report "RPT ItemView Base";
            begin
                Log.Add('sender ' + Log.Describe(Row));
                Receiver.SetTableView(Row);
                Receiver.UseRequestPage(false);
                Receiver.Run();
                CurrReport.Break();
            end;
        }
    }

    var
        Log: Codeunit "RPT ItemView Log";
}

report 95867 "RPT ItemView Init"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ItemView Row")
        {
            DataItemTableView = sorting(Id) where(State = const(1), Amt = filter(< 50));

            trigger OnPreDataItem()
            begin
                Log.Add('pre ' + Log.Describe(Row));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Put(Row, 2, '', '>20', '<>A');
        Log.Add('init ' + Log.Describe(Row));
    end;

    var
        Log: Codeunit "RPT ItemView Log";
}

report 95868 "RPT ItemView Columns"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "RPT ItemView Row")
        {
            DataItemTableView = sorting(Id) where(State = const(1), Amt = filter(< 50));

            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('pre ' + Log.Describe(Row));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    var
        Log: Codeunit "RPT ItemView Log";

    procedure Put(Group: Integer; StateFilter: Text; AmtFilter: Text; KindFilter: Text)
    begin
        Log.Put(Row, Group, StateFilter, AmtFilter, KindFilter);
    end;
}

codeunit 95866 "RPT ItemView Group Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT ItemView Log";

    local procedure Initialize()
    var
        Row: Record "RPT ItemView Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 6 do begin
            Row.Id := i;
            Row.Kind := CopyStr('ABCDEF', i, 1);
            Row.State := i mod 2;
            Row.Amt := 10 * i;
            Row.Insert();
        end;
        Commit();
        Log.Take();
    end;

    local procedure ObserveViewOfCaller(Name: Text; Group: Integer; StateFilter: Text; AmtFilter: Text; KindFilter: Text; Replacement: Text)
    var
        View: Record "RPT ItemView Row";
        Rpt: Report "RPT ItemView Base";
    begin
        Log.Put(View, Group, StateFilter, AmtFilter, KindFilter);
        Rpt.SetTableView(View);
        Rpt.SetReplacement(Replacement);
        Rpt.UseRequestPage(false);
        Rpt.Run();
        Observer.Observe(Name, Log.Take());
    end;

    local procedure ObserveProcedureWrite(Name: Text; Group: Integer; StateFilter: Text; AmtFilter: Text; KindFilter: Text; Replacement: Text)
    var
        Rpt: Report "RPT ItemView Base";
    begin
        Rpt.Put(Group, StateFilter, AmtFilter, KindFilter);
        Rpt.SetReplacement(Replacement);
        Rpt.UseRequestPage(false);
        Rpt.Run();
        Observer.Observe(Name, Log.Take());
    end;

    [TryFunction]
    local procedure TryRequestPage(var Rpt: Report "RPT ItemView Base"; var Parameters: Text)
    begin
        Parameters := Rpt.RunRequestPage();
    end;

    [TryFunction]
    local procedure TryRun(var Rpt: Report "RPT ItemView Base")
    begin
        Rpt.UseRequestPage(false);
        Rpt.Run();
    end;

    local procedure ObserveRequestPage(Name: Text; var Rpt: Report "RPT ItemView Base")
    var
        Parameters: Text;
        Start: Integer;
    begin
        if TryRequestPage(Rpt, Parameters) then begin
            Start := StrPos(Parameters, '<DataItem name');
            Observer.Observe(Name, Log.Take() + ' => ' + CopyStr(Parameters, Start, StrPos(Parameters, '</DataItem>') - Start));
            Observer.Observe(Name + ' item', Rpt.Describe());
        end else begin
            Log.Take();
            Observer.ObserveError(Name);
        end;
    end;

    local procedure ObserveRun(Name: Text; var Rpt: Report "RPT ItemView Base")
    begin
        if TryRun(Rpt) then
            Observer.Observe(Name, Log.Take())
        else begin
            Log.Take();
            Observer.ObserveError(Name);
        end;
    end;

    [RequestPageHandler]
    procedure ShowsFilters(var RequestPage: TestRequestPage "RPT ItemView Base")
    begin
        Log.Add('page state=' + RequestPage.Row.GetFilter(State) + ' amt=' + RequestPage.Row.GetFilter(Amt) + ' kind=' + RequestPage.Row.GetFilter(Kind));
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CancelsThePage(var RequestPage: TestRequestPage "RPT ItemView Base")
    begin
        RequestPage.Cancel().Invoke();
    end;

    [Test]
    procedure Report_ItemView_NoCallerFilter_IsInFilterGroup2()
    begin
        Initialize();
        ObserveViewOfCaller('empty view', 0, '', '', '', '');
        ObserveProcedureWrite('no view', 0, '', '', '', '');
        ObserveProcedureWrite('replaced in OnPreDataItem', 0, '', '', '', '>20');
        Observer.Expect('empty view', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('no view', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('replaced in OnPreDataItem', 'pre g2={State: 1, Amt: <50} grp=0 n=2; written g2={State: 1, Amt: >20} grp=0 n=2; row 3; row 5');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_SetTableViewGroup2OtherField_BothInFilterGroup2()
    begin
        Initialize();
        ObserveViewOfCaller('other field', 2, '', '', '<>A', '');
        ObserveViewOfCaller('other field replaced', 2, '', '', '<>A', '>20');
        Observer.Expect('other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('other field replaced', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; written g2={Kind: <>A, State: 1, Amt: >20} grp=0 n=2; row 3; row 5');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_SetTableViewGroup2SameField_ViewReplacesFilter()
    begin
        Initialize();
        ObserveViewOfCaller('identical', 2, '1', '', '', '');
        ObserveViewOfCaller('different', 2, '0|1', '', '', '');
        ObserveViewOfCaller('narrower', 2, '', '>20', '', '');
        ObserveViewOfCaller('narrower replaced', 2, '', '>20', '', '>10');
        ObserveViewOfCaller('two fields', 2, '0', '>20', '', '');
        Observer.Expect('identical', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('different', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('narrower', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('narrower replaced', 'pre g2={State: 1, Amt: <50} grp=0 n=2; written g2={State: 1, Amt: >10} grp=0 n=2; row 3; row 5');
        Observer.Expect('two fields', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_SetTableViewGroup2SameAndOtherField_OtherStays()
    begin
        Initialize();
        ObserveViewOfCaller('one overlap', 2, '0', '', '<>A', '');
        ObserveViewOfCaller('two overlaps', 2, '0', '>20', '<>A', '');
        ObserveViewOfCaller('two overlaps replaced', 2, '0', '>20', '<>A', '>40');
        Observer.Expect('one overlap', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('two overlaps', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('two overlaps replaced', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; written g2={Kind: <>A, State: 1, Amt: >40} grp=0 n=1; row 5');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_SetTableViewSameFieldOtherGroup_BothApply()
    begin
        Initialize();
        ObserveViewOfCaller('group 0', 0, '', '>20', '', '');
        ObserveViewOfCaller('group 3', 3, '', '>20', '', '');
        ObserveViewOfCaller('group 4', 4, '', '>20', '', '');
        ObserveViewOfCaller('group 5', 5, '', '>20', '', '');
        Observer.Expect('group 0', 'pre g0={Amt: >20} g2={State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('group 3', 'pre g2={State: 1, Amt: <50} g3={Amt: >20} grp=0 n=1; row 3');
        Observer.Expect('group 4', 'pre g2={State: 1, Amt: <50} g4={Amt: >20} grp=0 n=1; row 3');
        Observer.Expect('group 5', 'pre g2={State: 1, Amt: <50} g5={Amt: >20} grp=0 n=1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_ProcedureWriteBeforeRun_IsGone()
    begin
        Initialize();
        ObserveProcedureWrite('group 2 other field', 2, '', '', '<>A', '');
        ObserveProcedureWrite('group 2 identical', 2, '1', '', '', '');
        ObserveProcedureWrite('group 2 different', 2, '0', '', '', '');
        ObserveProcedureWrite('group 2 same and other field', 2, '0', '', '<>A', '');
        ObserveProcedureWrite('group 0 other field', 0, '', '', '<>A', '');
        ObserveProcedureWrite('group 5 other field', 5, '', '', '<>A', '');
        Observer.Expect('group 2 other field', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('group 2 identical', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('group 2 different', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('group 2 same and other field', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('group 0 other field', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('group 5 other field', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_TemporaryItem_IsInFilterGroup2()
    var
        View: Record "RPT ItemView Row";
        Plain: Report "RPT ItemView Temporary";
        OtherField: Report "RPT ItemView Temporary";
        SameField: Report "RPT ItemView Temporary";
        Written: Report "RPT ItemView Temporary";
    begin
        Initialize();
        Plain.Run();
        Observer.Observe('no filter', Log.Take());
        Log.Put(View, 2, '', '', '<>A');
        OtherField.SetTableView(View);
        OtherField.Run();
        Observer.Observe('other field', Log.Take());
        View.Reset();
        Log.Put(View, 2, '', '>20', '<>A');
        SameField.SetTableView(View);
        SameField.Run();
        Observer.Observe('same and other field', Log.Take());
        Written.Put(2, '', '', '<>A');
        Written.Run();
        Observer.Observe('procedure', Log.Take());
        Observer.Expect('no filter', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('same and other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('procedure', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_ItemOfReportExtension_IsInFilterGroup2()
    var
        View: Record "RPT ItemView Row";
        Plain: Report "RPT ItemView Host";
        OtherField: Report "RPT ItemView Host";
        SameField: Report "RPT ItemView Host";
    begin
        Initialize();
        Plain.Run();
        Observer.Observe('no filter', Log.Take());
        Log.Put(View, 2, '', '', '<>A');
        OtherField.SetTableView(View);
        OtherField.Run();
        Observer.Observe('other field', Log.Take());
        View.Reset();
        Log.Put(View, 2, '', '>20', '<>A');
        SameField.SetTableView(View);
        SameField.Run();
        Observer.Observe('same and other field', Log.Take());
        Observer.Expect('no filter', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('same and other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_LinkedItem_IsInFilterGroup2BesideTheLink()
    var
        View: Record "RPT ItemView Row";
        Rpt: Report "RPT ItemView Linked";
    begin
        Initialize();
        Report.Run(Report::"RPT ItemView Linked");
        Observer.Observe('no filter', Log.Take());
        Log.Put(View, 2, '', '>20', '<>A');
        Rpt.SetTableView(View);
        Rpt.Run();
        Observer.Observe('same and other field', Log.Take());
        Observer.Expect('no filter', 'pre g2={State: 1, Amt: <50} g4={Id: 3} grp=0 n=1; row 3; pre g2={State: 1, Amt: <50} g4={Id: 4} grp=0 n=0');
        Observer.Expect('same and other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} g4={Id: 3} grp=0 n=1; row 3; pre g2={Kind: <>A, State: 1, Amt: <50} g4={Id: 4} grp=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_ViewHandedFromAnotherReport_IsReplacedOnTheSameField()
    begin
        Initialize();
        Report.Run(Report::"RPT ItemView Sender");
        Observer.Observe('handed', Log.Take());
        Observer.Expect('handed', 'sender g2={Kind: <>A, State: 0|1} grp=0 n=5; pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ShowsFilters')]
    procedure Report_RunRequestPage_ItemView_PageShowsGroup2ParametersOmitIt()
    var
        View: Record "RPT ItemView Row";
        Plain: Report "RPT ItemView Base";
        OtherField: Report "RPT ItemView Base";
        SameField: Report "RPT ItemView Base";
        Written: Report "RPT ItemView Base";
        Group0: Report "RPT ItemView Base";
    begin
        Initialize();
        ObserveRequestPage('no filter', Plain);
        Log.Put(View, 2, '', '', '<>A');
        OtherField.SetTableView(View);
        ObserveRequestPage('other field', OtherField);
        View.Reset();
        Log.Put(View, 2, '', '>20', '');
        SameField.SetTableView(View);
        ObserveRequestPage('same field', SameField);
        Written.Put(2, '', '>20', '');
        ObserveRequestPage('procedure', Written);
        View.Reset();
        Log.Put(View, 0, '', '>20', '<>A');
        Group0.SetTableView(View);
        ObserveRequestPage('group 0', Group0);
        Observer.Expect('no filter', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('no filter item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('other field', 'page state=1 amt=<50 kind=<>A => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('other field item', 'g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1');
        Observer.Expect('same field', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('same field item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('procedure', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('procedure item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('group 0', 'page state=1 amt=>20 kind=<>A => <DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field2=1(&lt;&gt;A),Field4=1(&gt;20))');
        Observer.Expect('group 0 item', 'g0={Kind: <>A, Amt: >20} g2={State: 1, Amt: <50} grp=0 n=1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ShowsFilters')]
    procedure Report_RunRequestPage_Twice_ObjectHasBeenRun()
    var
        View: Record "RPT ItemView Row";
        Plain: Report "RPT ItemView Base";
        Same: Report "RPT ItemView Base";
        Different: Report "RPT ItemView Base";
        Written: Report "RPT ItemView Base";
    begin
        Initialize();
        ObserveRequestPage('nothing between, first', Plain);
        ObserveRequestPage('nothing between, second', Plain);
        ObserveRequestPage('identical view between, first', Same);
        Log.Put(View, 2, '', '<50', '');
        Same.SetTableView(View);
        ObserveRequestPage('identical view between, second', Same);
        ObserveRequestPage('different view between, first', Different);
        View.Reset();
        Log.Put(View, 2, '', '>20', '');
        Different.SetTableView(View);
        ObserveRequestPage('different view between, second', Different);
        ObserveRequestPage('procedure between, first', Written);
        Written.Put(2, '', '>20', '');
        ObserveRequestPage('procedure between, second', Written);
        Observer.Expect('nothing between, first', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('nothing between, first item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('nothing between, second|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('nothing between, second|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('identical view between, first', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('identical view between, first item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('identical view between, second|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('identical view between, second|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('different view between, first', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('different view between, first item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('different view between, second|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('different view between, second|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('procedure between, first', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('procedure between, first item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('procedure between, second|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('procedure between, second|code', 'ObjectHasAlreadyBeenRun');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ShowsFilters')]
    procedure Report_RunAfterRunRequestPage_ObjectHasBeenRun()
    var
        Rpt: Report "RPT ItemView Base";
    begin
        Initialize();
        ObserveRequestPage('request page', Rpt);
        ObserveRun('run', Rpt);
        Observer.Expect('request page', 'page state=1 amt=<50 kind= => <DataItem name="Row">VERSION(1) SORTING(Field1)');
        Observer.Expect('request page item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('run|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run|code', 'ObjectHasAlreadyBeenRun');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CancelsThePage')]
    procedure Report_SecondCallAfterCancelledRunRequestPage_ObjectHasBeenRun()
    var
        Asked: Report "RPT ItemView Base";
        Run: Report "RPT ItemView Base";
    begin
        Initialize();
        Observer.Observe('cancelled', 'parameters "' + Asked.RunRequestPage() + '"');
        Observer.Observe('cancelled item', Asked.Describe());
        ObserveRequestPage('request page after it', Asked);
        Observer.Observe('cancelled before a run', 'parameters "' + Run.RunRequestPage() + '"');
        ObserveRun('run after it', Run);
        Observer.Expect('cancelled', 'parameters ""');
        Observer.Expect('cancelled item', 'g2={State: 1, Amt: <50} grp=0 n=2');
        Observer.Expect('request page after it|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('request page after it|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('cancelled before a run', 'parameters ""');
        Observer.Expect('run after it|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run after it|code', 'ObjectHasAlreadyBeenRun');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Run_Twice_ItemViewIsSetAgain()
    var
        View: Record "RPT ItemView Row";
        Plain: Report "RPT ItemView Base";
        Same: Report "RPT ItemView Base";
        Different: Report "RPT ItemView Base";
        Written: Report "RPT ItemView Base";
        Replaced: Report "RPT ItemView Base";
    begin
        Initialize();
        ObserveRun('nothing between, first', Plain);
        ObserveRun('nothing between, second', Plain);
        ObserveRun('identical view between, first', Same);
        Log.Put(View, 2, '', '<50', '');
        Same.SetTableView(View);
        ObserveRun('identical view between, second', Same);
        ObserveRun('different view between, first', Different);
        View.Reset();
        Log.Put(View, 2, '', '>20', '');
        Different.SetTableView(View);
        ObserveRun('different view between, second', Different);
        ObserveRun('procedure between, first', Written);
        Written.Put(2, '', '>20', '');
        ObserveRun('procedure between, second', Written);
        Replaced.SetReplacement('>20');
        ObserveRun('replaced in the first run, first', Replaced);
        Replaced.SetReplacement('');
        ObserveRun('replaced in the first run, second', Replaced);
        Observer.Expect('nothing between, first', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('nothing between, second', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('identical view between, first', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('identical view between, second', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('different view between, first', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('different view between, second', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('procedure between, first', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('procedure between, second', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('replaced in the first run, first', 'pre g2={State: 1, Amt: <50} grp=0 n=2; written g2={State: 1, Amt: >20} grp=0 n=2; row 3; row 5');
        Observer.Expect('replaced in the first run, second', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_OnInitReportWrite_IsGone()
    var
        View: Record "RPT ItemView Row";
        Rpt: Report "RPT ItemView Init";
    begin
        Initialize();
        Report.Run(Report::"RPT ItemView Init");
        Observer.Observe('no caller', Log.Take());
        Log.Put(View, 2, '', '', '<>C');
        Rpt.SetTableView(View);
        Rpt.Run();
        Observer.Observe('caller filter', Log.Take());
        Observer.Expect('no caller', 'init g2={Kind: <>A, Amt: >20} grp=0 n=4; pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('caller filter', 'init g2={Kind: <>A, Amt: >20} grp=0 n=4; pre g2={Kind: <>C, State: 1, Amt: <50} grp=0 n=1; row 1');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_ProcedureWriteAfterSetTableView_TheCallersFilterCounts()
    var
        View: Record "RPT ItemView Row";
        SameField: Report "RPT ItemView Base";
        OtherField: Report "RPT ItemView Base";
    begin
        Initialize();
        Log.Put(View, 2, '', '', '<>A');
        SameField.SetTableView(View);
        SameField.Put(2, '', '', '<>C');
        ObserveRun('field of the caller', SameField);
        OtherField.SetTableView(View);
        OtherField.Put(2, '', '>20', '');
        ObserveRun('field of the view', OtherField);
        Observer.Expect('field of the caller', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('field of the view', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ShowsFilters')]
    procedure Report_ItemView_OtherRunCalls_SameFilters()
    var
        View: Record "RPT ItemView Row";
        Asked: Report "RPT ItemView Base";
        Shown: Report "RPT ItemView Base";
        Executed: Report "RPT ItemView Base";
        Parameters: Text;
    begin
        Initialize();
        Log.Put(View, 2, '', '>20', '<>A');
        Report.Run(Report::"RPT ItemView Base", false, false, View);
        Observer.Observe('record argument of Run', Log.Take());
        Report.RunModal(Report::"RPT ItemView Base", false, false, View);
        Observer.Observe('record argument of RunModal', Log.Take());
        Shown.SetTableView(View);
        Shown.RunModal();
        Observer.Observe('request page confirmed', Log.Take());
        Parameters := Asked.RunRequestPage();
        Log.Take();
        Executed.SetTableView(View);
        Executed.Execute(Parameters);
        Observer.Observe('Execute', Log.Take());
        Observer.Expect('record argument of Run', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('record argument of RunModal', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('request page confirmed', 'page state=1 amt=<50 kind=<>A; pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('Execute', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_SaveAsXml_SameFilters()
    var
        View: Record "RPT ItemView Row";
        TempBlob: Codeunit "Temp Blob";
        Plain: Report "RPT ItemView Columns";
        OtherField: Report "RPT ItemView Columns";
        SameField: Report "RPT ItemView Columns";
        Written: Report "RPT ItemView Columns";
        Ref: RecordRef;
        Destination: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(Destination);
        Plain.SaveAs('', ReportFormat::Xml, Destination);
        Observer.Observe('no filter', Log.Take());
        Log.Put(View, 2, '', '', '<>A');
        OtherField.SetTableView(View);
        OtherField.SaveAs('', ReportFormat::Xml, Destination);
        Observer.Observe('other field', Log.Take());
        View.Reset();
        Log.Put(View, 2, '', '>20', '<>A');
        SameField.SetTableView(View);
        SameField.SaveAs('', ReportFormat::Xml, Destination);
        Observer.Observe('same and other field', Log.Take());
        Ref.GetTable(View);
        Report.SaveAs(Report::"RPT ItemView Columns", '', ReportFormat::Xml, Destination, Ref);
        Observer.Observe('record argument, same and other field', Log.Take());
        Written.Put(2, '', '>20', '<>A');
        Written.SaveAs('', ReportFormat::Xml, Destination);
        Observer.Observe('procedure', Log.Take());
        Observer.Expect('no filter', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Expect('other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('same and other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('record argument, same and other field', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('procedure', 'pre g2={State: 1, Amt: <50} grp=0 n=2; row 1; row 3');
        Observer.Verify();
    end;

    [Test]
    procedure Report_ItemView_ProcedureClearsTheCallersFilter_TheCallersFilterCounts()
    var
        View: Record "RPT ItemView Row";
        Cleared: Report "RPT ItemView Base";
        ResetFirst: Report "RPT ItemView Base";
    begin
        Initialize();
        Log.Put(View, 2, '', '', '<>A');
        Cleared.SetTableView(View);
        Cleared.ClearKind();
        ObserveRun('SetRange', Cleared);
        ResetFirst.SetTableView(View);
        ResetFirst.ResetItem();
        ObserveRun('Reset', ResetFirst);
        Observer.Expect('SetRange', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Expect('Reset', 'pre g2={Kind: <>A, State: 1, Amt: <50} grp=0 n=1; row 3');
        Observer.Verify();
    end;
}
