// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80101 "PAG FPH Cells Z"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Text;
        Answer: Boolean;
        HandlerLog: Text;
        CallerRef: RecordRef;
        GlobalRef: RecordRef;
        LogOthers: Boolean;

    [FilterPageHandler]
    procedure StepHandler(var RecRef: RecordRef): Boolean
    begin
        HandlerLog += '[in ' + ViewOf(RecRef) + Others();
        DoStep(RecRef);
        HandlerLog += ' out ' + ViewOf(RecRef) + Others() + ']';
        exit(Answer);
    end;

    local procedure Others(): Text
    begin
        if not LogOthers then
            exit('');
        exit(' {caller ' + ViewOf(CallerRef) + ' global ' + ViewOf(GlobalRef) + '}');
    end;

    local procedure DoStep(var RecRef: RecordRef)
    var
        Row: Record "W3 Row";
        Child: Record "W3 Child";
        Other: RecordRef;
        IdSecond: Record "FPH B IdSecond";
    begin
        case Mode of
            'Set7':
                RecRef.Field(1).SetFilter('7');
            'IdSecond':
                begin
                    IdSecond.SetFilter(Number, '7');
                    RecRef.GetTable(IdSecond);
                end;
            'Set9':
                RecRef.Field(1).SetFilter('9');
            'Assign':
                RecRef := GlobalRef;
            'AssignThenSet7':
                begin
                    RecRef := GlobalRef;
                    RecRef.Field(1).SetFilter('7');
                end;
            'Move7':
                begin
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'MoveSameFilter':
                begin
                    Row.SetFilter(Id, '1..3');
                    RecRef.GetTable(Row);
                end;
            'AssignSameFilter':
                begin
                    Other.Open(Database::"W3 Row");
                    Other.Field(1).SetFilter('1..3');
                    RecRef := Other;
                end;
            'CopySameFilter':
                begin
                    Other.Open(Database::"W3 Row");
                    Other.Field(1).SetFilter('1..3');
                    RecRef.Copy(Other);
                end;
            'ReopenSameFilter':
                begin
                    RecRef.Close();
                    RecRef.Open(Database::"W3 Row");
                    RecRef.Field(1).SetFilter('1..3');
                end;
            'MoveNoFilter':
                RecRef.GetTable(Row);
            'MoveChildSameFilter':
                begin
                    Child.SetFilter(Id, '1..3');
                    RecRef.GetTable(Child);
                end;
            'Group2':
                begin
                    RecRef.FilterGroup(2);
                    RecRef.Field(1).SetFilter('7');
                    RecRef.FilterGroup(0);
                end;
            'Group2And0':
                begin
                    RecRef.FilterGroup(2);
                    RecRef.Field(1).SetFilter('7');
                    RecRef.FilterGroup(0);
                    RecRef.Field(1).SetFilter('8');
                end;
            'Group2OtherField':
                begin
                    RecRef.FilterGroup(2);
                    RecRef.Field(2).SetFilter('x');
                    RecRef.FilterGroup(0);
                end;
        end;
    end;

    local procedure ViewOf(var RecRef: RecordRef): Text
    var
        ViewText: Text;
    begin
        if TryView(RecRef, ViewText) then
            exit(ViewText);
        ViewText := 'error ' + GetLastErrorText();
        ClearLastError();
        exit(ViewText);
    end;

    [TryFunction]
    local procedure TryView(var RecRef: RecordRef; var ViewText: Text)
    var
        Group2: Text;
    begin
        ViewText := Format(RecRef.Number()) + ' ' + Short(RecRef.GetView(false));
        RecRef.FilterGroup(2);
        Group2 := RecRef.GetFilters();
        RecRef.FilterGroup(0);
        if Group2 <> '' then
            ViewText += ' group2 ' + Group2;
    end;

    local procedure Short(ViewText: Text): Text
    begin
        exit(ViewText.Replace('VERSION(1) ', '').Replace('SORTING', 'S').Replace('WHERE', 'W').Replace('Field', 'F'));
    end;

    [TryFunction]
    local procedure TryRunModal(var FPB: FilterPageBuilder; var Result: Boolean)
    begin
        Result := FPB.RunModal();
    end;

    [TryFunction]
    local procedure TryBuilderView(var FPB: FilterPageBuilder; UseNames: Boolean; var ViewText: Text)
    begin
        ViewText := Short(FPB.GetView('Rows', UseNames));
    end;

    local procedure ViewB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder; ObservedName: Text)
    var
        ViewText: Text;
    begin
        if TryBuilderView(FPB, false, ViewText) then
            Observer.Observe(ObservedName, ViewText)
        else
            Observer.ObserveError(ObservedName);
    end;

    local procedure ViewNames(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder; ObservedName: Text)
    var
        ViewText: Text;
    begin
        if TryBuilderView(FPB, true, ViewText) then
            Observer.Observe(ObservedName, ViewText)
        else
            Observer.ObserveError(ObservedName);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder; NewMode: Text; NewAnswer: Boolean; ObservedName: Text)
    var
        Result: Boolean;
    begin
        Mode := NewMode;
        Answer := NewAnswer;
        HandlerLog := '';
        ClearLastError();
        if TryRunModal(FPB, Result) then
            Observer.Observe(ObservedName, Format(Result, 0, 9))
        else
            Observer.ObserveError(ObservedName);
        Observer.Observe(ObservedName + ' saw', HandlerLog);
    end;

    local procedure Start()
    begin
        Clear(CallerRef);
        Clear(GlobalRef);
        LogOthers := false;
    end;

    local procedure BuildTable(var FPB: FilterPageBuilder; WithView: Boolean)
    var
        Row: Record "W3 Row";
    begin
        FPB.AddTable('Rows', Database::"W3 Row");
        FPB.AddFieldNo('Rows', 1);
        if not WithView then
            exit;
        Row.SetFilter(Id, '1..3');
        FPB.SetView('Rows', Row.GetView(false));
    end;

    local procedure BuildRecord(var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
    end;

    local procedure BuildRecRef(var FPB: FilterPageBuilder)
    begin
        CallerRef.Open(Database::"W3 Row");
        CallerRef.Field(1).SetFilter('1..3');
        FPB.AddRecordRef('Rows', CallerRef);
        FPB.AddFieldNo('Rows', 1);
    end;

    local procedure Refs(var Observer: Codeunit "Probe Observer"; ObservedName: Text)
    begin
        Observer.Observe(ObservedName + ' caller', ViewOf(CallerRef));
        Observer.Observe(ObservedName + ' global', ViewOf(GlobalRef));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Table_FieldFilterBefore1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB.AddFieldNo('Rows', 2, 'n');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3),F2=1(n)) out 67698 S(F1) W(F1=1(1..3),F2=1(n))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Table_FieldFilterOnlyBefore1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, false);
        FPB.AddFieldNo('Rows', 2, 'n');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F2=1(n)) out 67698 S(F1) W(F2=1(n))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Table_FieldFilterOnlyBefore1_Set7()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, false);
        FPB.AddFieldNo('Rows', 2, 'n');
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F2=1(n)) out 67698 S(F1) W(F1=1(7),F2=1(n))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Record_FieldFilterBefore1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        FPB.AddFieldNo('Rows', 2, 'n');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3),F2=1(n)) out 67698 S(F1) W(F1=1(1..3),F2=1(n))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Record_SameFieldFilterBefore1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(2)) out 67698 S(F1) W(F1=1(2))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_RecRef_FieldFilterBefore1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        FPB.AddFieldNo('Rows', 2, 'n');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3),F2=1(n)) out 67698 S(F1) W(F1=1(1..3),F2=1(n))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Table_AddFieldFilterBefore1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, false);
        FPB.AddField('Rows', Row.Name, 'n');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F2=1(n)) out 67698 S(F1) W(F2=1(n))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Record_IdSecond()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'IdSecond', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80102 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80102 S(F2) W(F2=1(1..3)) out 80102 S(F2) W(F2=1(1..3))]');
        Observer.Expect('view2', 'S(F2) W(F2=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Z_Table_TrueFalse_SetView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', false, 'run2');
        Row.SetFilter(Id, '9');
        FPB.SetView('Rows', Row.GetView(false));
        Run(Observer, FPB, 'Untouched', true, 'run3');
        ViewB(Observer, FPB, 'view3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view3', 'S(F1)');
        Observer.Verify();
    end;
}
