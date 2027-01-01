// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80099 "PAG FPH Cells BE"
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
    begin
        case Mode of
            'Set7':
                RecRef.Field(1).SetFilter('7');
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
    procedure B_Set7_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Set7', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Set7False_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Set7', false, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Untouched_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Assign_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Assign', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(5)) {caller 67698 S(F1) W(F1=1(5)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(5))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(1..3))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(1..3))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_AssignThenSet7_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'AssignThenSet7', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(7))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(1..3))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(1..3))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_AssignChild_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Child");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Assign', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67699 S(F1) W(F1=1(5))} out 67699 S(F1) W(F1=1(5)) {caller 67699 S(F1) W(F1=1(5)) global 67699 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67699 S(F1) W(F1=1(5))');
        Observer.Expect('after1 global', '67699 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(5))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(1..3)) {caller 67699 S(F1) W(F1=1(1..3)) global 67699 S(F1) W(F1=1(1..3))} out 67699 S(F1) W(F1=1(1..3)) {caller 67699 S(F1) W(F1=1(1..3)) global 67699 S(F1) W(F1=1(1..3))}]');
        Observer.Expect('after2 caller', '67699 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67699 S(F1) W(F1=1(1..3))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Move7_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Move7', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Set7_Set9()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Set7', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Set9', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(9)) {caller 67698 S(F1) W(F1=1(9)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(9))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view2', 'S(F1) W(F1=1(9))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Set7_ThreeRuns()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Set7', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'after3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(7)) {caller 67698 S(F1) W(F1=1(7)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after3 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('after3 global', '67698 S(F1) W(F1=1(5))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure B_Assign_Set9()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        GlobalRef.Open(Database::"W3 Row");
        GlobalRef.Field(1).SetFilter('5');
        BuildRecRef(FPB);
        LogOthers := true;
        Run(Observer, FPB, 'Assign', true, 'run1');
        Refs(Observer, 'after1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Set9', true, 'run2');
        Refs(Observer, 'after2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(5))} out 67698 S(F1) W(F1=1(5)) {caller 67698 S(F1) W(F1=1(5)) global 67698 S(F1) W(F1=1(5))}]');
        Observer.Expect('after1 caller', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('after1 global', '67698 S(F1) W(F1=1(5))');
        Observer.Expect('view1', 'S(F1) W(F1=1(5))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) {caller 67698 S(F1) W(F1=1(1..3)) global 67698 S(F1) W(F1=1(1..3))} out 67698 S(F1) W(F1=1(9)) {caller 67698 S(F1) W(F1=1(9)) global 67698 S(F1) W(F1=1(9))}]');
        Observer.Expect('after2 caller', '67698 S(F1) W(F1=1(9))');
        Observer.Expect('after2 global', '67698 S(F1) W(F1=1(9))');
        Observer.Expect('view2', 'S(F1) W(F1=1(9))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_SameFieldBefore1()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        CallerRef.Field(1).SetFilter('1..5');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..5)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_OtherFieldBefore1()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        CallerRef.Field(2).SetFilter('x');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3),F2=1(x)) out 67698 S(F1) W(F1=1(7),F2=1(x))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7),F2=1(x))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7),F2=1(x))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_ResetBefore1()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        CallerRef.Reset();
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_Group2Before1()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        CallerRef.FilterGroup(2);
        CallerRef.Field(2).SetFilter('g');
        CallerRef.FilterGroup(0);
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Name: g out 67698 S(F1) W(F1=1(7)) group2 Name: g]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7)) group2 Name: g');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Name: g out 67698 S(F1) W(F1=1(1..3)) group2 Name: g]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3)) group2 Name: g');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_SameFieldBefore1_False()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        CallerRef.Field(1).SetFilter('1..5');
        Run(Observer, FPB, 'Set7', false, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..5)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_SameFieldBefore1_Untouched()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        CallerRef.Field(1).SetFilter('1..5');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..5)) out 67698 S(F1) W(F1=1(1..5))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..5))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(1..5))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_SameFieldBetween()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        CallerRef.Field(1).SetFilter('1..5');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(1..5))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_OtherFieldBetween()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        CallerRef.Field(2).SetFilter('x');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7),F2=1(x))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_ResetBetween()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        CallerRef.Reset();
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1)');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller after2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_UnfilteredThenFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        CallerRef.Open(Database::"W3 Row"); FPB.AddRecordRef('Rows', CallerRef); FPB.AddFieldNo('Rows', 1);
        CallerRef.Field(1).SetFilter('1..5');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller before2', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller after2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..5)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller before2', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller after2', '67698 S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure C_Record_FilterAfterAdd()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Row.SetFilter(Id, '1..5');
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('record', Row.GetFilters());
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('record', 'Id: 1..5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_SameView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_SameFilterOtherSorting()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetCurrentKey(Name, Id);
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F2,F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_SameFilterDescending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.Ascending(false);
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) ORDER(1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) ORDER(1) out 67698 S(F1) ORDER(1)]');
        Observer.Expect('view2', 'S(F1) ORDER(1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_SortingOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetCurrentKey(Name, Id);
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F2,F1)');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_OtherView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetFilter(Id, '9');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) W(F1=1(9))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_EmptyView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', ''), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'false');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_AddFieldNoSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 1, '7');
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_AddFieldNo1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 1);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_AddFieldNo2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 2);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_AddFieldName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddField('Rows', Row.Name);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Table_AddTableAgain()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"W3 Row"));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('AddTable', 'Rows');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_SameView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_SameFilterOtherSorting()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetCurrentKey(Name, Id);
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F2,F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_SameFilterDescending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.Ascending(false);
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) ORDER(1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) ORDER(1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) ORDER(1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_SortingOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetCurrentKey(Name, Id);
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F2,F1)');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_OtherView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetFilter(Id, '9');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) W(F1=1(9))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_EmptyView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', ''), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'false');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_AddFieldNoSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 1, '7');
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_AddFieldNo1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 1);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_AddFieldNo2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 2);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_AddFieldName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddField('Rows', Row.Name);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_Record_AddTableAgain()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"W3 Row"));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('AddTable', 'Rows');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_SameView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_SameFilterOtherSorting()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Row.Reset();
        Row.SetCurrentKey(Name, Id);
        Row.SetFilter(Id, '7');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('view between', 'S(F2,F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_AddFieldNo1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 1);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_AddFieldNoSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.AddFieldNo('Rows', 1, '7');
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_CallerSetSame()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        CallerRef.Field(1).SetFilter('7');
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_CallerSetViewSame()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        CallerRef.SetView(CallerRef.GetView(false));
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure D_RecRef_CallerSetRangeSame()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        CallerRef.Field(1).SetRange(7);
        ViewB(Observer, FPB, 'view between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view between', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_MoveSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveSameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_AssignSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'AssignSameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_CopySameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'CopySameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_ReopenSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'ReopenSameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_MoveChildSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveChildSameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) out 67699 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_MoveSameFilter_False()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveSameFilter', false, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_TableNoView_MoveNoFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, false);
        Run(Observer, FPB, 'MoveNoFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view1', 'S(F1)');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_RecRef_MoveSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'MoveSameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', '67698 S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Record_MoveSameFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'MoveSameFilter', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_Group2()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Group2', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) group2 Id: 7 out 67698 S(F1) group2 Id: 7]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_Group2And0()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Group2And0', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(8)) group2 Id: 7]');
        Observer.Expect('view1', 'S(F1) W(F1=1(8))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) group2 Id: 7 out 67698 S(F1) group2 Id: 7]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Table_Group2OtherField()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Group2OtherField', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3)) group2 Name: x]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) group2 Name: x out 67698 S(F1) group2 Name: x]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Record_Group2()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Group2', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Id: 7 out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Record_Group2And0()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Group2And0', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(8)) group2 Id: 7]');
        Observer.Expect('view1', 'S(F1) W(F1=1(8))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Id: 7 out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_Record_Group2OtherField()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Group2OtherField', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3)) group2 Name: x]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Name: x out 67698 S(F1) W(F1=1(1..3)) group2 Name: x]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_RecRef_Group2()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Group2', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', '67698 S(F1) W(F1=1(1..3)) group2 Id: 7');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Id: 7 out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', '67698 S(F1) W(F1=1(1..3)) group2 Id: 7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_RecRef_Group2And0()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Group2And0', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(8)) group2 Id: 7]');
        Observer.Expect('view1', 'S(F1) W(F1=1(8))');
        Observer.Expect('caller1', '67698 S(F1) W(F1=1(8)) group2 Id: 7');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Id: 7 out 67698 S(F1) W(F1=1(1..3)) group2 Id: 7]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', '67698 S(F1) W(F1=1(1..3)) group2 Id: 7');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_RecRef_Group2OtherField()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Group2OtherField', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Observer.Observe('caller1', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('caller2', ViewOf(CallerRef));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3)) group2 Name: x]');
        Observer.Expect('view1', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller1', '67698 S(F1) W(F1=1(1..3)) group2 Name: x');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Name: x out 67698 S(F1) W(F1=1(1..3)) group2 Name: x]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('caller2', '67698 S(F1) W(F1=1(1..3)) group2 Name: x');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure E_RecordGroup2AtAdd_Set7()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Start();
        Row.FilterGroup(2);
        Row.SetFilter(Name, 'g');
        Row.FilterGroup(0);
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Name: g out 67698 S(F1) W(F1=1(7)) group2 Name: g]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Name: g out 67698 S(F1) W(F1=1(1..3)) group2 Name: g]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;
}
