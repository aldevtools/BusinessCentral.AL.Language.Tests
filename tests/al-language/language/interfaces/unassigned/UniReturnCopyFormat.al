// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures: UniFixtures.al, "LT UNI Uses" in UniUses.al, "Probe Observer"
// Claims: a procedure that returns no interface raises nothing until the caller reads the result. CopyArray over
// interface arrays copies element by element and stops at the first unfilled one. An assigned interface, a codeunit
// variable and a Variant that holds one of them format as the codeunit id.

codeunit 81717 "LT UNI Return Tests"
{
    Subtype = Test;

    var
        Uses: Codeunit "LT UNI Uses";

    [Test]
    procedure Interface_MissingReturnValue_ThrowsOnlyWhenTheResultIsRead()
    var
        Observer: Codeunit "Probe Observer";
        B: Codeunit "LT UNI B";
        Other: Codeunit "LT UNI Other";
        T: Interface "LT UNI IShape";
        V: Variant;
        L: List of [Interface "LT UNI IShape"];
        D: Dictionary of [Text, Interface "LT UNI IShape"];
        Txt: Text;
        Ran: Boolean;
        Found: Boolean;
    begin
        T := B;
        asserterror T := NoShape();
        Observer.ObserveError('assignAssigned');
        asserterror T := NoShapeNamed();
        Observer.ObserveError('named');
        asserterror T := NoShapeBareExit();
        Observer.ObserveError('bareExit');
        asserterror T := PassOn();
        Observer.ObserveError('passOn');
        asserterror T := Other.NoReturn();
        Observer.ObserveError('otherCodeunit');
        Observer.Observe('target', Uses.Who(T));
        asserterror Txt := Format(NoShape(), 10);
        Observer.ObserveError('format10');
        asserterror Txt := StrSubstNo('%1', NoShape());
        Observer.ObserveError('strSubstNo');
        V := 42;
        asserterror V := NoShape();
        Observer.ObserveError('toVariant');
        Observer.Observe('toVariant.isInteger', Format(V.IsInteger(), 0, 9));
        asserterror Uses.Sink(NoShape());
        Observer.ObserveError('byValue');
        asserterror L.Add(NoShape());
        Observer.ObserveError('listAdd');
        Observer.Observe('listAdd.count', Format(L.Count()));
        asserterror D.Add('a', NoShape());
        Observer.ObserveError('dictAdd');
        Observer.Observe('dictAdd.count', Format(D.Count()));
        asserterror Txt := NoShape().Name();
        Observer.ObserveError('call');
        Found := NoShape() is "LT UNI IOther";
        Observer.Observe('is', Format(Found, 0, 9));
        asserterror AsOther();
        Observer.ObserveError('as');
        NoShapeRan(Ran);
        Observer.Observe('discarded.ran', Format(Ran, 0, 9));
        Other.NoReturn();

        ExpectNI(Observer, 'assignAssigned');
        ExpectNI(Observer, 'named');
        ExpectNI(Observer, 'bareExit');
        ExpectNI(Observer, 'passOn');
        ExpectNI(Observer, 'otherCodeunit');
        Observer.Expect('target', 'b');
        ExpectNI(Observer, 'format10');
        ExpectNI(Observer, 'strSubstNo');
        ExpectNI(Observer, 'toVariant');
        Observer.Expect('toVariant.isInteger', 'false');
        ExpectNI(Observer, 'byValue');
        ExpectNI(Observer, 'listAdd');
        Observer.Expect('listAdd.count', '0');
        ExpectNI(Observer, 'dictAdd');
        Observer.Expect('dictAdd.count', '0');
        ExpectNI(Observer, 'call');
        Observer.Expect('is', 'false');
        Observer.Expect('as|text', 'The expression cannot be the target interface.');
        Observer.Expect('as|code', 'UnableToCast');
        Observer.Expect('discarded.ran', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_FailedListAndDictionaryGet_KeepsTheAssignedTarget()
    var
        Observer: Codeunit "Probe Observer";
        B: Codeunit "LT UNI B";
        T: Interface "LT UNI IShape";
        L: List of [Interface "LT UNI IShape"];
        D: Dictionary of [Text, Interface "LT UNI IShape"];
    begin
        T := B;
        L.Add(T);
        D.Add('k', T);
        asserterror T := D.Get('missing');
        Observer.ObserveError('dictGet');
        Observer.Observe('dictGet.target', Uses.Who(T));
        asserterror T := L.Get(5);
        Observer.ObserveError('listGet');
        Observer.Observe('listGet.target', Uses.Who(T));

        Observer.Expect('dictGet|text', 'The given key was not present in the dictionary.');
        Observer.Expect('dictGet|code', 'KeyNotFound');
        Observer.Expect('dictGet.target', 'b');
        Observer.Expect('listGet|text', 'An invalid argument was passed to a ''List'' data type method.');
        Observer.Expect('listGet|code', 'ArgumentOutOfRange');
        Observer.Expect('listGet.target', 'b');
        Observer.Verify();
    end;

    local procedure ExpectNI(var Observer: Codeunit "Probe Observer"; Cell: Text)
    begin
        Observer.Expect(Cell + '|text', 'Interface not initialized');
        Observer.Expect(Cell + '|code', 'InvalidOperation');
    end;

    local procedure NoShape(): Interface "LT UNI IShape"
    begin
    end;

    local procedure NoShapeNamed() R: Interface "LT UNI IShape"
    begin
    end;

    local procedure NoShapeBareExit(): Interface "LT UNI IShape"
    begin
        exit;
    end;

    local procedure NoShapeRan(var Ran: Boolean): Interface "LT UNI IShape"
    begin
        Ran := true;
    end;

    local procedure PassOn(): Interface "LT UNI IShape"
    begin
        exit(NoShape());
    end;

    local procedure AsOther()
    var
        O: Interface "LT UNI IOther";
    begin
        O := NoShape() as "LT UNI IOther";
    end;
}

codeunit 81718 "LT UNI CopyArray Tests"
{
    Subtype = Test;

    var
        Uses: Codeunit "LT UNI Uses";
        Global: array[3] of Interface "LT UNI IShape";

    [Test]
    procedure CopyArray_Whole_CopiesUpToTheFirstUnfilledElement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Whole(Observer, 'gapIntoFull', 'a_a', 'bbb');
        Whole(Observer, 'firstUnfilled', '_aa', 'bbb');
        Whole(Observer, 'allUnfilled', '___', 'bbb');
        Whole(Observer, 'allFilled', 'aaa', 'bbb');

        ExpectNI(Observer, 'gapIntoFull');
        Observer.Expect('gapIntoFull.target', 'a,b,b');
        ExpectNI(Observer, 'firstUnfilled');
        Observer.Expect('firstUnfilled.target', 'b,b,b');
        ExpectNI(Observer, 'allUnfilled');
        Observer.Expect('allUnfilled.target', 'b,b,b');
        Observer.Expect('allFilled', 'ok');
        Observer.Expect('allFilled.target', 'a,a,a');
        Observer.Verify();
    end;

    [Test]
    procedure CopyArray_Part_ReadsOnlyTheCopiedElements()
    var
        Observer: Codeunit "Probe Observer";
    begin
        One(Observer, 'one.first', 'a_a', 1);
        One(Observer, 'one.last', 'a_a', 3);
        One(Observer, 'one.unfilled', 'a_a', 2);
        Two(Observer, 'two.filled', 'aa_', 1, true);
        Two(Observer, 'two.gapSecond', 'a_a', 1, true);
        Two(Observer, 'two.gapFirst', 'a_a', 2, true);
        Two(Observer, 'two.tail', 'aa_', 2, true);
        Two(Observer, 'rest.filled', '_aa', 2, false);
        Two(Observer, 'rest.gap', 'a_a', 2, false);

        Observer.Expect('one.first', 'ok');
        Observer.Expect('one.first.target', 'a');
        Observer.Expect('one.last', 'ok');
        Observer.Expect('one.last.target', 'a');
        ExpectNI(Observer, 'one.unfilled');
        Observer.Expect('one.unfilled.target', 'b');
        Observer.Expect('two.filled', 'ok');
        Observer.Expect('two.filled.target', 'a,a');
        ExpectNI(Observer, 'two.gapSecond');
        Observer.Expect('two.gapSecond.target', 'a,b');
        ExpectNI(Observer, 'two.gapFirst');
        Observer.Expect('two.gapFirst.target', 'b,b');
        ExpectNI(Observer, 'two.tail');
        Observer.Expect('two.tail.target', 'a,b');
        Observer.Expect('rest.filled', 'ok');
        Observer.Expect('rest.filled.target', 'a,a');
        ExpectNI(Observer, 'rest.gap');
        Observer.Expect('rest.gap.target', 'b,b');
        Observer.Verify();
    end;

    [Test]
    procedure CopyArray_GlobalReturnedAndParameterSources_ThrowTheSame()
    var
        Observer: Codeunit "Probe Observer";
        L: array[3] of Interface "LT UNI IShape";
        Short: array[2] of Interface "LT UNI IShape";
    begin
        Fill(Global, '_a_');
        asserterror CopyArray(L, Global, 1);
        Observer.ObserveError('global');
        Observer.Observe('global.target', State(L));
        asserterror CopyArray(L, Returned(), 1);
        Observer.ObserveError('returned');
        Observer.Observe('returned.target', State(L));
        asserterror CopyByValue(Global);
        Observer.ObserveError('byValueParameter');
        asserterror CopyByVar(Global);
        Observer.ObserveError('varParameter');
        Fill(L, 'aa_');
        CopyArray(Short, L, 1, 2);
        Observer.Observe('shorter.target', Uses.Who(Short[1]) + ',' + Uses.Who(Short[2]));

        ExpectNIError(Observer, 'global');
        Observer.Expect('global.target', 'unset,unset,unset');
        ExpectNIError(Observer, 'returned');
        Observer.Expect('returned.target', 'unset,unset,unset');
        ExpectNIError(Observer, 'byValueParameter');
        ExpectNIError(Observer, 'varParameter');
        Observer.Expect('shorter.target', 'a,a');
        Observer.Verify();
    end;

    local procedure ExpectNI(var Observer: Codeunit "Probe Observer"; Cell: Text)
    begin
        Observer.Expect(Cell, 'Interface not initialized|InvalidOperation');
    end;

    local procedure ExpectNIError(var Observer: Codeunit "Probe Observer"; Cell: Text)
    begin
        Observer.Expect(Cell + '|text', 'Interface not initialized');
        Observer.Expect(Cell + '|code', 'InvalidOperation');
    end;

    local procedure Note(var Observer: Codeunit "Probe Observer"; Cell: Text; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe(Cell, 'ok')
        else
            Observer.Observe(Cell, GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Fill(var A: array[3] of Interface "LT UNI IShape"; Pattern: Text)
    var
        ImplA: Codeunit "LT UNI A";
        ImplB: Codeunit "LT UNI B";
        I: Integer;
    begin
        Clear(A);
        for I := 1 to 3 do
            case Pattern[I] of
                'a':
                    A[I] := ImplA;
                'b':
                    A[I] := ImplB;
            end;
    end;

    local procedure State(var A: array[3] of Interface "LT UNI IShape"): Text
    begin
        exit(Uses.Who(A[1]) + ',' + Uses.Who(A[2]) + ',' + Uses.Who(A[3]));
    end;

    local procedure Whole(var Observer: Codeunit "Probe Observer"; Cell: Text; Source: Text; Target: Text)
    var
        A: array[3] of Interface "LT UNI IShape";
        B: array[3] of Interface "LT UNI IShape";
    begin
        Fill(A, Source);
        Fill(B, Target);
        Note(Observer, Cell, TryWhole(B, A));
        Observer.Observe(Cell + '.target', State(B));
    end;

    local procedure One(var Observer: Codeunit "Probe Observer"; Cell: Text; Source: Text; Position: Integer)
    var
        A: array[3] of Interface "LT UNI IShape";
        B: array[1] of Interface "LT UNI IShape";
        ImplB: Codeunit "LT UNI B";
    begin
        Fill(A, Source);
        B[1] := ImplB;
        Note(Observer, Cell, TryOne(B, A, Position));
        Observer.Observe(Cell + '.target', Uses.Who(B[1]));
    end;

    local procedure Two(var Observer: Codeunit "Probe Observer"; Cell: Text; Source: Text; Position: Integer; WithCount: Boolean)
    var
        A: array[3] of Interface "LT UNI IShape";
        B: array[2] of Interface "LT UNI IShape";
        ImplB: Codeunit "LT UNI B";
    begin
        Fill(A, Source);
        B[1] := ImplB;
        B[2] := ImplB;
        if WithCount then
            Note(Observer, Cell, TryTwo(B, A, Position))
        else
            Note(Observer, Cell, TryRest(B, A, Position));
        Observer.Observe(Cell + '.target', Uses.Who(B[1]) + ',' + Uses.Who(B[2]));
    end;

    local procedure Returned(): array[3] of Interface "LT UNI IShape"
    begin
        exit(Global);
    end;

    local procedure CopyByValue(A: array[3] of Interface "LT UNI IShape")
    var
        L: array[3] of Interface "LT UNI IShape";
    begin
        CopyArray(L, A, 1);
    end;

    local procedure CopyByVar(var A: array[3] of Interface "LT UNI IShape")
    var
        L: array[3] of Interface "LT UNI IShape";
    begin
        CopyArray(L, A, 1);
    end;

    [TryFunction]
    local procedure TryWhole(var B: array[3] of Interface "LT UNI IShape"; var A: array[3] of Interface "LT UNI IShape")
    begin
        CopyArray(B, A, 1);
    end;

    [TryFunction]
    local procedure TryOne(var B: array[1] of Interface "LT UNI IShape"; var A: array[3] of Interface "LT UNI IShape"; Position: Integer)
    begin
        CopyArray(B, A, Position, 1);
    end;

    [TryFunction]
    local procedure TryTwo(var B: array[2] of Interface "LT UNI IShape"; var A: array[3] of Interface "LT UNI IShape"; Position: Integer)
    begin
        CopyArray(B, A, Position, 2);
    end;

    [TryFunction]
    local procedure TryRest(var B: array[2] of Interface "LT UNI IShape"; var A: array[3] of Interface "LT UNI IShape"; Position: Integer)
    begin
        CopyArray(B, A, Position);
    end;
}

codeunit 81719 "LT UNI Format Tests"
{
    Subtype = Test;

    var
        Uses: Codeunit "LT UNI Uses";

    [Test]
    procedure Format_InterfaceCodeunitAndVariant_GiveTheCodeunitId()
    var
        Observer: Codeunit "Probe Observer";
        A: Codeunit "LT UNI A";
        I: Interface "LT UNI IShape";
        VariantOfCodeunit: Variant;
        VariantOfInterface: Variant;
    begin
        I := A;
        VariantOfCodeunit := A;
        VariantOfInterface := I;

        Observer.Observe('interface.1', Format(I, 0, 1));
        Observer.Observe('interface.2', Format(I, 0, 2));
        Observer.Observe('codeunit.1', Format(A, 0, 1));
        Observer.Observe('codeunit.2', Format(A, 0, 2));
        Observer.Observe('codeunit.9', Format(A, 0, 9));
        Observer.Observe('codeunit.length10', '[' + Format(A, 10) + ']');
        Observer.Observe('codeunit.length3', Format(A, 3));
        Observer.Observe('codeunit.strSubstNo', StrSubstNo('%1', A));
        Observer.Observe('variantCodeunit.1', Format(VariantOfCodeunit, 0, 1));
        Observer.Observe('variantCodeunit.2', Format(VariantOfCodeunit, 0, 2));
        Observer.Observe('variantCodeunit.9', Format(VariantOfCodeunit, 0, 9));
        Observer.Observe('variantInterface.1', Format(VariantOfInterface, 0, 1));
        Observer.Observe('variantInterface.2', Format(VariantOfInterface, 0, 2));
        Observer.Observe('variantInterface.9', Format(VariantOfInterface, 0, 9));
        Observer.Observe('variantInterface.strSubstNo', StrSubstNo('%1', VariantOfInterface));

        Observer.Expect('interface.1', '76040');
        Observer.Expect('interface.2', '76040');
        Observer.Expect('codeunit.1', '76040');
        Observer.Expect('codeunit.2', '76040');
        Observer.Expect('codeunit.9', '76040');
        Observer.Expect('codeunit.length10', '[76040     ]');
        Observer.Expect('codeunit.length3', '760');
        Observer.Expect('codeunit.strSubstNo', '76040');
        Observer.Expect('variantCodeunit.1', '76040');
        Observer.Expect('variantCodeunit.2', '76040');
        Observer.Expect('variantCodeunit.9', '76040');
        Observer.Expect('variantInterface.1', '76040');
        Observer.Expect('variantInterface.2', '76040');
        Observer.Expect('variantInterface.9', '76040');
        Observer.Expect('variantInterface.strSubstNo', '76040');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_IsAndAs_OfAnInterface()
    var
        Observer: Codeunit "Probe Observer";
        A: Codeunit "LT UNI A";
        I: Interface "LT UNI IShape";
        Back: Interface "LT UNI IShape";
        VariantOfCodeunit: Variant;
        VariantOfInterface: Variant;
        Empty: Variant;
        Found: Boolean;
    begin
        I := A;
        VariantOfCodeunit := A;
        VariantOfInterface := I;

        Observer.Observe('isImplemented', Format(VariantOfInterface is "LT UNI IShape", 0, 9));
        Observer.Observe('isOther', Format(VariantOfInterface is "LT UNI IOther", 0, 9));
        Back := VariantOfInterface as "LT UNI IShape";
        Observer.Observe('asBack', Uses.Who(Back));
        Clear(Back);
        Back := VariantOfCodeunit as "LT UNI IShape";
        Observer.Observe('codeunitAsBack', Uses.Who(Back));
        asserterror Back := Empty as "LT UNI IShape";
        Observer.ObserveError('emptyAs');
        Observer.Observe('emptyAs.target', Uses.Who(Back));
        Found := Empty is "LT UNI IShape";

        Observer.Expect('isImplemented', 'true');
        Observer.Expect('isOther', 'false');
        Observer.Expect('asBack', 'a');
        Observer.Expect('codeunitAsBack', 'a');
        Observer.Expect('emptyAs|text', 'The expression cannot be the target interface.');
        Observer.Expect('emptyAs|code', 'UnableToCast');
        Observer.Expect('emptyAs.target', 'a');
        Observer.Verify();
    end;
}
