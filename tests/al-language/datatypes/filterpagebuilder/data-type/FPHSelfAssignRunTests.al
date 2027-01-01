// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what RunModal answers on a FilterPageBuilder with no filter controls (emptied by a self-assignment, cleared or never filled) and which handler runs.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80104 "PAG FPH Cells S"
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
        GlobalFPB: FilterPageBuilder;
        StatementFPB: FilterPageBuilder;
        GlobalTab: Record "FPH U Table";
        GlobalPage: Page "FPH U Page";

    [FilterPageHandler]
    procedure StepHandler(var RecRef: RecordRef): Boolean
    var
        Raises: Boolean;
    begin
        HandlerLog += '[in ' + ViewOf(RecRef) + Others();
        Raises := Mode.StartsWith('Raise');
        Mode := Mode.Replace('Raise', '');
        DoStep(RecRef);
        HandlerLog += ' out ' + ViewOf(RecRef) + Others() + ']';
        if Raises then
            Error('boom');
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
            'Close':
                RecRef.Close();
            'Clear':
                Clear(RecRef);
            'Open7':
                begin
                    RecRef.Open(Database::"W3 Row");
                    RecRef.Field(1).SetFilter('7');
                end;
            'MoveChild7':
                begin
                    Child.SetFilter(Id, '7');
                    RecRef.GetTable(Child);
                end;
            'MoveChildSorted':
                begin
                    Child.SetCurrentKey(ParentId);
                    Child.SetFilter(Id, '7');
                    RecRef.GetTable(Child);
                end;
            'MoveRowSorted':
                begin
                    Row.SetCurrentKey(Name);
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'MoveRowDesc':
                begin
                    Row.Ascending(false);
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'KeyIndex2':
                RecRef.CurrentKeyIndex(2);
            'Insert':
                begin
                    Row.Id := 4711;
                    Row.Insert();
                end;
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
    procedure S_Self_Statement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB := FPB;
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_Self_StatementAnswered()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Self_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB := FPB;
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Self_NoHandlerStatement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB := FPB;
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Self_TwoControls()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB.AddTable('Rows2', Database::"W3 Row");
        FPB := FPB;
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Param_Itself()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        ParamItself(Observer, FPB);
        State(Observer, FPB, 'after');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('inside count', '0');
        Observer.Expect('inside view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_Param_BothThenAdd()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        AssignThenAdd(Observer, FPB, FPB);
        State(Observer, FPB, 'after');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('source count', '0');
        Observer.Expect('source view', '');
        Observer.Expect('source2 count', '1');
        Observer.Expect('source2 view', 'S(F1)');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1)');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    procedure S_Param_ByValueSource()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        AssignByValue(FPB, FPB);
        State(Observer, FPB, 'after');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Param_FromGlobal()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        Clear(GlobalFPB);
        BuildTable(GlobalFPB, true);
        ParamFromGlobal(GlobalFPB);
        State(Observer, GlobalFPB, 'after');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run3');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Param_IntoGlobal()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        Clear(GlobalFPB);
        BuildTable(GlobalFPB, true);
        ParamIntoGlobal(GlobalFPB);
        State(Observer, GlobalFPB, 'after');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run3');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Fresh_Run()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Fresh_Statement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Cleared_Run()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Clear(FPB);
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Cleared_Statement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Clear(FPB);
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClearedAnswered_Run()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClearedAnswered_Statement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Fresh_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    procedure S_Fresh_NoHandlerStatement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        RunStatement(Observer, FPB, 'run2');
        State(Observer, FPB, 'after');
        Observer.Expect('run2', 'ran');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after count', '0');
        Observer.Expect('after view', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_VarProc_ClearAndRun()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        H1Clear(Observer, FPB);
        State(Observer, FPB, 'after');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_VarProc_AssignAndRun()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        H1Assign(Observer, FPB);
        State(Observer, FPB, 'after');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClosedNoHandler_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildTable(GlobalFPB, true);
        Run(Observer, GlobalFPB, 'Close', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    procedure S_ClosedNoHandler_2()
    var
        Observer: Codeunit "Probe Observer";
        Fresh: FilterPageBuilder;
        Result: Boolean;
    begin
        ClearLastError();
        if TryRunModal(GlobalFPB, Result) then
            Observer.Observe('try', Format(Result, 0, 9))
        else
            Observer.ObserveError('try');
        Observer.Observe('try lasterror', GetLastErrorText());
        ClearLastError();
        if GlobalFPB.RunModal() then
            Observer.Observe('if', 'true')
        else
            Observer.Observe('if', 'false');
        Observer.Observe('if lasterror', GetLastErrorText());
        // control: a control that was never run, no handler
        BuildTable(Fresh, true);
        ClearLastError();
        if TryRunModal(Fresh, Result) then
            Observer.Observe('fresh', Format(Result, 0, 9))
        else
            Observer.ObserveError('fresh');
        Observer.Observe('fresh lasterror', GetLastErrorText());
        Observer.Expect('try', 'false');
        Observer.Expect('try lasterror', 'The record is not open.');
        Observer.Expect('if', 'false');
        Observer.Expect('if lasterror', 'The record is not open.');
        Observer.Expect('fresh', 'false');
        Observer.Expect('fresh lasterror', 'Unhandled UI: FilterPage 9598');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClosedWithHandler_Used()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Observe('run2 lasterror', GetLastErrorText());
        Observer.Observe('run2 errorcode', GetLastErrorCode());
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('run2 lasterror', 'The record is not open.');
        Observer.Expect('run2 errorcode', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClosedWithHandler_Statement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        RunStatement(Observer, FPB, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2|text', 'The record is not open.');
        Observer.Expect('run2|code', 'RecordNotOpened');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClearedWithHandler_Used()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Clear', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Observe('run2 lasterror', GetLastErrorText());
        Observer.Observe('run2 errorcode', GetLastErrorCode());
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('run2 lasterror', 'The record is not open.');
        Observer.Expect('run2 errorcode', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClosedWithHandler_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        CallerRef.Open(Database::"W3 Row");
        GlobalFPB.AddRecordRef('Rows', CallerRef);
        GlobalFPB.AddFieldNo('Rows', 1);
        Run(Observer, GlobalFPB, 'Close', true, 'run1');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run2');
        Observer.Observe('run2 lasterror', GetLastErrorText());
        Observer.Observe('run2 errorcode', GetLastErrorCode());
        Observer.Expect('run1', 'true');
        Observer.Ignore('run1 saw');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('run2 lasterror', 'The record is not open.');
        Observer.Expect('run2 errorcode', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClosedAnsweredFalse_Used()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Observe('run2 lasterror', GetLastErrorText());
        Observer.Observe('run2 errorcode', GetLastErrorCode());
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('run2 lasterror', '');
        Observer.Expect('run2 errorcode', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_ClosedNoHandlerStatement_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        // a builder of its own: the next test reads it
        BuildTable(StatementFPB, true);
        Run(Observer, StatementFPB, 'Close', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    procedure S_ClosedNoHandlerStatement_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunStatement(Observer, StatementFPB, 'run2');
        Observer.Expect('run2|text', 'The record is not open.');
        Observer.Expect('run2|code', 'RecordNotOpened');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_CallerClosedByTest_AfterRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        CallerRef.Open(Database::"W3 Row");
        GlobalFPB.AddRecordRef('Rows', CallerRef);
        GlobalFPB.AddFieldNo('Rows', 1);
        Run(Observer, GlobalFPB, 'Untouched', true, 'run1');
        CallerRef.Close();
        Run(Observer, GlobalFPB, 'Untouched', true, 'run2');
        Observer.Observe('run2 lasterror', GetLastErrorText());
        Observer.Observe('run2 errorcode', GetLastErrorCode());
        Observer.Expect('run1', 'true');
        Observer.Ignore('run1 saw');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('run2 lasterror', 'The record is not open.');
        Observer.Expect('run2 errorcode', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure S_CallerClosedByTest_BeforeRun()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        CallerRef.Open(Database::"W3 Row");
        FPB.AddRecordRef('Rows', CallerRef);
        FPB.AddFieldNo('Rows', 1);
        CallerRef.Close();
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryStatement(var FPB: FilterPageBuilder)
    begin
        FPB.RunModal();
    end;

    local procedure RunStatement(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder; ObservedName: Text)
    begin
        Mode := 'Untouched';
        Answer := true;
        HandlerLog := '';
        ClearLastError();
        if TryStatement(FPB) then
            Observer.Observe(ObservedName, 'ran')
        else
            Observer.ObserveError(ObservedName);
        Observer.Observe(ObservedName + ' saw', HandlerLog);
    end;

    local procedure ParamItself(var Observer: Codeunit "Probe Observer"; var Target: FilterPageBuilder)
    begin
        Target := Target;
        State(Observer, Target, 'inside');
        Run(Observer, Target, 'Untouched', true, 'run2');
    end;

    local procedure AssignThenAdd(var Observer: Codeunit "Probe Observer"; var Target: FilterPageBuilder; var Source: FilterPageBuilder)
    begin
        Target := Source;
        State(Observer, Source, 'source');
        Target.AddTable('Rows', Database::"W3 Row");
        State(Observer, Source, 'source2');
    end;

    local procedure AssignByValue(var Target: FilterPageBuilder; Source: FilterPageBuilder)
    begin
        Target := Source;
    end;

    local procedure ParamFromGlobal(var Target: FilterPageBuilder)
    begin
        Target := GlobalFPB;
    end;

    local procedure ParamIntoGlobal(var Source: FilterPageBuilder)
    begin
        GlobalFPB := Source;
    end;

    local procedure RunByValue(var Observer: Codeunit "Probe Observer"; FPB: FilterPageBuilder; NewMode: Text; ObservedName: Text)
    begin
        Run(Observer, FPB, NewMode, true, ObservedName);
    end;

    local procedure State(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder; ObservedName: Text)
    begin
        Observer.Observe(ObservedName + ' count', Format(FPB.Count()));
        ViewB(Observer, FPB, ObservedName + ' view');
    end;

    local procedure Assign(var Target: FilterPageBuilder; var Source: FilterPageBuilder)
    begin
        Target := Source;
    end;

    local procedure Prepare(NewMode: Text; NewAnswer: Boolean)
    begin
        Mode := NewMode;
        Answer := NewAnswer;
        HandlerLog := '';
    end;

    local procedure H1Clear(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    begin
        Clear(FPB);
        FPB.AddTable('Rows', Database::"W3 Row");
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
    end;

    local procedure H1Assign(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Other: FilterPageBuilder;
    begin
        Other.AddTable('Rows', Database::"W3 Row");
        Other.AddFieldNo('Rows', 1);
        FPB := Other;
        Run(Observer, FPB, 'Set7', true, 'run1');
    end;
}
