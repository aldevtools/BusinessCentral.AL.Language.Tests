codeunit 99157 "DN Ref Mock Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        G: DotNet DnRefMockGraph;
        Inside: Text;

    [Test]
    procedure ByValue_Ctor_CallerGetsNewObject()
    // CLAIM: a by-value DotNet parameter assigned from a constructor call in the callee changes the caller variable, empty or held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C0(false));
        Observer.Observe('held', C0(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_FromLocal_CallerGetsLocal()
    // CLAIM: a by-value DotNet parameter assigned from a callee local leaves the caller holding that object.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C1(false));
        Observer.Observe('held', C1(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_FromParam_CallerGetsSource()
    // CLAIM: a by-value DotNet parameter assigned from a second DotNet parameter leaves the caller holding the second object.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C2(false));
        Observer.Observe('held', C2(true));
        Observer.Expect('empty', 'mock[B] source=mock[B]');
        Observer.Expect('held', 'mock[B] source=mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_AssignTwice_CallerGetsLast()
    // CLAIM: after two assignments to a by-value DotNet parameter the caller holds the last object.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C3(false));
        Observer.Observe('held', C3(true));
        Observer.Expect('empty', 'mock[C]');
        Observer.Expect('held', 'mock[C]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Clear_CallerIsNull()
    // CLAIM: Clear of a by-value DotNet parameter leaves the caller variable null.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C4(false));
        Observer.Observe('held', C4(true));
        Observer.Expect('empty', 'null');
        Observer.Expect('held', 'null');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Mutate_OnObjectOrNullError()
    // CLAIM: a member call on a by-value DotNet parameter changes the held object of the caller, and on an empty one raises and leaves it null.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C5(false));
        Observer.Observe('held', C5(true));
        Observer.Expect('empty', 'ERROR DotNetVariableNotCreated A DotNet variable has not been instantiated. Attempting to call Microsoft.Dynamics.Nav.AzureADGraphClient.MockGraphQuery.AddUser in CodeUnit DN Ref Lib Mock: AddUser after=null');
        Observer.Expect('held', 'mock[A+]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_MutateThenAssign_Caller()
    // CLAIM: a member call followed by an assignment: a held caller gets the new object, an empty one stops at the member call.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C6(false));
        Observer.Observe('held', C6(true));
        Observer.Expect('empty', 'ERROR DotNetVariableNotCreated after=null');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PassVarOn_CallerGetsNew()
    // CLAIM: a by-value DotNet parameter passed on by var and assigned there changes the first caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C7(false));
        Observer.Observe('held', C7(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PassByValueOn_CallerGetsNew()
    // CLAIM: a by-value DotNet parameter passed on by value and assigned there changes the first caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C8(false));
        Observer.Observe('held', C8(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PassOtherCodeunit_GetsNew()
    // CLAIM: a by-value DotNet parameter passed on by value to another codeunit and assigned there changes the first caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C9(false));
        Observer.Observe('held', C9(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_AssignThenError_Kept()
    // CLAIM: the caller keeps the new object when the callee raises an error after assigning a by-value DotNet parameter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C10(false));
        Observer.Observe('held', C10(true));
        Observer.Expect('empty', 'mock[B] error=boom');
        Observer.Expect('held', 'mock[B] error=boom');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Global_ChangedDuringCall()
    // CLAIM: a global passed by value already holds the new object while the callee is still running.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C11(false));
        Observer.Observe('held', C11(true));
        Observer.Expect('empty', 'inside: param=mock[B] global=mock[B] after=mock[B]');
        Observer.Expect('held', 'inside: param=mock[B] global=mock[B] after=mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_GlobalAssigned_ParamFollows()
    // CLAIM: assigning the global that was passed by value changes what the parameter holds inside the callee.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C12(false));
        Observer.Observe('held', C12(true));
        Observer.Expect('empty', 'inside: param=mock[B] global=mock[B] after=mock[B]');
        Observer.Expect('held', 'inside: param=mock[B] global=mock[B] after=mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ArrayElement_ElementChanges()
    // CLAIM: a DotNet array element passed by value gets the object assigned in the callee, and the other element stays null.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C13(false));
        Observer.Observe('held', C13(true));
        Observer.Expect('empty', 'mock[B] other=null');
        Observer.Expect('held', 'mock[B] other=null');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_TryFunction_CallerGetsNew()
    // CLAIM: a by-value DotNet parameter of a TryFunction assigned there changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C14(false));
        Observer.Observe('held', C14(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByVar_Ctor_CallerGetsNewObject()
    // CLAIM: a var DotNet parameter assigned from a constructor call changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C15(false));
        Observer.Observe('held', C15(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByVar_FromLocal_CallerGetsLocal()
    // CLAIM: a var DotNet parameter assigned from a callee local leaves the caller holding that object.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C16(false));
        Observer.Observe('held', C16(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByVar_FromParam_CallerGetsSource()
    // CLAIM: a var DotNet parameter assigned from a second parameter leaves the caller holding the second object.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C17(false));
        Observer.Observe('held', C17(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure ByVar_PassByValueOn_CallerGetsNew()
    // CLAIM: a var DotNet parameter passed on by value and assigned there changes the first caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C18(false));
        Observer.Observe('held', C18(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Event_VarPublisherByValueSub_Set()
    // CLAIM: a by-value subscriber that assigns a DotNet parameter sets the var variable of the publisher.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C19(false));
        Observer.Observe('held', C19(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Event_VarPublisherSubHelper_Set()
    // CLAIM: a by-value subscriber that passes the DotNet parameter to a by-value helper which assigns it sets the var variable of the publisher.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C20(false));
        Observer.Observe('held', C20(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Event_ByValuePublisherSub_Set()
    // CLAIM: with a by-value publisher parameter and a by-value subscriber that assigns it, the caller variable changes.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C21(false));
        Observer.Observe('held', C21(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Event_ByValuePublisherSubHelper_Set()
    // CLAIM: with a by-value publisher parameter and a subscriber helper that assigns by value, the caller variable changes.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C22(false));
        Observer.Observe('held', C22(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Event_VarPublisherVarSub_Set()
    // CLAIM: a var subscriber that assigns sets the var variable of the publisher.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C23(false));
        Observer.Observe('held', C23(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ByValue_Direct_Set()
    // CLAIM: an interface implementer that assigns a by-value DotNet parameter changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C24(false));
        Observer.Observe('held', C24(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ByValue_OtherHelper_Set()
    // CLAIM: an implementer that passes the parameter by value to another codeunit which assigns it changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C25(false));
        Observer.Observe('held', C25(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ByValue_LocalHelper_Set()
    // CLAIM: an implementer that passes the parameter by value to its own local procedure which assigns it changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C26(false));
        Observer.Observe('held', C26(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Interface_ByVar_Set()
    // CLAIM: an interface implementer that assigns a var DotNet parameter changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C27(false));
        Observer.Observe('held', C27(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Implementer_DirectCall_Set()
    // CLAIM: a direct call of a by-value interface procedure that assigns changes the caller variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C28(false));
        Observer.Observe('held', C28(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    [Test]
    procedure Implementer_LocalProcedure_Set()
    // CLAIM: a local procedure of a codeunit that implements an interface, called directly, changes its by-value DotNet argument.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', C29(false));
        Observer.Observe('held', C29(true));
        Observer.Expect('empty', 'mock[B]');
        Observer.Expect('held', 'mock[B]');
        Observer.Verify();
    end;

    local procedure PCtor(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    local procedure PFromLocal(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
        Src: DotNet DnRefMockGraph;
    begin
        Lib.Make(Src, 'B');
        Target := Src;
    end;

    local procedure PFromParam(Target: DotNet DnRefMockGraph; Source: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Target := Source;
    end;

    local procedure PTwice(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
        Src: DotNet DnRefMockGraph;
        Src2: DotNet DnRefMockGraph;
    begin
        Lib.Make(Src, 'B');
        Target := Src;
        Lib.Make(Src2, 'C');
        Target := Src2;
    end;

    local procedure PClear(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Clear(Target);
    end;

    local procedure PMutate(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Lib.AddUser(Target, '+');
    end;

    local procedure PMutateThenAssign(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Lib.AddUser(Target, '+');
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    local procedure PPassVar(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        VCtor(Target);
    end;

    local procedure PPassVal(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        PCtor(Target);
    end;

    local procedure PPassOther(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Helper.Assign(Target);
    end;

    local procedure PErr(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
        Error('boom');
    end;

    local procedure PGlobal(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
        Inside := 'param=' + Lib.Desc(Target) + ' global=' + Lib.Desc(G);
    end;

    local procedure VCtor(var Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    local procedure VFromLocal(var Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
        Src: DotNet DnRefMockGraph;
    begin
        Lib.Make(Src, 'B');
        Target := Src;
    end;

    local procedure VFromParam(var Target: DotNet DnRefMockGraph; Source: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        Target := Source;
    end;

    local procedure VPassVal(var Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Helper: Codeunit "DN Ref Mock Helper";
    begin
        PCtor(Target);
    end;

    local procedure C0(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PCtor(V);
        exit(Lib.Desc(V));
    end;

    local procedure C1(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PFromLocal(V);
        exit(Lib.Desc(V));
    end;

    local procedure C2(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Lib.Make(W, 'B');
        PFromParam(V, W);
        exit(Lib.Desc(V) + ' source=' + Lib.Desc(W));
    end;

    local procedure C3(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PTwice(V);
        exit(Lib.Desc(V));
    end;

    local procedure C4(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PClear(V);
        exit(Lib.Desc(V));
    end;

    local procedure C5(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        
        if TryMutate(V) then
            exit(Lib.Desc(V));
        ErrText := GetLastErrorCode() + ' ' + GetLastErrorText();
        exit('ERROR ' + ErrText + ' after=' + Lib.Desc(V));
    end;

    local procedure C6(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        
        if TryMutateThenAssign(V) then
            exit(Lib.Desc(V));
        ErrText := GetLastErrorCode();
        exit('ERROR ' + ErrText + ' after=' + Lib.Desc(V));
    end;

    local procedure C7(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PPassVar(V);
        exit(Lib.Desc(V));
    end;

    local procedure C8(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PPassVal(V);
        exit(Lib.Desc(V));
    end;

    local procedure C9(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        PPassOther(V);
        exit(Lib.Desc(V));
    end;

    local procedure C10(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        asserterror PErr(V);
        ErrText := GetLastErrorText();
        exit(Lib.Desc(V) + ' error=' + ErrText);
    end;

    local procedure C11(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        Clear(G);
        Inside := '';
        if Held then
            Lib.Make(G, 'A');
        PGlobal(G);
        exit('inside: ' + Inside + ' after=' + Lib.Desc(G));
    end;

    local procedure C12(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        Clear(G);
        Inside := '';
        if Held then
            Lib.Make(G, 'A');
        PAssignGlobal(G);
        exit('inside: ' + Inside + ' after=' + Lib.Desc(G));
    end;

    local procedure C13(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(Arr[1], 'A');
        PCtor(Arr[1]);
        exit(Lib.Desc(Arr[1]) + ' other=' + Lib.Desc(Arr[2]));
    end;

    local procedure C14(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        
        if TPCtor(V) then
            exit(Lib.Desc(V));
        exit('ERROR ' + GetLastErrorText());
    end;

    local procedure C15(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        VCtor(V);
        exit(Lib.Desc(V));
    end;

    local procedure C16(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        VFromLocal(V);
        exit(Lib.Desc(V));
    end;

    local procedure C17(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Lib.Make(W, 'B');
        VFromParam(V, W);
        exit(Lib.Desc(V));
    end;

    local procedure C18(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        VPassVal(V);
        exit(Lib.Desc(V));
    end;

    local procedure C19(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Pub.OnVarDirect(V);
        exit(Lib.Desc(V));
    end;

    local procedure C20(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Pub.OnVarHelper(V);
        exit(Lib.Desc(V));
    end;

    local procedure C21(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Pub.OnValDirect(V);
        exit(Lib.Desc(V));
    end;

    local procedure C22(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Pub.OnValHelper(V);
        exit(Lib.Desc(V));
    end;

    local procedure C23(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Pub.OnVarVar(V);
        exit(Lib.Desc(V));
    end;

    local procedure C24(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        IImpl := Impl;
        IImpl.Direct(V);
        exit(Lib.Desc(V));
    end;

    local procedure C25(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        IImpl := Impl;
        IImpl.HelperOther(V);
        exit(Lib.Desc(V));
    end;

    local procedure C26(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        IImpl := Impl;
        IImpl.HelperLocal(V);
        exit(Lib.Desc(V));
    end;

    local procedure C27(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        IImpl := Impl;
        IImpl.ByVar(V);
        exit(Lib.Desc(V));
    end;

    local procedure C28(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        if Held then
            Lib.Make(V, 'A');
        Impl.Direct(V);
        exit(Lib.Desc(V));
    end;

    local procedure C29(Held: Boolean): Text
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Pub: Codeunit "DN Ref Mock Pub";
        Impl: Codeunit "DN Ref Mock Impl";
        IImpl: Interface "DN Ref Mock Face";
        V: DotNet DnRefMockGraph;
        W: DotNet DnRefMockGraph;
        Arr: array[2] of DotNet DnRefMockGraph;
        ErrText: Text;
    begin
        
        exit(Impl.RunLocal(Held));
    end;

    [TryFunction]
    local procedure TryMutate(V: DotNet DnRefMockGraph)
    begin
        PMutate(V);
    end;

    [TryFunction]
    local procedure TryMutateThenAssign(V: DotNet DnRefMockGraph)
    begin
        PMutateThenAssign(V);
    end;

    [TryFunction]
    local procedure TPCtor(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
    begin
        Target := Target.MockGraphQuery();
        Lib.AddUser(Target, 'B');
    end;

    local procedure PAssignGlobal(Target: DotNet DnRefMockGraph)
    var
        Lib: Codeunit "DN Ref Mock Lib";
        Src: DotNet DnRefMockGraph;
    begin
        Lib.Make(Src, 'B');
        G := Src;
        Inside := 'param=' + Lib.Desc(Target) + ' global=' + Lib.Desc(G);
    end;

}
