// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures: UniFixtures.al, "Probe Observer"
// Claims: every use that reads the value of an interface variable without an implementation raises
// "Interface not initialized" and leaves the target as it was. Passing it by var, raising an event without a
// subscriber and `is` raise nothing. The same holds for a variable that was never assigned, one that was cleared,
// an unfilled array element and a global of a SingleInstance codeunit.
// Further claims (helpers in UniUsesCells.al): `in` of assigned interfaces compares the left side with the first
// element only; List searches stay unsupported with a parenthesized argument while Add and AddRange read the value;
// a Variant parameter of a publisher reads it, an interface parameter that no subscriber takes does not; an assigned
// codeunit is its object id in Message, Error, StrSubstNo, FieldRef.Value and filters.
// Not measured: Dictionary.Get(Key, var Intf), List.Get(Index, var Intf) and Evaluate(Intf, Text) (the AL compiler
// accepts them, the server cannot compile the object).

codeunit 81715 "LT UNI Uses"
{
    var
        Prefix: Text;

    procedure Run(var Observer: Codeunit "Probe Observer"; NewPrefix: Text; var S: Interface "LT UNI IShape"; WithBasics: Boolean)
    var
        B: Codeunit "LT UNI B";
        Assigned: Interface "LT UNI IShape";
        T: Interface "LT UNI IShape";
        V: Variant;
        L: List of [Interface "LT UNI IShape"];
        D: Dictionary of [Text, Interface "LT UNI IShape"];
        Ran: Boolean;
    begin
        Prefix := NewPrefix;
        Assigned := B;
        if WithBasics then begin
            Note(Observer, 'format', TryFormat(S, 0));
            Note(Observer, 'format9', TryFormat(S, 1));
            V := 42;
            Note(Observer, 'toVariant', TryVariant(S, V));
            Observer.Observe(Prefix + '.toVariant.isInteger', Format(V.IsInteger(), 0, 9));
            Observer.Observe(Prefix + '.toVariant.isCodeunit', Format(V.IsCodeunit(), 0, 9));
            Ran := false;
            Note(Observer, 'byValue', TryByValue(S, Ran));
            Observer.Observe(Prefix + '.byValue.ran', Format(Ran, 0, 9));
            Ran := false;
            Note(Observer, 'byVar', TryByVar(S, Ran));
            Observer.Observe(Prefix + '.byVar.ran', Format(Ran, 0, 9));
            Note(Observer, 'listAdd', TryListAdd(L, S));
            Observer.Observe(Prefix + '.listAdd.count', Format(L.Count()));
        end;
        Note(Observer, 'format10', TryFormat(S, 2));
        Note(Observer, 'format01', TryFormat(S, 3));
        Note(Observer, 'format02', TryFormat(S, 4));
        Note(Observer, 'strSubstSecond', TryFormat(S, 5));
        Note(Observer, 'message', TryMessage(S));
        Note(Observer, 'errorArgument', TryError(S));
        Note(Observer, 'byValueSecond', TrySecond(S));
        Note(Observer, 'byValueOtherCodeunit', TryOther(S));
        Note(Observer, 'eventNoSubscriber', TryEventNone(S));
        Ran := false;
        Note(Observer, 'eventByValue', TryEvent(S, Ran));
        Observer.Observe(Prefix + '.eventByValue.ran', Format(Ran, 0, 9));
        Ran := false;
        Note(Observer, 'eventByVar', TryEventVar(S, Ran));
        Observer.Observe(Prefix + '.eventByVar.ran', Format(Ran, 0, 9));

        T := Assigned;
        Ran := false;
        Note(Observer, 'exit', TryExit(S, T, Ran));
        Observer.Observe(Prefix + '.exit.target', Who(T));
        Observer.Observe(Prefix + '.exit.ran', Format(Ran, 0, 9));
        Note(Observer, 'exitDiscarded', TryExitDiscarded(S, Ran));
        T := Assigned;
        Note(Observer, 'namedReturn', TryNamedReturn(S, T));
        Observer.Observe(Prefix + '.namedReturn.target', Who(T));
        T := Assigned;
        Note(Observer, 'assign', TryAssign(T, S));
        Observer.Observe(Prefix + '.assign.target', Who(T));

        Clear(L);
        L.Add(Assigned);
        Note(Observer, 'listSet', TryListSet(L, S));
        T := L.Get(1);
        Observer.Observe(Prefix + '.listSet.element', Who(T));
        Note(Observer, 'listInsert', TryListInsert(L, S));
        Observer.Observe(Prefix + '.listInsert.count', Format(L.Count()));
        Note(Observer, 'listAddRange', TryListAddRange(L, Assigned, S));
        Observer.Observe(Prefix + '.listAddRange.count', Format(L.Count()));
        Note(Observer, 'listContains', TryListContains(L, S));
        Note(Observer, 'listIndexOf', TryListIndexOf(L, S));
        Note(Observer, 'listRemove', TryListRemove(L, S));
        Observer.Observe(Prefix + '.listRemove.count', Format(L.Count()));

        Note(Observer, 'dictAdd', TryDictAdd(D, S));
        Observer.Observe(Prefix + '.dictAdd.count', Format(D.Count()));
        D.Set('k', Assigned);
        Note(Observer, 'dictSetExisting', TryDictSet(D, 'k', S));
        T := D.Get('k');
        Observer.Observe(Prefix + '.dictSetExisting.value', Who(T));
        Note(Observer, 'dictSetNew', TryDictSet(D, 'n', S));
        Observer.Observe(Prefix + '.dictSetNew.containsKey', Format(D.ContainsKey('n'), 0, 9));

        Note(Observer, 'inSet', TryIn(S, Assigned));
        Note(Observer, 'inSetElement', TryIn(Assigned, S));
        Note(Observer, 'is', TryIs(S));
        Note(Observer, 'as', TryAs(S));
    end;

    procedure Expect(var Observer: Codeunit "Probe Observer"; NewPrefix: Text; WithBasics: Boolean)
    begin
        Prefix := NewPrefix;
        if WithBasics then begin
            ExpectNI(Observer, 'format');
            ExpectNI(Observer, 'format9');
            ExpectNI(Observer, 'toVariant');
            Observer.Expect(Prefix + '.toVariant.isInteger', 'false');
            Observer.Expect(Prefix + '.toVariant.isCodeunit', 'false');
            ExpectNI(Observer, 'byValue');
            Observer.Expect(Prefix + '.byValue.ran', 'false');
            ExpectCell(Observer, 'byVar', 'ok');
            Observer.Expect(Prefix + '.byVar.ran', 'true');
            ExpectNI(Observer, 'listAdd');
            Observer.Expect(Prefix + '.listAdd.count', '0');
        end;
        ExpectNI(Observer, 'format10');
        ExpectNI(Observer, 'format01');
        ExpectNI(Observer, 'format02');
        ExpectNI(Observer, 'strSubstSecond');
        ExpectNI(Observer, 'message');
        ExpectNI(Observer, 'errorArgument');
        ExpectNI(Observer, 'byValueSecond');
        ExpectNI(Observer, 'byValueOtherCodeunit');
        ExpectCell(Observer, 'eventNoSubscriber', 'ok');
        ExpectNI(Observer, 'eventByValue');
        Observer.Expect(Prefix + '.eventByValue.ran', 'false');
        ExpectCell(Observer, 'eventByVar', 'ok');
        Observer.Expect(Prefix + '.eventByVar.ran', 'true');
        ExpectNI(Observer, 'exit');
        Observer.Expect(Prefix + '.exit.target', 'b');
        Observer.Expect(Prefix + '.exit.ran', 'true');
        ExpectNI(Observer, 'exitDiscarded');
        ExpectNI(Observer, 'namedReturn');
        Observer.Expect(Prefix + '.namedReturn.target', 'b');
        ExpectNI(Observer, 'assign');
        Observer.Expect(Prefix + '.assign.target', 'b');
        ExpectNI(Observer, 'listSet');
        Observer.Expect(Prefix + '.listSet.element', 'b');
        ExpectNI(Observer, 'listInsert');
        Observer.Expect(Prefix + '.listInsert.count', '1');
        ExpectNI(Observer, 'listAddRange');
        Observer.Expect(Prefix + '.listAddRange.count', '2');
        ExpectCell(Observer, 'listContains', NoListSearch());
        ExpectCell(Observer, 'listIndexOf', NoListSearch());
        ExpectCell(Observer, 'listRemove', NoListSearch());
        Observer.Expect(Prefix + '.listRemove.count', '2');
        ExpectNI(Observer, 'dictAdd');
        Observer.Expect(Prefix + '.dictAdd.count', '0');
        ExpectNI(Observer, 'dictSetExisting');
        Observer.Expect(Prefix + '.dictSetExisting.value', 'b');
        ExpectNI(Observer, 'dictSetNew');
        Observer.Expect(Prefix + '.dictSetNew.containsKey', 'false');
        ExpectNI(Observer, 'inSet');
        ExpectNI(Observer, 'inSetElement');
        ExpectCell(Observer, 'is', 'ok');
        ExpectCell(Observer, 'as', 'error:The expression cannot be the target interface.|UnableToCast');
    end;

    procedure NoListSearch(): Text
    begin
        exit('error:The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.|NotSupportedOperation');
    end;

    procedure Sink(S: Interface "LT UNI IShape")
    begin
    end;

    procedure Who(var S: Interface "LT UNI IShape"): Text
    var
        T: Text;
    begin
        if TryName(S, T) then
            exit(T);
        exit('unset');
    end;

    local procedure ExpectCell(var Observer: Codeunit "Probe Observer"; Cell: Text; Value: Text)
    begin
        Observer.Expect(Prefix + '.' + Cell, Value);
    end;

    local procedure ExpectNI(var Observer: Codeunit "Probe Observer"; Cell: Text)
    begin
        ExpectCell(Observer, Cell, 'error:Interface not initialized|InvalidOperation');
    end;

    local procedure Note(var Observer: Codeunit "Probe Observer"; Cell: Text; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe(Prefix + '.' + Cell, 'ok')
        else
            Observer.Observe(Prefix + '.' + Cell, 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        ClearLastError();
    end;

    local procedure SinkRan(S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    local procedure SinkSecond(N: Integer; S: Interface "LT UNI IShape")
    begin
    end;

    local procedure VarRan(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        Ran := true;
    end;

    local procedure Give(var S: Interface "LT UNI IShape"; var Ran: Boolean): Interface "LT UNI IShape"
    begin
        Ran := true;
        exit(S);
    end;

    local procedure GiveNamed(var S: Interface "LT UNI IShape") R: Interface "LT UNI IShape"
    begin
        R := S;
    end;

    [TryFunction]
    local procedure TryName(var S: Interface "LT UNI IShape"; var T: Text)
    begin
        T := S.Name();
    end;

    [TryFunction]
    local procedure TryFormat(var S: Interface "LT UNI IShape"; Form: Integer)
    var
        T: Text;
    begin
        case Form of
            0:
                T := Format(S);
            1:
                T := Format(S, 0, 9);
            2:
                T := Format(S, 10);
            3:
                T := Format(S, 0, 1);
            4:
                T := Format(S, 0, 2);
            5:
                T := StrSubstNo('%1 %2', 'x', S);
        end;
    end;

    [TryFunction]
    local procedure TryMessage(var S: Interface "LT UNI IShape")
    begin
        Message('%1', S);
    end;

    [TryFunction]
    local procedure TryError(var S: Interface "LT UNI IShape")
    begin
        Error('E %1', S);
    end;

    [TryFunction]
    local procedure TryVariant(var S: Interface "LT UNI IShape"; var V: Variant)
    begin
        V := S;
    end;

    [TryFunction]
    local procedure TryByValue(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        SinkRan(S, Ran);
    end;

    [TryFunction]
    local procedure TryByVar(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        VarRan(S, Ran);
    end;

    [TryFunction]
    local procedure TrySecond(var S: Interface "LT UNI IShape")
    begin
        SinkSecond(1, S);
    end;

    [TryFunction]
    local procedure TryOther(var S: Interface "LT UNI IShape")
    var
        Other: Codeunit "LT UNI Other";
    begin
        Other.Take(S);
    end;

    [TryFunction]
    local procedure TryEventNone(var S: Interface "LT UNI IShape")
    var
        Events: Codeunit "LT UNI Events";
    begin
        Events.OnNoSubscriber(S);
    end;

    [TryFunction]
    local procedure TryEvent(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    var
        Events: Codeunit "LT UNI Events";
    begin
        Events.OnSubscribed(S, Ran);
    end;

    [TryFunction]
    local procedure TryEventVar(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    var
        Events: Codeunit "LT UNI Events";
    begin
        Events.OnSubscribedByVar(S, Ran);
    end;

    [TryFunction]
    local procedure TryExit(var S: Interface "LT UNI IShape"; var T: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        T := Give(S, Ran);
    end;

    [TryFunction]
    local procedure TryExitDiscarded(var S: Interface "LT UNI IShape"; var Ran: Boolean)
    begin
        Give(S, Ran);
    end;

    [TryFunction]
    local procedure TryNamedReturn(var S: Interface "LT UNI IShape"; var T: Interface "LT UNI IShape")
    begin
        T := GiveNamed(S);
    end;

    [TryFunction]
    local procedure TryAssign(var T: Interface "LT UNI IShape"; var S: Interface "LT UNI IShape")
    begin
        T := S;
    end;

    [TryFunction]
    local procedure TryListAdd(var L: List of [Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    begin
        L.Add(S);
    end;

    [TryFunction]
    local procedure TryListSet(var L: List of [Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    begin
        L.Set(1, S);
    end;

    [TryFunction]
    local procedure TryListInsert(var L: List of [Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    begin
        L.Insert(1, S);
    end;

    [TryFunction]
    local procedure TryListAddRange(var L: List of [Interface "LT UNI IShape"]; var First: Interface "LT UNI IShape"; var S: Interface "LT UNI IShape")
    begin
        L.AddRange(First, S);
    end;

    [TryFunction]
    local procedure TryListContains(var L: List of [Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    var
        B: Boolean;
    begin
        B := L.Contains(S);
    end;

    [TryFunction]
    local procedure TryListIndexOf(var L: List of [Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    var
        I: Integer;
    begin
        I := L.IndexOf(S);
    end;

    [TryFunction]
    local procedure TryListRemove(var L: List of [Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    var
        B: Boolean;
    begin
        B := L.Remove(S);
    end;

    [TryFunction]
    local procedure TryDictAdd(var D: Dictionary of [Text, Interface "LT UNI IShape"]; var S: Interface "LT UNI IShape")
    begin
        D.Add('a', S);
    end;

    [TryFunction]
    local procedure TryDictSet(var D: Dictionary of [Text, Interface "LT UNI IShape"]; K: Text; var S: Interface "LT UNI IShape")
    begin
        D.Set(K, S);
    end;

    [TryFunction]
    local procedure TryIn(var S: Interface "LT UNI IShape"; var O: Interface "LT UNI IShape")
    var
        B: Boolean;
    begin
        B := S in [O];
    end;

    [TryFunction]
    local procedure TryIs(var S: Interface "LT UNI IShape")
    var
        B: Boolean;
    begin
        B := S is "LT UNI IOther";
    end;

    [TryFunction]
    local procedure TryAs(var S: Interface "LT UNI IShape")
    var
        O: Interface "LT UNI IOther";
    begin
        O := S as "LT UNI IOther";
    end;
}

codeunit 81716 "LT UNI Uses Tests"
{
    Subtype = Test;

    var
        CompareAssigned: Label 'Unable to compare operands of type Codeunit%1 with Codeunit%2.|InvalidComparison', Locked = true;
        LastMessage: Text;

    [Test]
    procedure Interface_NeverAssigned_EveryReadThrows()
    var
        Observer: Codeunit "Probe Observer";
        Uses: Codeunit "LT UNI Uses";
        S: Interface "LT UNI IShape";
    begin
        Uses.Run(Observer, 'never', S, false);
        Uses.Expect(Observer, 'never', false);
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Cleared_EveryReadThrows()
    var
        Observer: Codeunit "Probe Observer";
        Uses: Codeunit "LT UNI Uses";
        A: Codeunit "LT UNI A";
        S: Interface "LT UNI IShape";
    begin
        S := A;
        Clear(S);
        Uses.Run(Observer, 'cleared', S, true);
        Uses.Expect(Observer, 'cleared', true);
        Observer.Verify();
    end;

    [Test]
    procedure Interface_UnfilledArrayElement_EveryReadThrows()
    var
        Observer: Codeunit "Probe Observer";
        Uses: Codeunit "LT UNI Uses";
        A: Codeunit "LT UNI A";
        Elements: array[3] of Interface "LT UNI IShape";
    begin
        Elements[1] := A;
        Uses.Run(Observer, 'element', Elements[2], true);
        Uses.Expect(Observer, 'element', true);
        Observer.Verify();
    end;

    [Test]
    procedure Interface_SingleInstanceGlobal_EveryReadThrows()
    var
        Observer: Codeunit "Probe Observer";
        Uses: Codeunit "LT UNI Uses";
        Holder: Codeunit "LT UNI Single Instance";
    begin
        Holder.RunUses(Uses, Observer);
        Holder.Direct(Uses, Observer);
        Uses.Expect(Observer, 'global', true);
        Observer.Expect('direct.format|text', 'Interface not initialized');
        Observer.Expect('direct.format|code', 'InvalidOperation');
        Observer.Expect('direct.formatExit|text', 'Interface not initialized');
        Observer.Expect('direct.formatExit|code', 'InvalidOperation');
        Observer.Expect('direct.discardExit|text', 'Interface not initialized');
        Observer.Expect('direct.discardExit|code', 'InvalidOperation');
        Observer.Expect('direct.byValue|text', 'Interface not initialized');
        Observer.Expect('direct.byValue|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Assigned_InAndListSearchAreNotSupported()
    var
        Observer: Codeunit "Probe Observer";
        Uses: Codeunit "LT UNI Uses";
        A1: Codeunit "LT UNI A";
        A2: Codeunit "LT UNI A";
        B: Codeunit "LT UNI B";
        First: Interface "LT UNI IShape";
        Same: Interface "LT UNI IShape";
        OtherInstance: Interface "LT UNI IShape";
        OtherCodeunit: Interface "LT UNI IShape";
        L: List of [Interface "LT UNI IShape"];
        Found: Boolean;
        Position: Integer;
    begin
        First := A1;
        Same := A1;
        OtherInstance := A2;
        OtherCodeunit := B;
        L.Add(First);

        asserterror Found := First in [First];
        Observer.Observe('sameVariable', GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Found := First in [Same];
        Observer.Observe('sameInstance', GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Found := First in [OtherInstance];
        Observer.Observe('otherInstance', GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Found := First in [OtherCodeunit];
        Observer.Observe('otherCodeunit', GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Found := L.Contains(First);
        Observer.Observe('contains', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Position := L.IndexOf(First);
        Observer.Observe('indexOf', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        asserterror Found := L.Remove(First);
        Observer.Observe('remove', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());

        Observer.Expect('sameVariable', StrSubstNo(CompareAssigned, 76040, 76040));
        Observer.Expect('sameInstance', StrSubstNo(CompareAssigned, 76040, 76040));
        Observer.Expect('otherInstance', StrSubstNo(CompareAssigned, 76040, 76040));
        Observer.Expect('otherCodeunit', StrSubstNo(CompareAssigned, 76040, 76041));
        Observer.Expect('contains', Uses.NoListSearch());
        Observer.Expect('indexOf', Uses.NoListSearch());
        Observer.Expect('remove', Uses.NoListSearch());
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Assigned_InComparesLeftWithFirstElement()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI In";
    begin
        Cells.Setup(Observer);
        Cells.Cell('one');
        Cells.Cell('selfOne');
        Cells.Cell('two');
        Cells.Cell('selfFirst');
        Cells.Cell('selfSecond');
        Cells.Cell('five');
        Cells.Cell('fiveSelfFirst');
        Cells.Cell('range');
        Observer.Expect('one|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('one|code', 'InvalidComparison');
        Observer.Expect('selfOne|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76040.');
        Observer.Expect('selfOne|code', 'InvalidComparison');
        Observer.Expect('two|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('two|code', 'InvalidComparison');
        Observer.Expect('selfFirst|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76040.');
        Observer.Expect('selfFirst|code', 'InvalidComparison');
        Observer.Expect('selfSecond|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('selfSecond|code', 'InvalidComparison');
        Observer.Expect('five|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('five|code', 'InvalidComparison');
        Observer.Expect('fiveSelfFirst|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76040.');
        Observer.Expect('fiveSelfFirst|code', 'InvalidComparison');
        Observer.Expect('range|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('range|code', 'InvalidComparison');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Unset_InReadsOnlyLeftAndFirstElement()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI In";
    begin
        Cells.Setup(Observer);
        Cells.Cell('leftUnset');
        Cells.Cell('leftUnsetOne');
        Cells.Cell('firstUnset');
        Cells.Cell('lastUnset');
        Cells.Cell('selfThenUnset');
        Cells.Cell('fiveMiddleUnset');
        Cells.Cell('fiveLastUnset');
        Observer.Expect('leftUnset|text', 'Interface not initialized');
        Observer.Expect('leftUnset|code', 'InvalidOperation');
        Observer.Expect('leftUnsetOne|text', 'Interface not initialized');
        Observer.Expect('leftUnsetOne|code', 'InvalidOperation');
        Observer.Expect('firstUnset|text', 'Interface not initialized');
        Observer.Expect('firstUnset|code', 'InvalidOperation');
        Observer.Expect('lastUnset|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('lastUnset|code', 'InvalidComparison');
        Observer.Expect('selfThenUnset|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76040.');
        Observer.Expect('selfThenUnset|code', 'InvalidComparison');
        Observer.Expect('fiveMiddleUnset|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('fiveMiddleUnset|code', 'InvalidComparison');
        Observer.Expect('fiveLastUnset|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('fiveLastUnset|code', 'InvalidComparison');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_InWithExtendingInterface_NamesNavInterfaceHandle()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI In";
    begin
        Cells.Setup(Observer);
        Cells.Cell('extRight');
        Cells.Cell('extInSet');
        Cells.Cell('extSelf');
        Cells.Cell('extUnsetRight');
        Observer.Expect('extRight|text', 'Unable to compare operands of type Codeunit76040 with NavInterfaceHandle.');
        Observer.Expect('extRight|code', 'InvalidComparison');
        Observer.Expect('extInSet|text', 'Unable to compare operands of type Codeunit76040 with Codeunit76041.');
        Observer.Expect('extInSet|code', 'InvalidComparison');
        Observer.Expect('extSelf|text', 'Unable to compare operands of type Codeunit81721 with Codeunit81721.');
        Observer.Expect('extSelf|code', 'InvalidComparison');
        Observer.Expect('extUnsetRight|text', 'Interface not initialized');
        Observer.Expect('extUnsetRight|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ListSearchWithParenthesizedArgument_NotSupported()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI List";
    begin
        Cells.Setup(Observer);
        Cells.Cell('parenContains.unset');
        Cells.Cell('parenContains.in');
        Cells.Cell('parenContains.out');
        Cells.Cell('parenIndexOf.unset');
        Cells.Cell('parenIndexOf.in');
        Cells.Cell('doubleParenContains.unset');
        Cells.Cell('parenIfRemove.unset');
        Cells.Cell('parenIfRemove.in');
        Cells.Cell('parenIfRemove.out');
        Observer.Expect('parenContains.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenContains.unset|code', 'NotSupportedOperation');
        Observer.Expect('parenContains.unset.count', '1');
        Observer.Expect('parenContains.in|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenContains.in|code', 'NotSupportedOperation');
        Observer.Expect('parenContains.in.count', '1');
        Observer.Expect('parenContains.out|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenContains.out|code', 'NotSupportedOperation');
        Observer.Expect('parenContains.out.count', '1');
        Observer.Expect('parenIndexOf.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenIndexOf.unset|code', 'NotSupportedOperation');
        Observer.Expect('parenIndexOf.unset.count', '1');
        Observer.Expect('parenIndexOf.in|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenIndexOf.in|code', 'NotSupportedOperation');
        Observer.Expect('parenIndexOf.in.count', '1');
        Observer.Expect('doubleParenContains.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('doubleParenContains.unset|code', 'NotSupportedOperation');
        Observer.Expect('doubleParenContains.unset.count', '1');
        Observer.Expect('parenIfRemove.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenIfRemove.unset|code', 'NotSupportedOperation');
        Observer.Expect('parenIfRemove.unset.count', '1');
        Observer.Expect('parenIfRemove.in|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenIfRemove.in|code', 'NotSupportedOperation');
        Observer.Expect('parenIfRemove.in.count', '1');
        Observer.Expect('parenIfRemove.out|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('parenIfRemove.out|code', 'NotSupportedOperation');
        Observer.Expect('parenIfRemove.out.count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ListAddAndAddRangeWithParenthesizedArgument_ReadTheValue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI List";
    begin
        Cells.Setup(Observer);
        Cells.Cell('parenAddRange.unset');
        Cells.Cell('parenAddRange.assigned');
        Cells.Cell('parenAdd.unset');
        Observer.Expect('parenAddRange.unset|text', 'Interface not initialized');
        Observer.Expect('parenAddRange.unset|code', 'InvalidOperation');
        Observer.Expect('parenAddRange.unset.count', '2');
        Observer.Expect('parenAddRange.assigned', '');
        Observer.Expect('parenAddRange.assigned.count', '3');
        Observer.Expect('parenAdd.unset|text', 'Interface not initialized');
        Observer.Expect('parenAdd.unset|code', 'InvalidOperation');
        Observer.Expect('parenAdd.unset.count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ListRemoveStatementAndLastIndexOf_NotSupported()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI List";
    begin
        Cells.Setup(Observer);
        Cells.Cell('stmtRemove.unset');
        Cells.Cell('stmtRemove.in');
        Cells.Cell('stmtRemove.out');
        Cells.Cell('stmtParenRemove.unset');
        Cells.Cell('lastIndexOf.unset');
        Cells.Cell('lastIndexOf.in');
        Cells.Cell('lastIndexOf.out');
        Observer.Expect('stmtRemove.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('stmtRemove.unset|code', 'NotSupportedOperation');
        Observer.Expect('stmtRemove.unset.count', '1');
        Observer.Expect('stmtRemove.in|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('stmtRemove.in|code', 'NotSupportedOperation');
        Observer.Expect('stmtRemove.in.count', '1');
        Observer.Expect('stmtRemove.out|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('stmtRemove.out|code', 'NotSupportedOperation');
        Observer.Expect('stmtRemove.out.count', '1');
        Observer.Expect('stmtParenRemove.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('stmtParenRemove.unset|code', 'NotSupportedOperation');
        Observer.Expect('stmtParenRemove.unset.count', '1');
        Observer.Expect('lastIndexOf.unset|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('lastIndexOf.unset|code', 'NotSupportedOperation');
        Observer.Expect('lastIndexOf.unset.count', '1');
        Observer.Expect('lastIndexOf.in|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('lastIndexOf.in|code', 'NotSupportedOperation');
        Observer.Expect('lastIndexOf.in.count', '1');
        Observer.Expect('lastIndexOf.out|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('lastIndexOf.out|code', 'NotSupportedOperation');
        Observer.Expect('lastIndexOf.out.count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_EmptyListSearch_NotSupported()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI List";
    begin
        Cells.Setup(Observer);
        Cells.EmptyList();

        Observer.Expect('emptyStmtRemove|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('empty.lastIndexOf|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('empty.lastIndexOf|code', 'NotSupportedOperation');
        Observer.Expect('empty.contains|text', 'The function is not supported on lists of type ''Microsoft.Dynamics.Nav.Runtime.NavInterfaceHandle''.');
        Observer.Expect('empty.contains|code', 'NotSupportedOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_PublisherParameter_VariantReadsTheValueInterfaceDoesNot()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI Raise";
    begin
        Cells.Setup(Observer);
        Cells.Cell('none.unset');
        Cells.Cell('none.assigned');
        Cells.Cell('omit.unset');
        Cells.Cell('omit.assigned');
        Cells.Cell('unused.unset');
        Cells.Cell('unused.assigned');
        Cells.Cell('read.unset');
        Cells.Cell('read.assigned');
        Cells.Cell('itfOmit.unset');
        Cells.Cell('itfOmit.assigned');
        Observer.Expect('none.unset|text', 'Interface not initialized');
        Observer.Expect('none.unset|code', 'InvalidOperation');
        Observer.Expect('none.unset.ran', 'false');
        Observer.Expect('none.assigned', '');
        Observer.Expect('none.assigned.ran', 'false');
        Observer.Expect('omit.unset|text', 'Interface not initialized');
        Observer.Expect('omit.unset|code', 'InvalidOperation');
        Observer.Expect('omit.unset.ran', 'false');
        Observer.Expect('omit.assigned', '');
        Observer.Expect('omit.assigned.ran', 'true');
        Observer.Expect('unused.unset|text', 'Interface not initialized');
        Observer.Expect('unused.unset|code', 'InvalidOperation');
        Observer.Expect('unused.unset.ran', 'false');
        Observer.Expect('unused.assigned', '');
        Observer.Expect('unused.assigned.ran', 'true');
        Observer.Expect('read.unset|text', 'Interface not initialized');
        Observer.Expect('read.unset|code', 'InvalidOperation');
        Observer.Expect('read.unset.ran', 'false');
        Observer.Expect('read.assigned', 'cu=Yes fmt=76040');
        Observer.Expect('read.assigned.ran', 'true');
        Observer.Expect('itfOmit.unset', '');
        Observer.Expect('itfOmit.unset.ran', 'true');
        Observer.Expect('itfOmit.assigned', '');
        Observer.Expect('itfOmit.assigned.ran', 'true');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TextMessage')]
    procedure Interface_Assigned_MessageShowsTheCodeunitId()
    var
        Observer: Codeunit "Probe Observer";
        A: Codeunit "LT UNI A";
        B: Codeunit "LT UNI B";
        S: Interface "LT UNI IShape";
        V: Variant;
    begin
        S := A;
        V := S;
        Message('[%1]', S);
        Observer.Observe('message.itf', LastMessage);
        Message('[%1]', V);
        Observer.Observe('message.variant', LastMessage);
        Message('[%1]', B);
        Observer.Observe('message.cu', LastMessage);

        Observer.Expect('message.itf', '[76040]');
        Observer.Expect('message.variant', '[76040]');
        Observer.Expect('message.cu', '[76041]');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Assigned_ErrorStrSubstNoAndDialogShowTheCodeunitId()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI Texts";
    begin
        Cells.Setup(Observer);
        Cells.Cell('error.itf');
        Cells.Cell('error.variant');
        Cells.Cell('error.cu');
        Cells.Cell('subst.itf');
        Cells.Cell('subst.variant');
        Cells.Cell('subst.variantCu');
        Cells.Cell('subst.cu');
        Cells.Cell('dialogOpen.variant');
        Cells.Cell('dialogUpdate.variant');
        Cells.Cell('dialogUpdate.itf');
        Observer.Expect('error.itf|text', '[76040]');
        Observer.Expect('error.itf|code', 'Dialog');
        Observer.Expect('error.variant|text', '[76040]');
        Observer.Expect('error.variant|code', 'Dialog');
        Observer.Expect('error.cu|text', '[76041]');
        Observer.Expect('error.cu|code', 'Dialog');
        Observer.Expect('subst.itf', '[76040]');
        Observer.Expect('subst.variant', '[76040]');
        Observer.Expect('subst.variantCu', '[76041]');
        Observer.Expect('subst.cu', '[76041]');
        Observer.Expect('dialogOpen.variant', 'ok');
        Observer.Expect('dialogUpdate.variant', 'ok');
        Observer.Expect('dialogUpdate.itf', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Assigned_IntoFieldRefValue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI Texts";
    begin
        Cells.Setup(Observer);
        Cells.Cell('fieldRefText.variant');
        Cells.Cell('fieldRefCode.variant');
        Cells.Cell('fieldRefGuid.variant');
        Cells.Cell('fieldRefInt.variant');
        Cells.Cell('fieldRefText.itf');
        Observer.Expect('fieldRefText.variant', '76040');
        Observer.Expect('fieldRefCode.variant', '76040');
#if BC28PLUS
        Observer.Expect('fieldRefGuid.variant|text', 'The value "76040" can''t be evaluated into type GUID.');
        Observer.Expect('fieldRefGuid.variant|code', 'Evaluate:Argument');
        Observer.Expect('fieldRefInt.variant|text', 'The value "76040" can''t be evaluated into type Integer.');
        Observer.Expect('fieldRefInt.variant|code', 'Evaluate:Conversion');
#else
        Observer.Expect('fieldRefGuid.variant|text', 'Invalid Conversion. Source: NavVariant, Destination: NavGuid.');
        Observer.Expect('fieldRefGuid.variant|code', 'Argument');
        Observer.Expect('fieldRefInt.variant|text', 'Unable to convert from Microsoft.Dynamics.Nav.BusinessApplication.Codeunit76040 to System.Int32.');
        Observer.Expect('fieldRefInt.variant|code', 'Conversion');
#endif
        Observer.Expect('fieldRefText.itf', '76040');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_Assigned_AsFilterValue()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT UNI Texts";
    begin
        Cells.Setup(Observer);
        Cells.Cell('fieldRefSetRangeText.variant');
        Cells.Cell('fieldRefSetFilterText.variant');
        Cells.Cell('fieldRefSetRangeInt.variant');
        Cells.Cell('recSetRangeText.variant');
        Cells.Cell('recSetFilterText.variant');
        Cells.Cell('recSetRangeInt.variant');
        Observer.Expect('fieldRefSetRangeText.variant', '76040');
        Observer.Expect('fieldRefSetFilterText.variant', '76040');
#if BC28PLUS
        Observer.Expect('fieldRefSetRangeInt.variant|text', 'The value "76040" can''t be evaluated into type Integer.');
        Observer.Expect('fieldRefSetRangeInt.variant|code', 'Evaluate:Conversion');
#else
        Observer.Expect('fieldRefSetRangeInt.variant|text', 'Unable to convert from Microsoft.Dynamics.Nav.BusinessApplication.Codeunit76040 to System.Int32.');
        Observer.Expect('fieldRefSetRangeInt.variant|code', 'Conversion');
#endif
        Observer.Expect('recSetRangeText.variant', '76040');
        Observer.Expect('recSetFilterText.variant', '76040');
#if BC28PLUS
        Observer.Expect('recSetRangeInt.variant|text', 'The value "76040" can''t be evaluated into type Integer.');
        Observer.Expect('recSetRangeInt.variant|code', 'Evaluate:Conversion');
#else
        Observer.Expect('recSetRangeInt.variant|text', 'Unable to convert from Microsoft.Dynamics.Nav.BusinessApplication.Codeunit76040 to System.Int32.');
        Observer.Expect('recSetRangeInt.variant|code', 'Conversion');
#endif
        Observer.Verify();
    end;

    [MessageHandler]
    procedure TextMessage(Msg: Text[1024])
    begin
        LastMessage := Msg;
    end;
}
