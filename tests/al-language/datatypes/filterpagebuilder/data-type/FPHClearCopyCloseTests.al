// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80102 "PAG FPH Cells R"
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
    procedure R_Clear_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        BuildTable(FPB, true);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_ClearFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', false, 'run1');
        Clear(FPB);
        BuildTable(FPB, true);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(2)) out 67698 S(F1) W(F1=1(2))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(2))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_ClearReturnFalse_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        BuildTable(FPB, true);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Set7', false, 'run2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_AssignFresh_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := Copy;
        BuildTable(FPB, true);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_AssignIntoAnswered_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        BuildTable(Copy, true);
        Copy.AddFieldNo('Rows', 1, '2');
        FPB := Copy;
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_AssignSelf_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyAfter_TwoRuns_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Copy := FPB;
        Run(Observer, Copy, 'Set9', true, 'copy1');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        ViewB(Observer, FPB, 'orig2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(9))]');
        Observer.Expect('orig', 'S(F1) W(F1=1(9))');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('orig2', 'S(F1)');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyBefore_TwoRuns_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, Copy, 'Set9', true, 'copy1');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        ViewB(Observer, FPB, 'orig');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(9))]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('orig', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyAfter_MoveChild_TwoRuns_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveChild7', true, 'run1');
        Copy := FPB;
        Run(Observer, Copy, 'Untouched', true, 'copy1');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67699 S(F1) out 67699 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyRunsClose_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, Copy, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyRunsMove_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'MoveChild7', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy', 'S(F1) W(F1=1(7))');
        Observer.Expect('orig', 'S(F1) W(F1=1(7))');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) out 67699 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyBefore_CloseThenOpen_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Open7', true, 'run2');
        ViewB(Observer, FPB, 'orig');
        ViewB(Observer, Copy, 'copy');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('orig', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CloseFalse_Run_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CloseFalse_Reopen_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Open7', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        ViewB(Observer, FPB, 'view3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view3', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_TrueThenRaise_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'RaiseSet9', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(9))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(9))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_KeyIndex2_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'KeyIndex2', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(1..3))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_MoveRowSorted_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveRowSorted', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_MoveChildSorted_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveChildSorted', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) out 67699 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_MoveRowDesc_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'MoveRowDesc', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) ORDER(1) out 67698 S(F1) ORDER(1)]');
        Observer.Expect('view2', 'S(F1) ORDER(1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Clear_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        BuildRecord(FPB);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_ClearFalse_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', false, 'run1');
        Clear(FPB);
        BuildRecord(FPB);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(2)) out 67698 S(F1) W(F1=1(2))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(2))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_ClearReturnFalse_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Clear(FPB);
        BuildRecord(FPB);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Set7', false, 'run2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_AssignFresh_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := Copy;
        BuildRecord(FPB);
        FPB.AddFieldNo('Rows', 1, '2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_AssignIntoAnswered_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        BuildRecord(Copy);
        Copy.AddFieldNo('Rows', 1, '2');
        FPB := Copy;
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_AssignSelf_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB := FPB;
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyAfter_TwoRuns_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Copy := FPB;
        Run(Observer, Copy, 'Set9', true, 'copy1');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        ViewB(Observer, FPB, 'orig2');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(9))]');
        Observer.Expect('orig', 'S(F1) W(F1=1(9))');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('orig2', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyBefore_TwoRuns_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, Copy, 'Set9', true, 'copy1');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        ViewB(Observer, FPB, 'orig');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(9))]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyAfter_MoveChild_TwoRuns_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'MoveChild7', true, 'run1');
        Copy := FPB;
        Run(Observer, Copy, 'Untouched', true, 'copy1');
        Run(Observer, Copy, 'Untouched', true, 'copy2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'true');
        Observer.Expect('copy2 saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyRunsClose_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, Copy, 'copy2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyRunsMove_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'MoveChild7', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, FPB, 'Untouched', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy', 'S(F1) W(F1=1(7))');
        Observer.Expect('orig', 'S(F1) W(F1=1(7))');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CopyBefore_CloseThenOpen_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Open7', true, 'run2');
        ViewB(Observer, FPB, 'orig');
        ViewB(Observer, Copy, 'copy');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('orig', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CloseFalse_Run_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('run3', 'false');
        Observer.Expect('run3 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_CloseFalse_Reopen_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Close', false, 'run1');
        Run(Observer, FPB, 'Open7', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        ViewB(Observer, FPB, 'view3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view3', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_TrueThenRaise_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'RaiseSet9', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(9))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(9))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_KeyIndex2_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'KeyIndex2', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(1..3))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_MoveRowSorted_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'MoveRowSorted', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_MoveChildSorted_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'MoveChildSorted', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_MoveRowDesc_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Run(Observer, FPB, 'MoveRowDesc', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) ORDER(1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) ORDER(1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_RaiseInsertStatement()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.DeleteAll();
        Commit();
        BuildTable(FPB, true);
        Mode := 'RaiseInsert';
        asserterror FPB.RunModal();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('error', 'boom');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_RaiseInsertResult()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.DeleteAll();
        Commit();
        BuildTable(FPB, true);
        Mode := 'RaiseInsert';
        Observer.Observe('result', Format(FPB.RunModal(), 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('result', 'false');
        Observer.Expect('error', 'boom');
        Observer.Expect('code', 'Dialog');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_RaiseInsertIf()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.DeleteAll();
        BuildTable(FPB, true);
        Mode := 'RaiseInsert';
        if FPB.RunModal() then
            Observer.Observe('result', 'true')
        else
            Observer.Observe('result', 'false');
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('count', Format(Row.Count()));
        Observer.Expect('result', 'false');
        Observer.Expect('error', 'boom');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Closed_AddFieldNo()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        asserterror
        begin
            FPB.AddFieldNo('Rows', 1, '2');
            Error('no error');
        end;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('error', 'The record is not open.');
        Observer.Expect('code', 'RecordNotOpened');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Closed_AddFieldNoNoFilter()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        asserterror
        begin
            FPB.AddFieldNo('Rows', 1);
            Error('no error');
        end;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('error', 'no error');
        Observer.Expect('code', 'Dialog');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Closed_AddField()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        asserterror
        begin
            FPB.AddField('Rows', Row.Id, '2');
            Error('no error');
        end;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('error', 'The record is not open.');
        Observer.Expect('code', 'RecordNotOpened');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Closed_SetView()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        asserterror
        begin
            FPB.SetView('Rows', Row.GetView(false));
            Error('no error');
        end;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('error', 'The record is not open.');
        Observer.Expect('code', 'RecordNotOpened');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Closed_AddTable()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        BuildTable(FPB, true);
        Run(Observer, FPB, 'Close', true, 'run1');
        asserterror
        begin
            FPB.AddTable('Rows', Database::"W3 Row");
            Error('no error');
        end;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('error', 'A table that has the name Rows already exists with a different ID.');
        Observer.Expect('code', 'Argument');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Record_SortedAtAdd()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetCurrentKey(Name);
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F2,F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Record_SortedAtAdd_SetView()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetCurrentKey(Name);
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
        FPB.SetView('Rows', 'SORTING(Field1) WHERE(Field1=1(9))');
        ViewB(Observer, FPB, 'between');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('between', 'S(F1) W(F1=1(9))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Record_SortedAtAdd_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetCurrentKey(Name);
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'MoveChildSorted', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67699 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F3,F1) W(F1=1(1..3)) out 67699 S(F3,F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Record_DescAtAdd()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.Ascending(false);
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        FPB.SetView('Rows', 'SORTING(Field1) ORDER(Ascending) WHERE(Field1=1(9))');
        ViewB(Observer, FPB, 'between');
        Run(Observer, FPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) ORDER(1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) ORDER(1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(1..3))]');
        Observer.Expect('between', 'S(F1) W(F1=1(9))');
        Observer.Expect('run3', 'true');
        Observer.Expect('run3 saw', '[in 67698 S(F1) ORDER(1) W(F1=1(1..3)) out 67698 S(F1) ORDER(1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_Record_Group2AtAdd()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Id, '1..3');
        Row.FilterGroup(2);
        Row.SetFilter(Name, 'g');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, FPB, 'view1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F2=1(g)) group2 Name: g out 67698 S(F1) W(F1=1(7)) group2 Name: g]');
        Observer.Expect('view1', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F2=1(g)) group2 Name: g out 67698 S(F1) W(F2=1(g)) group2 Name: g]');
        Observer.Expect('view2', 'S(F1) W(F2=1(g))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_RecRef_Group2AtRun()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Run(Observer, FPB, 'Set7', true, 'run1');
        CallerRef.FilterGroup(2);
        CallerRef.Field(2).SetFilter('g');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Observe('group', Format(CallerRef.FilterGroup()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) group2 Id: 1..3 out 67698 S(F1) W(F1=1(7)) group2 Id: 1..3]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Expect('group', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure R_RecRef_SortedAtAdd()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        CallerRef.Open(Database::"W3 Row");
        CallerRef.CurrentKeyIndex(2);
        CallerRef.Field(1).SetFilter('1..3');
        FPB.AddRecordRef('Rows', CallerRef);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Set7', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F2,F1) W(F1=1(1..3)) out 67698 S(F2,F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F2,F1) W(F1=1(1..3))');
        Observer.Verify();
    end;
}
