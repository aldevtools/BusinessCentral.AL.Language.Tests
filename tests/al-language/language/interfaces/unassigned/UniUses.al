// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures: UniFixtures.al, "Probe Observer"
// Claims: every use that reads the value of an interface variable without an implementation raises
// "Interface not initialized" and leaves the target as it was. Passing it by var, raising an event without a
// subscriber and `is` raise nothing. The same holds for a variable that was never assigned, one that was cleared,
// an unfilled array element and a global of a SingleInstance codeunit.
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
}
