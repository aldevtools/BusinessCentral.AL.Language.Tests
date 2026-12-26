// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80100 "PAG FPH Cells FGH"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Text;
        Answer: Boolean;
        HandlerLog: Text;
        CallerRef: RecordRef;
        GFPB: FilterPageBuilder;

    [FilterPageHandler]
    procedure StepHandler(var RecRef: RecordRef): Boolean
    var
        Row: Record "W3 Row";
        Child: Record "W3 Child";
        Base: Text;
    begin
        HandlerLog += '[in ' + ViewOf(RecRef);
        Base := Mode.Replace('Raise', '');
        case Base of
            'Set7':
                RecRef.Field(1).SetFilter('7');
            'Move7':
                begin
                    Row.SetFilter(Id, '7');
                    RecRef.GetTable(Row);
                end;
            'MoveChild':
                begin
                    Child.SetFilter(Id, '7');
                    RecRef.GetTable(Child);
                end;
            'Close':
                RecRef.Close();
        end;
        HandlerLog += ' out ' + ViewOf(RecRef) + ']';
        if Mode.StartsWith('Raise') then
            Error('boom');
        exit(Answer);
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

    local procedure Build(var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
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

    local procedure BuildRecRef(var FPB: FilterPageBuilder)
    begin
        Clear(CallerRef);
        CallerRef.Open(Database::"W3 Row");
        CallerRef.Field(1).SetFilter('1..3');
        FPB.AddRecordRef('Rows', CallerRef);
        FPB.AddFieldNo('Rows', 1);
    end;

    local procedure ReadCopy(var Observer: Codeunit "Probe Observer"; FPB: FilterPageBuilder)
    begin
        ViewB(Observer, FPB, 'copy view');
        Run(Observer, FPB, 'Untouched', true, 'copy run');
        ViewB(Observer, FPB, 'copy view after run');
    end;

    local procedure RunInCopy(var Observer: Codeunit "Probe Observer"; FPB: FilterPageBuilder; NewMode: Text)
    begin
        Run(Observer, FPB, NewMode, true, 'run1');
        ViewB(Observer, FPB, 'copy view');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_AssignBefore_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Copy := FPB;
        Run(Observer, FPB, 'Move7', true, 'run1');
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_AssignAfter_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'Move7', true, 'run1');
        Copy := FPB;
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_ByValue_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'Move7', true, 'run1');
        ReadCopy(Observer, FPB);
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('view', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_ByValueRuns_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        RunInCopy(Observer, FPB, 'Move7');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_Holder_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Holder: Codeunit "PAG FPH Holder";
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Holder.Keep(FPB);
        Run(Observer, FPB, 'Move7', true, 'run1');
        Holder.Give(Copy);
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_AssignBefore_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Copy := FPB;
        Run(Observer, FPB, 'MoveChild', true, 'run1');
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_AssignAfter_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'MoveChild', true, 'run1');
        Copy := FPB;
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_ByValue_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'MoveChild', true, 'run1');
        ReadCopy(Observer, FPB);
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('view', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_ByValueRuns_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        RunInCopy(Observer, FPB, 'MoveChild');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_Holder_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Holder: Codeunit "PAG FPH Holder";
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Holder.Keep(FPB);
        Run(Observer, FPB, 'MoveChild', true, 'run1');
        Holder.Give(Copy);
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(7))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(7))');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_AssignBefore_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Copy := FPB;
        Run(Observer, FPB, 'Close', true, 'run1');
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_AssignAfter_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'Close', true, 'run1');
        Copy := FPB;
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy view|text', 'The record is not open.');
        Observer.Expect('copy view|code', 'RecordNotOpened');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('copy view after run|text', 'The record is not open.');
        Observer.Expect('copy view after run|code', 'RecordNotOpened');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_ByValue_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'Close', true, 'run1');
        ReadCopy(Observer, FPB);
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy view|text', 'The record is not open.');
        Observer.Expect('copy view|code', 'RecordNotOpened');
        Observer.Expect('copy run', 'false');
        Observer.Expect('copy run saw', '');
        Observer.Expect('copy view after run|text', 'The record is not open.');
        Observer.Expect('copy view after run|code', 'RecordNotOpened');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_ByValueRuns_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        RunInCopy(Observer, FPB, 'Close');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy view|text', 'The record is not open.');
        Observer.Expect('copy view|code', 'RecordNotOpened');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure F_Holder_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
        Holder: Codeunit "PAG FPH Holder";
        Copy: FilterPageBuilder;
    begin
        Build(FPB);
        Holder.Keep(FPB);
        Run(Observer, FPB, 'Close', true, 'run1');
        Holder.Give(Copy);
        ViewB(Observer, Copy, 'copy view');
        Run(Observer, Copy, 'Untouched', true, 'copy run');
        ViewB(Observer, Copy, 'copy view after run');
        ViewB(Observer, FPB, 'view');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('copy view', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('copy run', 'true');
        Observer.Expect('copy run saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('copy view after run', 'S(F1) W(F1=1(1..3))');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_MoveChild_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(GFPB);
        Build(GFPB);
        Run(Observer, GFPB, 'MoveChild', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_MoveChild_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViewB(Observer, GFPB, 'view');
        Run(Observer, GFPB, 'Untouched', true, 'run2');
        ViewB(Observer, GFPB, 'view2');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_Close_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(GFPB);
        Build(GFPB);
        Run(Observer, GFPB, 'Close', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Verify();
    end;

    [Test]
    procedure G_Close_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViewB(Observer, GFPB, 'view');
        Run(Observer, GFPB, 'Untouched', true, 'run2');
        ViewB(Observer, GFPB, 'view2');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'false');
        Observer.Expect('run2 saw', '');
        Observer.Expect('view2|text', 'The record is not open.');
        Observer.Expect('view2|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_Move7False_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(GFPB);
        Build(GFPB);
        Run(Observer, GFPB, 'Move7', false, 'run1');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_Move7False_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViewB(Observer, GFPB, 'view');
        Run(Observer, GFPB, 'Untouched', true, 'run2');
        ViewB(Observer, GFPB, 'view2');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_Move7_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(GFPB);
        Build(GFPB);
        Run(Observer, GFPB, 'Move7', true, 'run1');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure G_Move7_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ViewB(Observer, GFPB, 'view');
        Run(Observer, GFPB, 'Untouched', true, 'run2');
        ViewB(Observer, GFPB, 'view2');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Table_Set7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildTable(FPB);
        Run(Observer, FPB, 'RaiseSet7', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Table_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildTable(FPB);
        Run(Observer, FPB, 'RaiseMove7', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Table_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildTable(FPB);
        Run(Observer, FPB, 'RaiseMoveChild', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Table_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildTable(FPB);
        Run(Observer, FPB, 'RaiseClose', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('view2|text', 'The record is not open.');
        Observer.Expect('view2|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Record_Set7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'RaiseSet7', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Record_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'RaiseMove7', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Record_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'RaiseMoveChild', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Record_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        Build(FPB);
        Run(Observer, FPB, 'RaiseClose', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('view2|text', 'The record is not open.');
        Observer.Expect('view2|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_RecRef_Set7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildRecRef(FPB);
        Run(Observer, FPB, 'RaiseSet7', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Observer.Observe('caller', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_RecRef_Move7()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildRecRef(FPB);
        Run(Observer, FPB, 'RaiseMove7', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Observer.Observe('caller', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller', '67698 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67698 S(F1) W(F1=1(7)) out 67698 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_RecRef_MoveChild()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildRecRef(FPB);
        Run(Observer, FPB, 'RaiseMoveChild', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Observer.Observe('caller', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('caller', '67699 S(F1) W(F1=1(7))');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 67699 S(F1) W(F1=1(7)) out 67699 S(F1) W(F1=1(7))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_RecRef_Close()
    var
        Observer: Codeunit "Probe Observer";
        FPB: FilterPageBuilder;
    begin
        BuildRecRef(FPB);
        Run(Observer, FPB, 'RaiseClose', true, 'run1');
        ViewB(Observer, FPB, 'view');
        Observer.Observe('caller', ViewOf(CallerRef));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'false');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out error The record is not open.]');
        Observer.Expect('view|text', 'The record is not open.');
        Observer.Expect('view|code', 'RecordNotOpened');
        Observer.Expect('caller', 'error The record is not open.');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in error The record is not open. out error The record is not open.]');
        Observer.Expect('view2|text', 'The record is not open.');
        Observer.Expect('view2|code', 'RecordNotOpened');
        Observer.Verify();
    end;
}
