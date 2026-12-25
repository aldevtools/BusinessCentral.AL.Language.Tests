// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80097 "PAG FPH Cells X"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Text;
        Answer: Boolean;
        HandlerLog: Text;

    [FilterPageHandler]
    procedure StepHandler(var RecRef: RecordRef): Boolean
    var
        IntKey: Record "FPH B IntKey";
        CodeId: Record "FPH B CodeId";
    begin
        HandlerLog += '[in ' + ViewOf(RecRef);
        case Mode of
            'IntKey':
                begin
                    IntKey.SetFilter(Number, '7');
                    RecRef.GetTable(IntKey);
                end;
            'CodeId':
                begin
                    CodeId.SetFilter(Id, 'K7');
                    RecRef.GetTable(CodeId);
                end;
            'Raise':
                begin
                    RecRef.Field(1).SetFilter('7');
                    Error('boom');
                end;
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

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_IntKey_Restart()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'IntKey', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80098 S(F1) W(F1=1(7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80098 S(F1) out 80098 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_CodeId_Restart()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'CodeId', true, 'run1');
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80099 S(F1) W(F1=1(K7))]');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80099 S(F1) W(F1=1(1..3)) out 80099 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_Direct_Result()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
        Result: Boolean;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Mode := 'Raise';
        Answer := true;
        ClearLastError();
        Result := FPB.RunModal();
        Observer.Observe('result', Format(Result, 0, 9));
        Observer.Observe('last error', GetLastErrorText());
        ViewB(Observer, FPB, 'view');
        Observer.Expect('result', 'false');
        Observer.Expect('last error', 'boom');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure H_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Mode := 'Raise';
        Answer := true;
        ClearLastError();
        asserterror FPB.RunModal();
        Observer.Observe('last error', GetLastErrorText());
        ViewB(Observer, FPB, 'view');
        Observer.Expect('last error', 'boom');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Verify();
    end;
}
