// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80103 "PAG FPH Cells V"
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
    procedure V_CopyRunsClear_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        Copy := FPB;
        Run(Observer, Copy, 'Clear', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, Copy, 'copy2');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_CopyRunsClear_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Clear', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, Copy, 'copy2');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_CopyRunsClose_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Close', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Refs(Observer, 'refs');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, Copy, 'copy2');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_CopyRunsClear_RecRef()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Start();
        BuildRecRef(FPB);
        Copy := FPB;
        Run(Observer, Copy, 'Clear', true, 'copy1');
        ViewB(Observer, Copy, 'copy');
        ViewB(Observer, FPB, 'orig');
        Refs(Observer, 'refs');
        Run(Observer, FPB, 'Set7', true, 'run1');
        ViewB(Observer, Copy, 'copy2');
        Run(Observer, Copy, 'Untouched', true, 'copy3');
        Observer.Expect('copy1', 'true');
        Observer.Expect('copy1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('orig', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('refs caller', '67698 S(F1) W(F1=1(1..3))');
        Observer.Expect('refs global', 'error The record is not open.');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy2', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy3', 'true');
        Observer.Expect('copy3 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_ByValueRunTwice_Table()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildTable(FPB, true);
        RunByValue(Observer, FPB, 'Set7', 'run1');
        RunByValue(Observer, FPB, 'Untouched', 'run2');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) out 67698 S(F1)]');
        Observer.Expect('view', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_ByValueRunTwice_Record()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Start();
        BuildRecord(FPB);
        RunByValue(Observer, FPB, 'Set7', 'run1');
        RunByValue(Observer, FPB, 'Untouched', 'run2');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_Record_true()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetRange(Flag, true);
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_RecRef_true()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::"W3 Row");
        Ref.Field(4).SetRange(true);
        Observer.Observe('view', Ref.GetView(false));
        Observer.Observe('names', Ref.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_Builder_true()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetRange(Flag, true);
        FPB.AddRecord('Rows', Row);
        ViewB(Observer, FPB, 'view');
        Observer.Expect('view', 'S(F1) W(F4=1(1))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_Record_false()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetRange(Flag, false);
        Observer.Observe('view', Row.GetView(false));
        Observer.Observe('names', Row.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_RecRef_false()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Start();
        Ref.Open(Database::"W3 Row");
        Ref.Field(4).SetRange(false);
        Observer.Observe('view', Ref.GetView(false));
        Observer.Observe('names', Ref.GetView(true));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0))');
        Observer.Expect('names', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(false))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_Builder_false()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetRange(Flag, false);
        FPB.AddRecord('Rows', Row);
        ViewB(Observer, FPB, 'view');
        Observer.Expect('view', 'S(F1) W(F4=1(0))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure V_Bool_RecordNot()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
    begin
        Start();
        Row.SetFilter(Flag, '<>%1', true);
        Observer.Observe('view', Row.GetView(false));
        Observer.Expect('view', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(<>1))');
        Observer.Verify();
    end;
    local procedure RunByValue(var Observer: Codeunit "Probe Observer"; FPB: FilterPageBuilder; NewMode: Text; ObservedName: Text)
    begin
        Run(Observer, FPB, NewMode, true, ObservedName);
    end;
}
