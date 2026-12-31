// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what a FilterPageBuilder held by a codeunit, page, page extension, table, table extension or report keeps after a self-assignment or a run, and the view text of Boolean filters.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80106 "PAG FPH Cells U"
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
    procedure U_ClearAll_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildTable(GlobalFPB, true);
        Run(Observer, GlobalFPB, 'Set7', true, 'run1');
        ClearAll();
        BuildTable(GlobalFPB, true);
        State(Observer, GlobalFPB, 'after');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run2');
        State(Observer, GlobalFPB, 'after2');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1) W(F1=1(1..3))');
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
    procedure U_Clear_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Clear(GlobalFPB);
        BuildTable(GlobalFPB, true);
        Run(Observer, GlobalFPB, 'Set7', true, 'run1');
        Clear(GlobalFPB);
        BuildTable(GlobalFPB, true);
        State(Observer, GlobalFPB, 'after');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run2');
        State(Observer, GlobalFPB, 'after2');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1) W(F1=1(1..3))');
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
    procedure U_ClearAllUnanswered_Global()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        ClearAll();
        BuildTable(GlobalFPB, true);
        Run(Observer, GlobalFPB, 'Set7', false, 'run1');
        ClearAll();
        BuildTable(GlobalFPB, true);
        State(Observer, GlobalFPB, 'after');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run2');
        State(Observer, GlobalFPB, 'after2');
        Run(Observer, GlobalFPB, 'Untouched', true, 'run3');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('after count', '1');
        Observer.Expect('after view', 'S(F1) W(F1=1(1..3))');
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
    procedure U_HolderCodeunit_RunTwice()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "FPH U Holder";
    begin
        Start();
        Holder.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Holder.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Holder.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view4', Short(Holder.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view4', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderCodeunit_ClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "FPH U Holder";
    begin
        Start();
        Holder.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Holder.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Holder.ClearMine();
        Holder.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Holder.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Holder.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view6', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderCodeunit_ClearVar()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "FPH U Holder";
    begin
        Start();
        Holder.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Holder.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Clear(Holder);
        Holder.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Holder.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Holder.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view6', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderPage_RunTwice()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "FPH U Page";
    begin
        Start();
        Pg.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view4', Short(Pg.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view4', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderPage_ExtFresh()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "FPH U Page";
    begin
        Start();
        Pg.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Pg.ExtFresh();
        Pg.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Pg.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view6', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderPage_ExtClear()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "FPH U Page";
    begin
        Start();
        Pg.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Pg.ExtClear();
        Pg.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Pg.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view6', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderPage_ExtSelf()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "FPH U Page";
    begin
        Start();
        Pg.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Pg.ExtSelf();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderPage_ClearVar()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "FPH U Page";
    begin
        Start();
        Pg.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Clear(Pg);
        Pg.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Pg.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Pg.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view6', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderTable_RunTwice()
    var
        Observer: Codeunit "Probe Observer";
        Tab: Record "FPH U Table";
    begin
        Start();
        Tab.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view4', Short(Tab.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view4', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderTable_ExtFresh()
    var
        Observer: Codeunit "Probe Observer";
        Tab: Record "FPH U Table";
    begin
        Start();
        Tab.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Tab.ExtFresh();
        Tab.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Tab.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view6', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderTable_ExtClear()
    var
        Observer: Codeunit "Probe Observer";
        Tab: Record "FPH U Table";
    begin
        Start();
        Tab.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Tab.ExtClear();
        Tab.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Tab.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view6', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderTable_ExtSelf()
    var
        Observer: Codeunit "Probe Observer";
        Tab: Record "FPH U Table";
    begin
        Start();
        Tab.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Tab.ExtSelf();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderTable_ClearVar()
    var
        Observer: Codeunit "Probe Observer";
        Tab: Record "FPH U Table";
    begin
        Start();
        Tab.Make();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Clear(Tab);
        Tab.Make();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Tab.RunIt(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Observe('view6', Short(Tab.ViewIt()));
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view6', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure U_HolderExt_OtherExtFresh()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "FPH U Page";
    begin
        Start();
        Pg.ExtMake();
        Prepare('Set7', true);
        Observer.Observe('run1', Format(Pg.ExtRun(), 0, 9));
        Observer.Observe('run1 saw', HandlerLog);
        Pg.OtherExtFresh();
        Pg.ExtMake();
        Prepare('Untouched', true);
        Observer.Observe('run2', Format(Pg.ExtRun(), 0, 9));
        Observer.Observe('run2 saw', HandlerLog);
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Record_Range()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '0..1');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('filter', Row.GetFilter(Flag));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true))');
        Observer.Expect('filter', 'No..Yes');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_RecRef_Range()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::"W3 Row");
        Ref.Field(4).SetFilter('0..1');
        Observer.Observe('view', Ref.GetView(false));
        Observer.Observe('names', Ref.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Builder_Range()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '0..1');
        FPB.AddRecord('Rows', Row);
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Expect('view', 'S(F1) W(F4=1(0..1))');
        Observer.Expect('names', 'S(Id) W(Flag=FILTER(false..true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Record_Or()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '1|0');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('filter', Row.GetFilter(Flag));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1|0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false))');
        Observer.Expect('filter', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_RecRef_Or()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::"W3 Row");
        Ref.Field(4).SetFilter('1|0');
        Observer.Observe('view', Ref.GetView(false));
        Observer.Observe('names', Ref.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1|0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Builder_Or()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '1|0');
        FPB.AddRecord('Rows', Row);
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Expect('view', 'S(F1) W(F4=1(1|0))');
        Observer.Expect('names', 'S(Id) W(Flag=FILTER(true|false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Record_RangeText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, 'No..Yes');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('filter', Row.GetFilter(Flag));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true))');
        Observer.Expect('filter', 'No..Yes');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_RecRef_RangeText()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::"W3 Row");
        Ref.Field(4).SetFilter('No..Yes');
        Observer.Observe('view', Ref.GetView(false));
        Observer.Observe('names', Ref.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Builder_RangeText()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, 'No..Yes');
        FPB.AddRecord('Rows', Row);
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Expect('view', 'S(F1) W(F4=1(0..1))');
        Observer.Expect('names', 'S(Id) W(Flag=FILTER(false..true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Record_OrText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, 'Yes|No');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Observe('filter', Row.GetFilter(Flag));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1|0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false))');
        Observer.Expect('filter', 'Yes|No');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_RecRef_OrText()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::"W3 Row");
        Ref.Field(4).SetFilter('Yes|No');
        Observer.Observe('view', Ref.GetView(false));
        Observer.Observe('names', Ref.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1|0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Builder_OrText()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, 'Yes|No');
        FPB.AddRecord('Rows', Row);
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Expect('view', 'S(F1) W(F4=1(1|0))');
        Observer.Expect('names', 'S(Id) W(Flag=FILTER(true|false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_1()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '>0');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(>0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '<1');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(<1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_3()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '<=1');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(<=1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<=true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '>=0');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(>=0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>=false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_5()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '0..');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0..))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_6()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '..1');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(..true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_7()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '<>1&<>0');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(<>1&<>0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(<>true&<>false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_8()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '1|0..1');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1|0..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true|false..true))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_Form_9()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '>No');
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(>0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(>false))');
        Observer.Verify();
    end;

    [Test]
    procedure U_Bool_SetRange_FalseTrue()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetRange(Flag, false, true);
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0..1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false..true))');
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
}
