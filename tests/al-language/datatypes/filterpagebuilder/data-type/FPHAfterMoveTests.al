// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), tables 67698 "W3 Row", 67699 "W3 Child", "FPH B *"
// Probe (al-runner issue 11504): what FilterPageBuilder keeps after a [FilterPageHandler] moved or closed its RecordRef, and what a later RunModal starts with.
//   Views are shortened: "VERSION(1) " removed, SORTING = S, WHERE = W, Field = F. A handler log reads [in <table> <view> out <table> <view>].
// BC versions: 27, 28, 29

codeunit 80098 "PAG FPH Cells A"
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
        Fewer: Record "FPH B Fewer";
        More: Record "FPH B More";
        Same: Record "FPH B Same";
    begin
        HandlerLog += '[in ' + ViewOf(RecRef);
        case Mode of
            'Fewer':
                begin
                    Fewer.SetFilter(Id, '7');
                    RecRef.GetTable(Fewer);
                end;
            'More':
                begin
                    More.SetFilter(Id, '7');
                    RecRef.GetTable(More);
                end;
            'Same':
                begin
                    Same.SetFilter(Code1, 'K7');
                    RecRef.GetTable(Same);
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
    procedure A_Fewer_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldOfA2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldOfA2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldOfA2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddField('Rows', Row.Name, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldOfA4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldOfA4(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call|text', 'The supplied field number ''4'' cannot be found in the ''FPH B Fewer'' table.');
        Observer.Expect('call|code', 'FieldNotFound');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldOfA4(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddField('Rows', Row.Flag, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldOfA2NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldOfA2NoFilter(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldOfA2NoFilter(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddField('Rows', Row.Name);
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldOfB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldOfB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldOfB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddField('Rows', RowB.Name, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldRefOfA2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldRefOfA2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldRefOfA2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
        BRef: RecordRef;
        BFld: FieldRef;
    begin
        BRef.Open(Database::"W3 Row");
        BFld := BRef.Field(2);
        FPB.AddField('Rows', BFld, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldRefOfB2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldRefOfB2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldRefOfB2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
        BRef: RecordRef;
        BFld: FieldRef;
    begin
        BRef.Open(Database::"FPH B Fewer");
        BFld := BRef.Field(2);
        FPB.AddField('Rows', BFld, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldNo2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldNo2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldNo2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddFieldNo('Rows', 2, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldNo4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldNo4(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call|text', 'The supplied field number ''4'' cannot be found in the ''FPH B Fewer'' table.');
        Observer.Expect('call|code', 'FieldNotFound');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldNo4(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddFieldNo('Rows', 4, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddFieldNo5()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddFieldNo5(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('call|text', 'The supplied field number ''5'' cannot be found in the ''FPH B Fewer'' table.');
        Observer.Expect('call|code', 'FieldNotFound');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddFieldNo5(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        FPB.AddFieldNo('Rows', 5, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_SetViewOfA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_SetViewOfA(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1)');
        Observer.Expect('names', 'S(Id)');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_SetViewOfA(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        Row.SetFilter(Flag, 'true');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_SetViewOfB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_SetViewOfB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_SetViewOfB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        RowB.SetFilter(Name, '5');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', RowB.GetView(false)), 0, 9));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddTableA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddTableA(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('AddTable', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddTableA(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"W3 Row"));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Fewer_AddTableB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Fewer', true, 'run1');
        ClearLastError();
        if Call_Fewer_AddTableB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(7))]');
        Observer.Expect('AddTable', 'Rows');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80087 S(F1) W(F1=1(1..3)) out 80087 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Fewer_AddTableB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Fewer";
    begin
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"FPH B Fewer"));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldOfA2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldOfA2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldOfA2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddField('Rows', Row.Name, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldOfA4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldOfA4(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F4=1(1))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Flag=FILTER(true))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldOfA4(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddField('Rows', Row.Flag, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldOfA2NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldOfA2NoFilter(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldOfA2NoFilter(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddField('Rows', Row.Name);
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldOfB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldOfB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F5=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Extra=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldOfB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddField('Rows', RowB.Extra, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldRefOfA2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldRefOfA2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldRefOfA2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
        BRef: RecordRef;
        BFld: FieldRef;
    begin
        BRef.Open(Database::"W3 Row");
        BFld := BRef.Field(2);
        FPB.AddField('Rows', BFld, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldRefOfB2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldRefOfB2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldRefOfB2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
        BRef: RecordRef;
        BFld: FieldRef;
    begin
        BRef.Open(Database::"FPH B More");
        BFld := BRef.Field(2);
        FPB.AddField('Rows', BFld, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldNo2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldNo2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F2=1(5))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Name=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldNo2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddFieldNo('Rows', 2, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldNo4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldNo4(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F4=1(1))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Flag=FILTER(true))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldNo4(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddFieldNo('Rows', 4, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddFieldNo5()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddFieldNo5(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7),F5=1(1))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7),Extra=FILTER(1))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddFieldNo5(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        FPB.AddFieldNo('Rows', 5, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_SetViewOfA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_SetViewOfA(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F4=1(1))');
        Observer.Expect('names', 'S(Id) W(Flag=FILTER(true))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_SetViewOfA(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        Row.SetFilter(Flag, 'true');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_SetViewOfB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_SetViewOfB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F5=1(5))');
        Observer.Expect('names', 'S(Id) W(Extra=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_SetViewOfB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        RowB.SetFilter(Extra, '5');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', RowB.GetView(false)), 0, 9));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddTableA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddTableA(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('AddTable', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddTableA(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"W3 Row"));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_More_AddTableB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'More', true, 'run1');
        ClearLastError();
        if Call_More_AddTableB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(7))]');
        Observer.Expect('AddTable', 'Rows');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(7))');
        Observer.Expect('names', 'S(Id) W(Id=FILTER(7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80088 S(F1) W(F1=1(1..3)) out 80088 S(F1) W(F1=1(1..3))]');
        Observer.Expect('view2', 'S(F1) W(F1=1(1..3))');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_More_AddTableB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B More";
    begin
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"FPH B More"));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_NoCall()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('view', 'S(F1) W(F1=1(K7))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldOfA2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldOfA2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F2=1(5))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Qty=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldOfA2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddField('Rows', Row.Name, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldOfA4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldOfA4(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F4=1(1))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Txt=FILTER(1))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldOfA4(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddField('Rows', Row.Flag, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldOfA2NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldOfA2NoFilter(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldOfA2NoFilter(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddField('Rows', Row.Name);
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldOfB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldOfB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F3=1(2025-01-15))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Dt=FILTER(2025-01-15))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldOfB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddField('Rows', RowB.Dt, '01/15/25');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldRefOfA2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldRefOfA2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F2=1(5))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Qty=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldRefOfA2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
        BRef: RecordRef;
        BFld: FieldRef;
    begin
        BRef.Open(Database::"W3 Row");
        BFld := BRef.Field(2);
        FPB.AddField('Rows', BFld, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldRefOfB2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldRefOfB2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F2=1(5))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Qty=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldRefOfB2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
        BRef: RecordRef;
        BFld: FieldRef;
    begin
        BRef.Open(Database::"FPH B Same");
        BFld := BRef.Field(2);
        FPB.AddField('Rows', BFld, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldNo2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldNo2(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F2=1(5))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Qty=FILTER(5))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldNo2(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddFieldNo('Rows', 2, '5');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldNo4()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldNo4(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7),F4=1(1))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7),Txt=FILTER(1))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldNo4(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddFieldNo('Rows', 4, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddFieldNo5()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddFieldNo5(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('call|text', 'The supplied field number ''5'' cannot be found in the ''FPH B Same'' table.');
        Observer.Expect('call|code', 'FieldNotFound');
        Observer.Expect('view', 'S(F1) W(F1=1(K7))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddFieldNo5(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        FPB.AddFieldNo('Rows', 5, '1');
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_SetViewOfA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_SetViewOfA(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F4=1(1))');
        Observer.Expect('names', 'S(Code1) W(Txt=FILTER(1))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_SetViewOfA(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        Row.SetFilter(Flag, 'true');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', Row.GetView(false)), 0, 9));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_SetViewOfB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_SetViewOfB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('SetView', 'true');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F3=1(2025-01-15))');
        Observer.Expect('names', 'S(Code1) W(Dt=FILTER(2025-01-15))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_SetViewOfB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        RowB.SetFilter(Dt, '01/15/25');
        Observer.Observe('SetView', Format(FPB.SetView('Rows', RowB.GetView(false)), 0, 9));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddTableA()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddTableA(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('AddTable', '');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddTableA(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"W3 Row"));
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure A_Same_AddTableB()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W3 Row";
        FPB: FilterPageBuilder;
    begin
        Row.SetFilter(Id, '1..3');
        FPB.AddRecord('Rows', Row);
        FPB.AddFieldNo('Rows', 1);
        Run(Observer, FPB, 'Same', true, 'run1');
        ClearLastError();
        if Call_Same_AddTableB(Observer, FPB) then
            Observer.Observe('call', 'ok')
        else
            Observer.ObserveError('call');
        ViewB(Observer, FPB, 'view');
        ViewNames(Observer, FPB, 'names');
        Observer.Observe('Count', Format(FPB.Count()));
        Run(Observer, FPB, 'Untouched', true, 'run2');
        ViewB(Observer, FPB, 'view2');
        Observer.Expect('run1', 'true');
        Observer.Expect('run1 saw', '[in 67698 S(F1) W(F1=1(1..3)) out 80090 S(F1) W(F1=1(K7))]');
        Observer.Expect('AddTable', 'Rows');
        Observer.Expect('call', 'ok');
        Observer.Expect('view', 'S(F1) W(F1=1(K7))');
        Observer.Expect('names', 'S(Code1) W(Code1=FILTER(K7))');
        Observer.Expect('Count', '1');
        Observer.Expect('run2', 'true');
        Observer.Expect('run2 saw', '[in 80090 S(F1) out 80090 S(F1)]');
        Observer.Expect('view2', 'S(F1)');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Call_Same_AddTableB(var Observer: Codeunit "Probe Observer"; var FPB: FilterPageBuilder)
    var
        Row: Record "W3 Row";
        RowB: Record "FPH B Same";
    begin
        Observer.Observe('AddTable', FPB.AddTable('Rows', Database::"FPH B Same"));
    end;
}
