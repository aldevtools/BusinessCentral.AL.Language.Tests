// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 67698 "W3 Row", table 67699 "W3 Child"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps when a [FilterPageHandler] points its RecordRef at another record instead of
//   setting filters on it. No test needs a row in the database.
//   Already pinned: the handler that only sets filters (codeunit 67763), and four steps on an AddRecord table with the answer true
//   (codeunit 76624, FilterPageHandler_PointsRecordRefElsewhere). The Record_*_Yes tests here also read the handler's view and the caller's filter.
//   Test name: <route>_<what the handler does>_<answer of the handler>_<outcome>. The builder starts with the filter Id 1..3.
//   Route Table: AddTable and SetView, then AddFieldNo of field 1.
//   Route Record: AddRecord of a filtered record, then AddFieldNo of field 1.
//   Route RecRef: AddRecordRef of a filtered RecordRef, then AddFieldNo of field 1.
//   Untouched: the handler leaves the RecordRef alone.
//   SetFilter: SetFilter on a field of the RecordRef.
//   GetTableFiltered: GetTable of a filtered record of the same table.
//   GetTableRecFilter: GetTable of a record of the same table after SetRecFilter.
//   GetTableNoFilter: GetTable of a record of the same table without filters.
//   GetTableOtherField: GetTable of a record of the same table with a filter on Id and on a field that was not added to the builder.
//   GetTableSorted: GetTable of a filtered record of the same table with another key, descending.
//   GetTableTemp: GetTable of a filtered temporary record of the same table.
//   GetTableOther: GetTable of a filtered record of another table.
//   GetTableThenFilter: GetTable of a filtered record of the same table, then SetFilter on the RecordRef.
//   FilterThenGetTable: SetFilter on the RecordRef, then GetTable of a filtered record of the same table.
//   CloseOpenSame: Close, Open of the same table, SetFilter.
//   CloseOpenOther: Close, Open of another table, SetFilter.
//   AssignSame: := of another filtered RecordRef on the same table.
//   AssignOther: := of a filtered RecordRef on another table.
//   CopySame: Copy of another filtered RecordRef on the same table.
//   CloseOnly: Close.
//   ClearOnly: Clear of the RecordRef.
//   RunAgain_*: a second RunModal of the same builder, where the handler leaves the RecordRef alone.
//   TwoTables_*: a builder with two tables; the handler has one RecordRef per table and does the step for the first one only.
//   Observed: RunModal, the views the handler saw, GetView (field numbers and names), Count, Name, and the filter of the caller's record.
// Results (BC 27.5, 28.5 and 29.0 gave the same values, on Linux containers):
//   The builder has no copy of its own: after RunModal, GetView gives the view of the RecordRef as the handler left it, also when that is a
//     RecordRef on another table, and also when the handler answers false (RunModal then returns false). Filters do not add up.
//   After Close or Clear in the handler GetView raises RecordNotOpened.
//   AddRecord: the caller's record keeps its filter. AddRecordRef: the caller's RecordRef is the one the handler changes, its table included.
//   A second RunModal starts with the filters the table was added with: 1..3 for AddRecord and AddRecordRef, none for AddTable (the view of
//     SetView is gone), on the table the first handler left. After Close it returns false and calls no handler.
//   A handler with one RecordRef for a builder with two tables fails with a TargetParameterCountException of .NET (not kept as a test).
//   Not confirmed by BC yet: the *_GetTableOtherField_*, *_GetTableSorted_* and TwoTables_* tests.
// BC versions: 27, 28, 29

codeunit 80091 "PAG FPH RecordRef Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Text;
        Answer: Boolean;
        HandlerLog: Text;

    local procedure Initialize(NewMode: Text; NewAnswer: Boolean)
    begin
        Mode := NewMode;
        Answer := NewAnswer;
        HandlerLog := '';
    end;

    [FilterPageHandler]
    procedure StepHandler(var RecRef: RecordRef): Boolean
    begin
        HandlerLog += '[in ' + ViewOf(RecRef);
        DoStep(RecRef);
        HandlerLog += ' out ' + ViewOf(RecRef) + ']';
        exit(Answer);
    end;

    [FilterPageHandler]
    procedure TwoTablesHandler(var RecRef: RecordRef; var ChildRef: RecordRef): Boolean
    begin
        HandlerLog += '[in ' + ViewOf(RecRef) + ' and ' + ViewOf(ChildRef);
        DoStep(RecRef);
        HandlerLog += ' out ' + ViewOf(RecRef) + ' and ' + ViewOf(ChildRef) + ']';
        exit(Answer);
    end;

    local procedure DoStep(var RecRef: RecordRef)
    var
        Row: Record "W3 Row";
        TempRow: Record "W3 Row" temporary;
        Child: Record "W3 Child";
        Other: RecordRef;
    begin
        case Mode of
            'SetFilter':
                RecRef.Field(1).SetFilter('7');
            'GetTableFiltered':
                begin
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'GetTableRecFilter':
                begin
                    Row.Id := 7;
                    Row.SetRecFilter();
                    RecRef.GetTable(Row);
                end;
            'GetTableNoFilter':
                RecRef.GetTable(Row);
            'GetTableOtherField':
                begin
                    Row.SetFilter(Id, '7');
                    Row.SetFilter(Name, 'x');
                    RecRef.GetTable(Row);
                end;
            'GetTableSorted':
                begin
                    Row.SetCurrentKey(Name, Id);
                    Row.Ascending(false);
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'GetTableTemp':
                begin
                    TempRow.SetFilter(Id, '7');
                    RecRef.GetTable(TempRow);
                end;
            'GetTableOther':
                begin
                    Child.SetFilter(Id, '7');
                    RecRef.GetTable(Child);
                end;
            'GetTableThenFilter':
                begin
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                    RecRef.Field(1).SetFilter('8');
                end;
            'FilterThenGetTable':
                begin
                    RecRef.Field(1).SetFilter('8');
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'CloseOpenSame':
                begin
                    RecRef.Close();
                    RecRef.Open(Database::"W3 Row");
                    RecRef.Field(1).SetFilter('7');
                end;
            'CloseOpenOther':
                begin
                    RecRef.Close();
                    RecRef.Open(Database::"W3 Child");
                    RecRef.Field(1).SetFilter('7');
                end;
            'AssignSame':
                begin
                    Other.Open(Database::"W3 Row");
                    Other.Field(1).SetFilter('7');
                    RecRef := Other;
                end;
            'AssignOther':
                begin
                    Other.Open(Database::"W3 Child");
                    Other.Field(1).SetFilter('7');
                    RecRef := Other;
                end;
            'CopySame':
                begin
                    Other.Open(Database::"W3 Row");
                    Other.Field(1).SetFilter('7');
                    RecRef.Copy(Other);
                end;
            'CloseOnly':
                RecRef.Close();
            'ClearOnly':
                Clear(RecRef);
        end;
    end;

    local procedure ViewOf(var RecRef: RecordRef): Text
    var
        ViewText: Text;
    begin
        if TryView(RecRef, ViewText) then
            exit(ViewText);
        ViewText := 'error ' + GetLastErrorCode();
        ClearLastError();
        exit(ViewText);
    end;

    [TryFunction]
    local procedure TryView(var RecRef: RecordRef; var ViewText: Text)
    begin
        ViewText := Format(RecRef.Number()) + ' ' + RecRef.GetView(false);
    end;

    [TryFunction]
    local procedure TryRunModal(var FPB: FilterPageBuilder; var Result: Boolean)
    begin
        Result := FPB.RunModal();
    end;

    [TryFunction]
    local procedure TryBuilderView(var FPB: FilterPageBuilder; ItemName: Text; UseNames: Boolean; var ViewText: Text)
    begin
        ViewText := FPB.GetView(ItemName, UseNames);
    end;

    local procedure ObserveView(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder; ItemName: Text; UseNames: Boolean; ObservedName: Text)
    var
        ViewText: Text;
    begin
        if TryBuilderView(FPB, ItemName, UseNames, ViewText) then
            Observer.Observe(ObservedName, ViewText)
        else
            Observer.ObserveError(ObservedName);
    end;

    local procedure RunAndObserve(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Result: Boolean;
    begin
        ClearLastError();
        HandlerLog := '';
        if TryRunModal(FPB, Result) then
            Observer.Observe('RunModal', Format(Result, 0, 9))
        else
            Observer.ObserveError('RunModal');
        Observer.Observe('handler', HandlerLog);
        ObserveView(Observer, FPB, 'Rows', false, 'view');
        ObserveView(Observer, FPB, 'Rows', true, 'view names');
        Observer.Observe('Count', Format(FPB.Count()));
        Observer.Observe('Name', FPB.Name(1));
    end;

    local procedure BuildTable(var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
    begin
        FPB.AddTable('Rows', Database::"W3 Row");
        FPB.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..3');
        FPB.SetView('Rows', Row.GetView(false));
    end;

    local procedure BuildRecord(var FPB: FilterPageBuilder; var Row: Record "W3 Row")
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
    end;

    local procedure BuildRecRef(var FPB: FilterPageBuilder; var CallerRef: RecordRef)
    begin
        CallerRef.Open(Database::"W3 Row");
        CallerRef.Field(1).SetFilter('1..3');
        FPB.AddRecordRef('Rows', CallerRef);
        FPB.AddFieldNo('Rows', 1);
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_Untouched_Yes_KeepsView()
    // CLAIM: AddTable and SetView; handler: the handler leaves the RecordRef alone, answer true: GetView gives the view from before RunModal.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('Untouched', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_Untouched_No_KeepsView()
    // CLAIM: AddTable and SetView; handler: the handler leaves the RecordRef alone, answer false: GetView gives the view from before RunModal.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('Untouched', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_SetFilter_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: SetFilter on a field of the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('SetFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_SetFilter_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: SetFilter on a field of the RecordRef, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('SetFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableFiltered_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableFiltered', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableFiltered_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableFiltered', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableRecFilter_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a record of the same table after SetRecFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableRecFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableRecFilter_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a record of the same table after SetRecFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableRecFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableNoFilter_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a record of the same table without filters, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableNoFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableNoFilter_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a record of the same table without filters, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableNoFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableOtherField_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a record of the same table with a filter on Id and on a field that was not added to the builder, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableOtherField', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7),Name=FILTER(x))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableSorted_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of the same table with another key, descending, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableSorted', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Name,Id) ORDER(Descending) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableTemp_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered temporary record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableTemp', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableTemp_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered temporary record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableTemp', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableOther_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableOther_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of another table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableOther', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableThenFilter_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of the same table, then SetFilter on the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableThenFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(8))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableThenFilter_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of the same table, then SetFilter on the RecordRef, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableThenFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(8))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_FilterThenGetTable_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: SetFilter on the RecordRef, then GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('FilterThenGetTable', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_FilterThenGetTable_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: SetFilter on the RecordRef, then GetTable of a filtered record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('FilterThenGetTable', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenSame_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: Close, Open of the same table, SetFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenSame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenSame_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: Close, Open of the same table, SetFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenSame', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenOther_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: Close, Open of another table, SetFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenOther_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: Close, Open of another table, SetFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenOther', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignSame_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: := of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignSame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignSame_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: := of another filtered RecordRef on the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignSame', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignOther_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: := of a filtered RecordRef on another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignOther_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: := of a filtered RecordRef on another table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignOther', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CopySame_Yes_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: Copy of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CopySame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CopySame_No_TakesHandlerView()
    // CLAIM: AddTable and SetView; handler: Copy of another filtered RecordRef on the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CopySame', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOnly_Yes_GetViewRaises()
    // CLAIM: AddTable and SetView; handler: Close, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOnly', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOnly_No_GetViewRaises()
    // CLAIM: AddTable and SetView; handler: Close, answer false: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOnly', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_ClearOnly_Yes_GetViewRaises()
    // CLAIM: AddTable and SetView; handler: Clear of the RecordRef, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('ClearOnly', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_ClearOnly_No_GetViewRaises()
    // CLAIM: AddTable and SetView; handler: Clear of the RecordRef, answer false: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('ClearOnly', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_Untouched_Yes_KeepsView()
    // CLAIM: AddRecord of a filtered record; handler: the handler leaves the RecordRef alone, answer true: GetView gives the view from before RunModal.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('Untouched', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_Untouched_No_KeepsView()
    // CLAIM: AddRecord of a filtered record; handler: the handler leaves the RecordRef alone, answer false: GetView gives the view from before RunModal.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('Untouched', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_SetFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: SetFilter on a field of the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('SetFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_SetFilter_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: SetFilter on a field of the RecordRef, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('SetFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableFiltered_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableFiltered', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableFiltered_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableFiltered', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableRecFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a record of the same table after SetRecFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableRecFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableRecFilter_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a record of the same table after SetRecFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableRecFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableNoFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a record of the same table without filters, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableNoFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableNoFilter_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a record of the same table without filters, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableNoFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableOtherField_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a record of the same table with a filter on Id and on a field that was not added to the builder, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableOtherField', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7),Name=FILTER(x))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableSorted_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of the same table with another key, descending, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableSorted', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Name,Id) ORDER(Descending) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableTemp_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered temporary record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableTemp', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableTemp_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered temporary record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableTemp', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableOther_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableOther_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of another table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableOther', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableThenFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of the same table, then SetFilter on the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableThenFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(8))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableThenFilter_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of the same table, then SetFilter on the RecordRef, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableThenFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(8))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_FilterThenGetTable_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: SetFilter on the RecordRef, then GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('FilterThenGetTable', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_FilterThenGetTable_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: SetFilter on the RecordRef, then GetTable of a filtered record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('FilterThenGetTable', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenSame_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: Close, Open of the same table, SetFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenSame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenSame_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: Close, Open of the same table, SetFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenSame', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenOther_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: Close, Open of another table, SetFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenOther_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: Close, Open of another table, SetFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenOther', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignSame_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: := of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignSame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignSame_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: := of another filtered RecordRef on the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignSame', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignOther_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: := of a filtered RecordRef on another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignOther_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: := of a filtered RecordRef on another table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignOther', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CopySame_Yes_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: Copy of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CopySame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CopySame_No_TakesHandlerView()
    // CLAIM: AddRecord of a filtered record; handler: Copy of another filtered RecordRef on the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CopySame', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOnly_Yes_GetViewRaises()
    // CLAIM: AddRecord of a filtered record; handler: Close, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOnly', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOnly_No_GetViewRaises()
    // CLAIM: AddRecord of a filtered record; handler: Close, answer false: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOnly', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_ClearOnly_Yes_GetViewRaises()
    // CLAIM: AddRecord of a filtered record; handler: Clear of the RecordRef, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('ClearOnly', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_ClearOnly_No_GetViewRaises()
    // CLAIM: AddRecord of a filtered record; handler: Clear of the RecordRef, answer false: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('ClearOnly', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_Untouched_Yes_KeepsView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: the handler leaves the RecordRef alone, answer true: GetView gives the view from before RunModal.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('Untouched', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_Untouched_No_KeepsView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: the handler leaves the RecordRef alone, answer false: GetView gives the view from before RunModal.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('Untouched', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_SetFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: SetFilter on a field of the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('SetFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_SetFilter_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: SetFilter on a field of the RecordRef, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('SetFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableFiltered_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableFiltered', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableFiltered_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableFiltered', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableRecFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a record of the same table after SetRecFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableRecFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableRecFilter_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a record of the same table after SetRecFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableRecFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableNoFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a record of the same table without filters, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableNoFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableNoFilter_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a record of the same table without filters, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableNoFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableOtherField_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a record of the same table with a filter on Id and on a field that was not added to the builder, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableOtherField', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7),Name=FILTER(x))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7),Field2=1(x))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableSorted_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of the same table with another key, descending, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableSorted', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Name,Id) ORDER(Descending) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field2,Field1) ORDER(1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableTemp_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered temporary record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableTemp', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableTemp_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered temporary record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableTemp', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableOther_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableOther_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of another table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableOther', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableThenFilter_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of the same table, then SetFilter on the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableThenFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(8))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableThenFilter_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of the same table, then SetFilter on the RecordRef, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableThenFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(8))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(8))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_FilterThenGetTable_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: SetFilter on the RecordRef, then GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('FilterThenGetTable', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_FilterThenGetTable_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: SetFilter on the RecordRef, then GetTable of a filtered record of the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('FilterThenGetTable', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenSame_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, Open of the same table, SetFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenSame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenSame_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, Open of the same table, SetFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenSame', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenOther_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, Open of another table, SetFilter, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenOther_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, Open of another table, SetFilter, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenOther', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignSame_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: := of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignSame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignSame_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: := of another filtered RecordRef on the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignSame', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignOther_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: := of a filtered RecordRef on another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignOther_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: := of a filtered RecordRef on another table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignOther', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CopySame_Yes_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Copy of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CopySame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CopySame_No_TakesHandlerView()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Copy of another filtered RecordRef on the same table, answer false: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CopySame', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOnly_Yes_GetViewRaises()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOnly', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'error RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOnly_No_GetViewRaises()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, answer false: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOnly', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'error RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_ClearOnly_Yes_GetViewRaises()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Clear of the RecordRef, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('ClearOnly', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'error RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_ClearOnly_No_GetViewRaises()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Clear of the RecordRef, answer false: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('ClearOnly', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'error RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_SetFilter_SecondStartsWithoutFilter()
    // CLAIM: AddTable and SetView; handler: SetFilter on a field of the RecordRef, answer true: the second RunModal starts without a filter.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('SetFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_GetTableFiltered_SecondStartsWithoutFilter()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of the same table, answer true: the second RunModal starts without a filter.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableFiltered', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_GetTableOther_SecondStartsWithoutFilter()
    // CLAIM: AddTable and SetView; handler: GetTable of a filtered record of another table, answer true: the second RunModal starts without a filter.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67699 VERSION(1) SORTING(Field1) out 67699 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_AssignSame_SecondStartsWithoutFilter()
    // CLAIM: AddTable and SetView; handler: := of another filtered RecordRef on the same table, answer true: the second RunModal starts without a filter.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignSame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) out 67698 VERSION(1) SORTING(Field1)]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_CloseOnly_SecondRunModalFalse()
    // CLAIM: AddTable and SetView; handler: Close, answer true: the second RunModal returns false and calls no handler.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOnly', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_SetFilter_SecondStartsWithAddedFilter()
    // CLAIM: AddRecord of a filtered record; handler: SetFilter on a field of the RecordRef, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('SetFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_GetTableFiltered_SecondStartsWithAddedFilter()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of the same table, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableFiltered', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_GetTableOther_SecondStartsWithAddedFilter()
    // CLAIM: AddRecord of a filtered record; handler: GetTable of a filtered record of another table, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_AssignSame_SecondStartsWithAddedFilter()
    // CLAIM: AddRecord of a filtered record; handler: := of another filtered RecordRef on the same table, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignSame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_CloseOnly_SecondRunModalFalse()
    // CLAIM: AddRecord of a filtered record; handler: Close, answer true: the second RunModal returns false and calls no handler.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOnly', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_SetFilter_SecondStartsWithAddedFilter()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: SetFilter on a field of the RecordRef, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('SetFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_GetTableFiltered_SecondStartsWithAddedFilter()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of the same table, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableFiltered', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_GetTableOther_SecondStartsWithAddedFilter()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: GetTable of a filtered record of another table, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_AssignSame_SecondStartsWithAddedFilter()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: := of another filtered RecordRef on the same table, answer true: the second RunModal starts with the filter the table was added with.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignSame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1..3))');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', '67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_CloseOnly_SecondRunModalFalse()
    // CLAIM: AddRecordRef of a filtered RecordRef; handler: Close, answer true: the second RunModal returns false and calls no handler.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOnly', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Initialize('Untouched', true);
        Observer.Observe('next', 'second RunModal');
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) out error RecordNotOpened]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('next', 'second RunModal');
        Observer.Expect('RunModal', 'false');
        Observer.Expect('handler', '');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '1');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('caller', 'error RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoTablesHandler')]
    procedure TwoTables_SetFilter_TakesHandlerView()
    // CLAIM: AddTable with SetView and a second table; handler: SetFilter on a field of the RecordRef, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Child: Record "W3 Child";
    begin
        Initialize('SetFilter', true);
        BuildTable(FPB);
        Child.SetFilter(Id, '4');
        FPB.AddRecord('Children', Child);
        FPB.AddFieldNo('Children', 1);
        RunAndObserve(Observer, FPB);
        ObserveView(Observer, FPB, 'Children', false, 'view of the other table');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '2');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('view of the other table', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(4))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoTablesHandler')]
    procedure TwoTables_GetTableFiltered_TakesHandlerView()
    // CLAIM: AddTable with SetView and a second table; handler: GetTable of a filtered record of the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Child: Record "W3 Child";
    begin
        Initialize('GetTableFiltered', true);
        BuildTable(FPB);
        Child.SetFilter(Id, '4');
        FPB.AddRecord('Children', Child);
        FPB.AddFieldNo('Children', 1);
        RunAndObserve(Observer, FPB);
        ObserveView(Observer, FPB, 'Children', false, 'view of the other table');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '2');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('view of the other table', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(4))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoTablesHandler')]
    procedure TwoTables_GetTableOther_TakesHandlerView()
    // CLAIM: AddTable with SetView and a second table; handler: GetTable of a filtered record of another table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Child: Record "W3 Child";
    begin
        Initialize('GetTableOther', true);
        BuildTable(FPB);
        Child.SetFilter(Id, '4');
        FPB.AddRecord('Children', Child);
        FPB.AddFieldNo('Children', 1);
        RunAndObserve(Observer, FPB);
        ObserveView(Observer, FPB, 'Children', false, 'view of the other table');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4)) out 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(7)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '2');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('view of the other table', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(4))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoTablesHandler')]
    procedure TwoTables_AssignSame_TakesHandlerView()
    // CLAIM: AddTable with SetView and a second table; handler: := of another filtered RecordRef on the same table, answer true: GetView gives the view of the RecordRef as the handler left it.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Child: Record "W3 Child";
    begin
        Initialize('AssignSame', true);
        BuildTable(FPB);
        Child.SetFilter(Id, '4');
        FPB.AddRecord('Children', Child);
        FPB.AddFieldNo('Children', 1);
        RunAndObserve(Observer, FPB);
        ObserveView(Observer, FPB, 'Children', false, 'view of the other table');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4)) out 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(7)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4))]');
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(7))');
        Observer.Expect('view names', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(7))');
        Observer.Expect('Count', '2');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('view of the other table', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(4))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoTablesHandler')]
    procedure TwoTables_CloseOnly_GetViewRaises()
    // CLAIM: AddTable with SetView and a second table; handler: Close, answer true: GetView raises RecordNotOpened.
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Child: Record "W3 Child";
    begin
        Initialize('CloseOnly', true);
        BuildTable(FPB);
        Child.SetFilter(Id, '4');
        FPB.AddRecord('Children', Child);
        FPB.AddFieldNo('Children', 1);
        RunAndObserve(Observer, FPB);
        ObserveView(Observer, FPB, 'Children', false, 'view of the other table');
        Observer.Expect('RunModal', 'true');
        Observer.Expect('handler', '[in 67698 VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3)) and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4)) out error RecordNotOpened and 67699 VERSION(1) SORTING(Field1) WHERE(Field1=1(4))]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('view names|text', 'The record is not open.');
        Observer.Expect('view names|code', 'RecordNotOpened');
        Observer.Expect('Count', '2');
        Observer.Expect('Name', 'Rows');
        Observer.Expect('view of the other table', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(4))');
        Observer.Verify();
    end;
}
