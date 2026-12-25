// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 67698 "W3 Row", table 67699 "W3 Child"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps when a [FilterPageHandler] points its RecordRef at another record instead of
//   setting filters on it. No test needs a row in the database.
//   Test name: <route>_<what the handler does>_<answer of the handler>. The builder starts with the filter Id 1..3.
//   Route Table: AddTable and SetView, then AddFieldNo of field 1.
//   Route Record: AddRecord of a filtered record, then AddFieldNo of field 1.
//   Route RecRef: AddRecordRef of a filtered RecordRef, then AddFieldNo of field 1.
//   Untouched: the handler leaves the RecordRef alone.
//   SetFilter: SetFilter on a field of the RecordRef.
//   GetTableFiltered: GetTable of a filtered record of the same table.
//   GetTableRecFilter: GetTable of a record of the same table after SetRecFilter.
//   GetTableNoFilter: GetTable of a record of the same table without filters.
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
//   TwoTables_*: a builder with two tables; the handler does the step for "W3 Row" only.
//   Observed: RunModal, the views the handler saw, GetView (field numbers and names), Count, Name, and the filter of the caller's record.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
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
    var
        Row: Record "W3 Row";
        TempRow: Record "W3 Row" temporary;
        Child: Record "W3 Child";
        Other: RecordRef;
    begin
        HandlerLog += '[in ' + ViewOf(RecRef);
        if Mode <> 'Untouched' then
            if RecRef.Number() = Database::"W3 Row" then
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
        HandlerLog += ' out ' + ViewOf(RecRef) + ']';
        exit(Answer);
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
    procedure Table_Untouched_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('Untouched', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_Untouched_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('Untouched', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_SetFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('SetFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_SetFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('SetFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableFiltered_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableFiltered', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableFiltered_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableFiltered', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableRecFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableRecFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableRecFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableRecFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableNoFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableNoFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableNoFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableNoFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableTemp_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableTemp', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableTemp_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableTemp', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableOther', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableThenFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableThenFilter', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_GetTableThenFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('GetTableThenFilter', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_FilterThenGetTable_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('FilterThenGetTable', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_FilterThenGetTable_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('FilterThenGetTable', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenSame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenSame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenSame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenSame', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOpenOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOpenOther', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignSame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignSame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignSame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignSame', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignOther', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_AssignOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('AssignOther', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CopySame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CopySame', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CopySame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CopySame', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOnly_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOnly', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_CloseOnly_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('CloseOnly', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_ClearOnly_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('ClearOnly', true);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Table_ClearOnly_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Initialize('ClearOnly', false);
        BuildTable(FPB);
        RunAndObserve(Observer, FPB);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_Untouched_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('Untouched', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_Untouched_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('Untouched', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_SetFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('SetFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_SetFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('SetFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableFiltered_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableFiltered', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableFiltered_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableFiltered', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableRecFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableRecFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableRecFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableRecFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableNoFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableNoFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableNoFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableNoFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableTemp_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableTemp', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableTemp_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableTemp', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableOther', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableThenFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableThenFilter', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_GetTableThenFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('GetTableThenFilter', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_FilterThenGetTable_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('FilterThenGetTable', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_FilterThenGetTable_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('FilterThenGetTable', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenSame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenSame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenSame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenSame', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOpenOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOpenOther', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignSame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignSame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignSame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignSame', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignOther', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_AssignOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('AssignOther', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CopySame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CopySame', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CopySame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CopySame', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOnly_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOnly', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_CloseOnly_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('CloseOnly', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_ClearOnly_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('ClearOnly', true);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Record_ClearOnly_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Initialize('ClearOnly', false);
        BuildRecord(FPB, Row);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', Row.GetView(false));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_Untouched_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('Untouched', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_Untouched_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('Untouched', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_SetFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('SetFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_SetFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('SetFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableFiltered_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableFiltered', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableFiltered_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableFiltered', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableRecFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableRecFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableRecFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableRecFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableNoFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableNoFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableNoFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableNoFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableTemp_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableTemp', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableTemp_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableTemp', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableOther', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableThenFilter_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableThenFilter', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_GetTableThenFilter_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('GetTableThenFilter', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_FilterThenGetTable_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('FilterThenGetTable', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_FilterThenGetTable_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('FilterThenGetTable', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenSame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenSame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenSame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenSame', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOpenOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOpenOther', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignSame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignSame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignSame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignSame', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignOther_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignOther', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_AssignOther_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('AssignOther', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CopySame_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CopySame', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CopySame_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CopySame', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOnly_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOnly', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_CloseOnly_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('CloseOnly', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_ClearOnly_Yes()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('ClearOnly', true);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RecRef_ClearOnly_No()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        CallerRef: RecordRef;
    begin
        Initialize('ClearOnly', false);
        BuildRecRef(FPB, CallerRef);
        RunAndObserve(Observer, FPB);
        Observer.Observe('caller', ViewOf(CallerRef));
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_SetFilter()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_GetTableFiltered()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_GetTableOther()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_AssignSame()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Table_CloseOnly()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_SetFilter()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_GetTableFiltered()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_GetTableOther()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_AssignSame()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_Record_CloseOnly()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_SetFilter()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_GetTableFiltered()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_GetTableOther()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_AssignSame()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure RunAgain_RecRef_CloseOnly()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure TwoTables_SetFilter()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure TwoTables_GetTableFiltered()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure TwoTables_GetTableOther()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure TwoTables_AssignSame()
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
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure TwoTables_CloseOnly()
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
        Observer.Finish();
    end;
}
