// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what a FilterPageBuilder keeps after it is assigned to itself or to another builder, also through var parameters, and what a later RunModal and a later test see.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80105 "PAG FPH Cells W"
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
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Set7_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Untouched_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Untouched', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_AnswerFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_UntouchedFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Untouched', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Self_NoRun_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Set7_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Untouched_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Untouched', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_AnswerFalse_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_UntouchedFalse_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Untouched', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Self_NoRun_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Set7_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Untouched_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Untouched', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_AnswerFalse_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_UntouchedFalse_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Untouched', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure W_Self_NoRun_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Close_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_CloseFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', false, 'run1');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Rebuild_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        BuildTable(FPB, true);
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '1');
        Observer.Expect('self view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1)');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_RebuildOther_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        FPB.AddTable('More', Database::"W3 Row");
        Observer.Observe('count', Format(FPB.Count()));
        Observer.Observe('name', FPB.Name(1));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('count', '1');
        Observer.Expect('name', 'More');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_SetView_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        Row.SetFilter(Id, '5');
        if TrySetView(FPB, Row.GetView(false)) then
            Observer.Observe('setview', 'ok')
        else
            Observer.ObserveError('setview');
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('setview|text', 'Filter control Rows is not defined in the FilterPageBuilder variable.');
        Observer.Expect('setview|code', 'Argument');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Twice_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Unused()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        FPB := FPB;
        BuildTable(FPB, true);
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('self count', '1');
        Observer.Expect('self view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_ByVar_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Assign(FPB, FPB);
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    procedure W_Self_ByVarNoRun_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Assign(FPB, FPB);
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_ThereAndBack_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Copy := FPB;
        FPB := Copy;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '1');
        Observer.Expect('self view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1)');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_ThenCopy_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        Copy := FPB;
        State(Observer, Copy, 'self');
        Run(Observer, Copy, 'Untouched', true, 'run2');
        State(Observer, Copy, 'after2');
        Run(Observer, Copy, 'Untouched', true, 'run3');
        Run(Observer, FPB, 'Untouched', true, 'orig');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Expect('orig', 'false');
        Observer.Expect('orig saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_CopyBefore_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        State(Observer, Copy, 'copy');
        Run(Observer, Copy, 'Untouched', true, 'copy1');
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy count', '1');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Caption_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB.PageCaption('Mine');
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        Observer.Observe('caption', FPB.PageCaption());
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('caption', 'Mine');
        Observer.Verify();
    end;

    [Test]
    procedure W_Self_CaptionNoRun_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        FPB.PageCaption('Mine');
        FPB := FPB;
        Observer.Observe('caption', FPB.PageCaption());
        Observer.Expect('caption', 'Mine');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_TrueThenFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', false, 'run1b');
        FPB := FPB;
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run1b', 'false');
        Observer.Expect('run1b saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Self_Cleared_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        FPB := FPB;
        BuildTable(FPB, true);
        State(Observer, FPB, 'self');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('self count', '1');
        Observer.Expect('self view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1)');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Third_Close_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
        Third: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Third := Copy;
        State(Observer, Third, 'third');
        Run(Observer, Third, 'Untouched', true, 'run2');
        State(Observer, Third, 'after2');
        Run(Observer, Third, 'Untouched', true, 'run3');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('third count', '1');
        Observer.Expect('third view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Back_Close_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        FPB := Copy;
        State(Observer, FPB, 'back');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('back count', '1');
        Observer.Expect('back view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CopyOpens_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Run(Observer, Copy, 'Open7', true, 'copy2');
        State(Observer, Copy, 'copy');
        State(Observer, FPB, 'orig');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Run(Observer, FPB, 'Untouched', true, 'orig1');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy count', '1');
        Observer.Expect('copy view', 'S(F1)');
        Observer.Expect('orig count', '1');
        Observer.Expect('orig view', 'S(F1)');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('orig1', 'true');
        Observer.Expect('orig1 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Third_Close_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
        Third: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Third := Copy;
        State(Observer, Third, 'third');
        Run(Observer, Third, 'Untouched', true, 'run2');
        State(Observer, Third, 'after2');
        Run(Observer, Third, 'Untouched', true, 'run3');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('third count', '1');
        Observer.Expect('third view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Back_Close_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        FPB := Copy;
        State(Observer, FPB, 'back');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('back count', '1');
        Observer.Expect('back view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CopyOpens_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Run(Observer, Copy, 'Open7', true, 'copy2');
        State(Observer, Copy, 'copy');
        State(Observer, FPB, 'orig');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Run(Observer, FPB, 'Untouched', true, 'orig1');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy count', '1');
        Observer.Expect('copy view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig count', '1');
        Observer.Expect('orig view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('orig1', 'true');
        Observer.Expect('orig1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Third_Close_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
        Third: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Third := Copy;
        State(Observer, Third, 'third');
        Run(Observer, Third, 'Untouched', true, 'run2');
        State(Observer, Third, 'after2');
        Run(Observer, Third, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('third count', '1');
        Observer.Expect('third view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Back_Close_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        FPB := Copy;
        State(Observer, FPB, 'back');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('back count', '1');
        Observer.Expect('back view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CopyOpens_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Run(Observer, Copy, 'Open7', true, 'copy2');
        State(Observer, Copy, 'copy');
        State(Observer, FPB, 'orig');
        Refs(Observer, 'refs');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Run(Observer, FPB, 'Untouched', true, 'orig1');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy count', '1');
        Observer.Expect('copy view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig count', '1');
        Observer.Expect('orig view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('orig1', 'true');
        Observer.Expect('orig1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Third_CloseFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
        Third: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', false, 'copy1');
        Third := Copy;
        State(Observer, Third, 'third');
        Run(Observer, Third, 'Untouched', true, 'run2');
        State(Observer, Third, 'after2');
        Run(Observer, Third, 'Untouched', true, 'run3');
        Observer.Expect('copy1', 'false');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('third count', '1');
        Observer.Expect('third view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Third_Clear_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
        Third: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Clear', true, 'copy1');
        Third := Copy;
        State(Observer, Third, 'third');
        Run(Observer, Third, 'Untouched', true, 'run2');
        State(Observer, Third, 'after2');
        Run(Observer, Third, 'Untouched', true, 'run3');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('third count', '1');
        Observer.Expect('third view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Third_Answered_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
        Third: FilterPageBuilder;
    begin
        Start();
        BuildTable(Third, true);
        Run(Observer, Third, 'Set7', true, 'third0');
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Third := Copy;
        State(Observer, Third, 'third');
        Run(Observer, Third, 'Untouched', true, 'run2');
        State(Observer, Third, 'after2');
        Run(Observer, Third, 'Untouched', true, 'run3');
        Observer.Expect('third0', 'true');
        Observer.Expect('third0 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('third count', '1');
        Observer.Expect('third view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1)');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Back_Answered_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        FPB := Copy;
        State(Observer, FPB, 'back');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(7)) out error The record is not open.]');
        Observer.Expect('back count', '1');
        Observer.Expect('back view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1)');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_ByValue_Closed_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        RunByValue(Observer, Copy, 'Untouched', 'value');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('value', 'true');
        Observer.Expect('value saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CopySelf_Closed_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        Copy := Copy;
        State(Observer, Copy, 'self');
        Run(Observer, Copy, 'Untouched', true, 'run2');
        State(Observer, Copy, 'after2');
        Run(Observer, Copy, 'Untouched', true, 'run3');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('self count', '0');
        Observer.Expect('self view', '');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('after2 count', '0');
        Observer.Expect('after2 view', '');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CopyMoves_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'MoveChild7', true, 'copy1');
        State(Observer, Copy, 'copy');
        State(Observer, FPB, 'orig');
        Refs(Observer, 'refs');
        Run(Observer, FPB, 'Untouched', true, 'orig1');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Refs(Observer, 'refs2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy count', '1');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('orig count', '1');
        Observer.Expect('orig view', 'S(F1) W(F1=1(7))');
        Observer.Expect('refs caller', '67699 S(F1) W(F1=1(7))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('orig1', 'true');
        Observer.Expect('orig1 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Expect('refs2 caller', '67699 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs2 global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CallerOpens_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Close', false, 'run1');
        Refs(Observer, 'refs');
        Run(Observer, FPB, 'Open7', true, 'run2');
        State(Observer, FPB, 'after2');
        Refs(Observer, 'refs2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Refs(Observer, 'refs3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('refs caller', 'error The record is not open.');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(7))');
        Observer.Expect('refs2 caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('refs2 global', 'error The record is not open.');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('refs3 caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs3 global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_CallerReopened_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Close', false, 'run1');
        CallerRef.Open(Database::"W3 Row");
        CallerRef.Field(1).SetFilter('8');
        State(Observer, FPB, 'after');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        State(Observer, FPB, 'after2');
        Refs(Observer, 'refs');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1) W(F1=1(8))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(8)) out 67698 S(F1) W(F1=1(8))]');
        Observer.Expect('after2 count', '1');
        Observer.Expect('after2 view', 'S(F1) W(F1=1(8))');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(8))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Later_Restart_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildRecRef(GlobalFPB);
        Run(Observer, GlobalFPB, 'Set7', true, 'run1');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    procedure W_Later_Restart_2()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Observer.Observe('caller', ViewOf(CallerRef));
        ReadCaller(Observer);
        Ref := CallerRef;
        Observer.Observe('assigned', ViewOf(Ref));
        State(Observer, GlobalFPB, 'builder');
        Observer.Expect('caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('number', '67698');
        Observer.Expect('filters', 'Id: 1..3');
        Observer.Expect('assigned', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('builder count', '1');
        Observer.Expect('builder view', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Later_Move_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildRecRef(GlobalFPB);
        Run(Observer, GlobalFPB, 'MoveChild7', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Verify();
    end;

    [Test]
    procedure W_Later_Move_2()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Observer.Observe('caller', ViewOf(CallerRef));
        ReadCaller(Observer);
        Ref := CallerRef;
        Observer.Observe('assigned', ViewOf(Ref));
        State(Observer, GlobalFPB, 'builder');
        Observer.Expect('caller', '67699 S(F1) W(F1=1(7))');
        Observer.Expect('number', '67699');
        Observer.Expect('filters', 'Id: 7');
        Observer.Expect('assigned', '67699 S(F1) W(F1=1(7))');
        Observer.Expect('builder count', '1');
        Observer.Expect('builder view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Later_Close_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildRecRef(GlobalFPB);
        Run(Observer, GlobalFPB, 'Close', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    procedure W_Later_Close_2()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Observer.Observe('caller', ViewOf(CallerRef));
        ReadCaller(Observer);
        Ref := CallerRef;
        Observer.Observe('assigned', ViewOf(Ref));
        State(Observer, GlobalFPB, 'builder');
        Observer.Expect('caller', 'error The record is not open.');
        Observer.Expect('number', '0');
        Observer.Expect('filters|text', 'The record is not open.');
        Observer.Expect('filters|code', 'RecordNotOpened');
        Observer.Expect('assigned', 'error The record is not open.');
        Observer.Expect('builder count', '1');
        Observer.Expect('builder view|text', 'The record is not open.');
        Observer.Expect('builder view|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Later_Clear_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildRecRef(GlobalFPB);
        Run(Observer, GlobalFPB, 'Clear', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    procedure W_Later_Clear_2()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Observer.Observe('caller', ViewOf(CallerRef));
        ReadCaller(Observer);
        Ref := CallerRef;
        Observer.Observe('assigned', ViewOf(Ref));
        State(Observer, GlobalFPB, 'builder');
        Observer.Expect('caller', 'error The record is not open.');
        Observer.Expect('number', '0');
        Observer.Expect('filters|text', 'The record is not open.');
        Observer.Expect('filters|code', 'RecordNotOpened');
        Observer.Expect('assigned', 'error The record is not open.');
        Observer.Expect('builder count', '1');
        Observer.Expect('builder view|text', 'The record is not open.');
        Observer.Expect('builder view|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure W_Later_Set7_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildRecRef(GlobalFPB);
        Run(Observer, GlobalFPB, 'Set7', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Verify();
    end;

    [Test]
    procedure W_Later_Set7_2()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Observer.Observe('caller', ViewOf(CallerRef));
        ReadCaller(Observer);
        Ref := CallerRef;
        Observer.Observe('assigned', ViewOf(Ref));
        State(Observer, GlobalFPB, 'builder');
        Observer.Expect('caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('number', '67698');
        Observer.Expect('filters', 'Id: 7');
        Observer.Expect('assigned', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('builder count', '1');
        Observer.Expect('builder view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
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

    [TryFunction]
    local procedure TrySetView(var FPB: FilterPageBuilder; ViewText: Text)
    begin
        FPB.SetView('Rows', ViewText);
    end;

    [TryFunction]
    local procedure TryNumber(var Result: Text)
    begin
        Result := Format(CallerRef.Number());
    end;

    [TryFunction]
    local procedure TryFilters(var Result: Text)
    begin
        Result := CallerRef.GetFilters();
    end;

    local procedure ReadCaller(var Observer: Codeunit "Probe Observer")
    var
        Result: Text;
    begin
        if TryNumber(Result) then
            Observer.Observe('number', Result)
        else
            Observer.ObserveError('number');
        if TryFilters(Result) then
            Observer.Observe('filters', Result)
        else
            Observer.ObserveError('filters');
    end;
}
