// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "WF Show" (interface), "XRS Other Row" (table 54910) of ClearSharedCodeunitWalkFacts.al;
//   self-contained objects 54930 to 54941 ("WS" objects)
// Probe: written against BC 27.5, 28.5 and 29.0 on Linux (al-runner issue 9512), observed first, then asserted.
// singleinstance-shared-on-purpose: the subject is ClearAll() run by a test codeunit other than the one that holds the session ("WS Other Test" holds the sale tree and so reaches "WS Sess" too).
// Facts: call shapes of ClearAll() over the tree of ClearSharedCodeunitWalkFacts.al (C12), copied here as "WS" objects so that this file
//   owns its SingleInstance session. The test codeunit holds Sale (plain), Sale holds Front (plain), Front holds two Stacks (plain) and the
//   session "WS Sess" (SingleInstance); the session holds Sale, Front and a view ("WS View"). The test's Sale handle is the session's own
//   instance. Every test writes the tree (Sale, the session's own Integer, the session's view = 7), changes ONE fact of C12 (who runs
//   ClearAll(), and from which frame) and reads every holder afterwards. State texts: Sale[N|Ready|Front[N|Ready|Stack|Stack|Touches]],
//   View[N|Tag] (0 and empty after a reset), Sess[N|Started|Touches]. Each test starts with Setup(), which makes the session's Front and
//   view fresh (see ClearSharedCodeunitWalkFacts.al).
//   Measured on BC 27.5, 28.5 and 29.0, the same on all three:
//   - The C12 reading holds for every call shape below: the test's Sale and the owner's Sale (one instance) are reset in place, the
//     session's view keeps View[7|t], the session keeps Sess[4|Yes|1].
//     ClearAll() in OnRun of a plain codeunit started by Owner.Run() (Run_PlainOwner_Variable, Run returns Yes); in OnRun of a TableNo
//     codeunit started by Owner.Run(Rec) (Run_TableNoOwner_Variable); in a procedure called through an Interface variable
//     (Iface_OwnerProcedure); in a procedure with an Integer parameter (Owner_IntegerParameter: the parameter still reads 5 after
//     ClearAll()); in an owner procedure called by a test helper without parameters (Helper_NoParameter_CallsOwner); in the test codeunit
//     itself from the inner one of two nested helpers (Helper_TwoNested_InnerClearAll).
//   - [TryFunction] helpers that run ClearAll(): the tree is reset whether the result is used (Try_ResultUsed, Yes) or not
//     (Try_ResultNotUsed). A TryFunction that raises Error after ClearAll() returns No (error text 'after clearall', code Dialog) and the
//     reset stays (Try_FailsAfterClearAll).
//   - A helper with a codeunit parameter that holds the sale, by value or by var (Helper_SaleParameter_ByValue, _ByVar), or Front
//     (Helper_FrontParameter_ByValue): ClearAll() in the helper resets the instance, so the parameter reads the reset state; a write
//     through the parameter shows in the test's Sale (one instance); the session's view keeps its state.
//   - Codeunit.Run(Codeunit::"WS Run Owner") makes an instance of its own: the owner variable that took the sale and the test's Sale
//     keep their state, only that instance's OnRun runs ClearAll() (Run_PlainOwner_ById_OtherInstance, Run returns Yes).
//   - ClearAll() in the OnRun of the SingleInstance session itself, started by Codeunit.Run(Codeunit::"WS Run Sess") or by the variable's
//     Run(): the session is reset (Sess[0|No]), its view is reset (View[0|]) and the sale tree is reset (Run_Session_ById,
//     Run_Session_Variable).
//   - Unwritten tree (a test ClearAll() reset the shared tree, nothing wrote the tree since, then ClearAll() in an owner; the session's
//     own state and view are written after the first ClearAll()): the owners plain (Unwritten_PlainOwner), Normal, TableNo (Run(Rec)),
//     report and test codeunit ("WS Other Test"), and a second ClearAll() in the test itself all read as for a written tree: the tree
//     stays reset, the session's view keeps View[7|t] and the session keeps Sess[4|Yes|1].
//   Not measured (a runner must refuse these): Codeunit.Run(Codeunit::X, Rec) of a TableNo codeunit by id, ClearAll() from an event subscriber or a trigger of a table or page, a TryFunction with parameters, ClearAll() in a
//   helper called from a handler function, other kinds of global in the nodes (Record, List, Dictionary, JsonObject), a session
//   that implements an interface, Codeunit.Run on a Normal-subtype or report owner.
// BC versions: 27, 28, 29

codeunit 54930 "WS View" implements "WF Show"
{
    var
        N: Integer;
        Tag: Text;

    procedure Dirty(NewN: Integer)
    begin
        N := NewN;
        Tag := 't';
    end;

    procedure Bump()
    begin
        N += 1;
    end;

    procedure Show(): Text
    begin
        exit(State());
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('View[%1|%2]', N, Tag));
    end;
}

codeunit 54931 "WS Stack"
{
    var
        V: Codeunit "WS View";
        N: Integer;

    procedure Dirty()
    begin
        N := 3;
    end;

    procedure Bump()
    begin
        N += 1;
    end;

    procedure DirtyView(NewN: Integer)
    begin
        V.Dirty(NewN);
    end;

    procedure SetView(ViewIn: Codeunit "WS View")
    begin
        V := ViewIn;
    end;

    procedure GetView(var ViewOut: Codeunit "WS View")
    begin
        ViewOut := V;
    end;

    procedure BumpView()
    begin
        V.Bump();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('Stack[%1]', N));
    end;

    procedure ViewState(): Text
    begin
        exit(V.State());
    end;
}

codeunit 54932 "WS Front"
{
    var
        Sess: Codeunit "WS Sess";
        StackA: Codeunit "WS Stack";
        StackB: Codeunit "WS Stack";
        V: Codeunit "WS View";
        N: Integer;
        Ready: Boolean;

    procedure Init()
    begin
        Ready := true;
    end;

    procedure Hook()
    begin
        Sess.Touch();
    end;

    procedure Dirty()
    begin
        N := 9;
        StackA.Dirty();
        StackB.Dirty();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('Front[%1|%2|%3|%4|%5]', N, Ready, StackA.State(), StackB.State(), Sess.Touched()));
    end;

    procedure SetView(ViewIn: Codeunit "WS View")
    begin
        V := ViewIn;
    end;

    procedure DirtyView(NewN: Integer)
    begin
        V.Dirty(NewN);
    end;

    procedure BumpView()
    begin
        V.Bump();
    end;

    procedure ViewState(): Text
    begin
        exit(V.State());
    end;

    procedure DirtyStackViews(NewA: Integer; NewB: Integer)
    begin
        StackA.DirtyView(NewA);
        StackB.DirtyView(NewB);
    end;

    procedure StackViewStates(): Text
    begin
        exit(StrSubstNo('%1 %2', StackA.ViewState(), StackB.ViewState()));
    end;

    procedure ShareStackView()
    var
        Shared: Codeunit "WS View";
    begin
        StackA.GetView(Shared);
        StackB.SetView(Shared);
    end;

    procedure BumpStackAView()
    begin
        StackA.BumpView();
    end;

    procedure AliasStacks()
    begin
        StackB := StackA;
    end;

    procedure BumpStackA()
    begin
        StackA.Bump();
    end;

    procedure StackStates(): Text
    begin
        exit(StrSubstNo('%1 %2 %3 %4', StackA.State(), StackB.State(), StackA.ViewState(), StackB.ViewState()));
    end;
}

codeunit 54933 "WS Sale"
{
    var
        Front: Codeunit "WS Front";
        V: Codeunit "WS View";
        N: Integer;
        Ready: Boolean;

    procedure InitNew(FrontIn: Codeunit "WS Front")
    begin
        Ready := true;
        Front := FrontIn;
    end;

    procedure Dirty()
    begin
        N := 1;
        Front.Dirty();
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('Sale[%1|%2|%3]', N, Ready, Front.State()));
    end;

    procedure DirtyView(NewN: Integer)
    begin
        V.Dirty(NewN);
    end;

    procedure BumpView()
    begin
        V.Bump();
    end;

    procedure ViewState(): Text
    begin
        exit(V.State());
    end;
}

codeunit 54934 "WS Sess"
{
    SingleInstance = true;

    var
        Sale: Codeunit "WS Sale";
        Front: Codeunit "WS Front";
        View: Codeunit "WS View";
        Shown: Interface "WF Show";
        N: Integer;
        Started: Boolean;
        Touches: Integer;

    // ClearAll() keeps the codeunit links of a reset instance (a handle still points at the same instance), so the nodes the cells
    // change are made fresh here: every test starts from a tree with no link left over from the test before it.
    procedure Construct()
    begin
        ClearAll();
        Clear(Front);
        Clear(View);
        Clear(Shown);
        Front.Init();
        Front.Hook();
        Started := true;
    end;

    procedure ClearInside()
    begin
        ClearAll();
    end;

    procedure Start()
    begin
        Clear(Sale);
        Sale.InitNew(Front);
    end;

    procedure GetSale(var SaleOut: Codeunit "WS Sale")
    begin
        SaleOut := Sale;
    end;

    procedure GetFront(var FrontOut: Codeunit "WS Front")
    begin
        FrontOut := Front;
    end;

    procedure GetView(var ViewOut: Codeunit "WS View")
    begin
        ViewOut := View;
    end;

    procedure TakeView(ViewIn: Codeunit "WS View")
    begin
        View := ViewIn;
    end;

    procedure GiveViewToFront()
    begin
        Front.SetView(View);
    end;

    procedure Touch()
    begin
        Touches += 1;
    end;

    procedure Touched(): Integer
    begin
        exit(Touches);
    end;

    procedure Dirty()
    begin
        N := 4;
    end;

    procedure DirtyView(NewN: Integer)
    begin
        View.Dirty(NewN);
    end;

    procedure BumpView()
    begin
        View.Bump();
    end;

    procedure ViewState(): Text
    begin
        exit(View.State());
    end;

    procedure BindShown(NewN: Integer)
    var
        Fresh: Codeunit "WS View";
    begin
        Fresh.Dirty(NewN);
        Shown := Fresh;
    end;

    procedure ShownText(): Text
    begin
        exit(StrSubstNo('%1 is %2', Shown.Show(), Shown is "WF Show"));
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('Sess[%1|%2|%3]', N, Started, Touches));
    end;
}


interface "WS Clear Owner"
{
    procedure ClearGlobals();
}

// ClearAll() in OnRun, in a procedure, and in a procedure with an Integer parameter; implements the interface.
codeunit 54935 "WS Run Owner" implements "WS Clear Owner"
{
    var
        Sale: Codeunit "WS Sale";

    trigger OnRun()
    begin
        ClearAll();
    end;

    procedure Take(SaleIn: Codeunit "WS Sale")
    begin
        Sale := SaleIn;
    end;

    procedure ClearGlobals()
    begin
        ClearAll();
    end;

    procedure ClearWithInt(Param: Integer): Integer
    begin
        ClearAll();
        exit(Param);
    end;

    procedure SaleState(): Text
    begin
        exit(Sale.State());
    end;
}

codeunit 54936 "WS Run TableNo Owner"
{
    TableNo = "XRS Other Row";

    var
        Sale: Codeunit "WS Sale";

    trigger OnRun()
    begin
        ClearAll();
    end;

    procedure Take(SaleIn: Codeunit "WS Sale")
    begin
        Sale := SaleIn;
    end;

    procedure SaleState(): Text
    begin
        exit(Sale.State());
    end;
}

// A session of its own whose OnRun runs ClearAll(): started by Codeunit.Run(Codeunit::"WS Run Sess") or by the variable.
codeunit 54937 "WS Run Sess"
{
    SingleInstance = true;

    var
        Sale: Codeunit "WS Sale";
        Front: Codeunit "WS Front";
        View: Codeunit "WS View";
        N: Integer;
        Started: Boolean;

    trigger OnRun()
    begin
        ClearAll();
    end;

    procedure Construct()
    begin
        ClearAll();
        Clear(Front);
        Clear(View);
        Front.Init();
        Front.Hook();
        Started := true;
    end;

    procedure Start()
    begin
        Clear(Sale);
        Sale.InitNew(Front);
    end;

    procedure GetSale(var SaleOut: Codeunit "WS Sale")
    begin
        SaleOut := Sale;
    end;

    procedure Dirty()
    begin
        N := 4;
    end;

    procedure DirtyView(NewN: Integer)
    begin
        View.Dirty(NewN);
    end;

    procedure ViewState(): Text
    begin
        exit(View.State());
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('Sess[%1|%2]', N, Started));
    end;
}

codeunit 54938 "WS Normal Owner"
{
    Subtype = Normal;

    var
        Sale: Codeunit "WS Sale";

    procedure Take(SaleIn: Codeunit "WS Sale")
    begin
        Sale := SaleIn;
    end;

    procedure ClearGlobals()
    begin
        ClearAll();
    end;

    procedure SaleState(): Text
    begin
        exit(Sale.State());
    end;
}

report 54939 "WS Report Owner"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    var
        Sale: Codeunit "WS Sale";

    procedure Take(SaleIn: Codeunit "WS Sale")
    begin
        Sale := SaleIn;
    end;

    procedure ClearGlobals()
    begin
        ClearAll();
    end;

    procedure SaleState(): Text
    begin
        exit(Sale.State());
    end;
}

// A test codeunit used as a variable by another test codeunit (it has no tests): it holds the sale, and a view and a root of the
// ClearSharedCodeunitWalkFactsNested.al tree.
codeunit 54940 "WS Other Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Sale: Codeunit "WS Sale";
        HeldView: Codeunit "WF View";
        HeldRoot: Codeunit "WF Holder";

    procedure Take(SaleIn: Codeunit "WS Sale")
    begin
        Sale := SaleIn;
    end;

    procedure ClearGlobals()
    begin
        ClearAll();
    end;

    procedure SaleState(): Text
    begin
        exit(Sale.State());
    end;

    procedure TakeView(ViewIn: Codeunit "WF View")
    begin
        HeldView := ViewIn;
    end;

    procedure TakeRoot(RootIn: Codeunit "WF Holder")
    begin
        HeldRoot := RootIn;
    end;

    procedure ViewState(): Text
    begin
        exit(HeldView.State());
    end;

    procedure RootN(): Integer
    begin
        exit(HeldRoot.GetN());
    end;

    procedure RootViewState(): Text
    begin
        exit(HeldRoot.VState());
    end;
}

codeunit 54941 "WS Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Sess: Codeunit "WS Sess";
        RunSess: Codeunit "WS Run Sess";
        Sale: Codeunit "WS Sale";
        OwnerG: Codeunit "WS Run Owner";

    local procedure Setup()
    begin
        Sess.Construct();
        Sess.Start();
        Sess.GetSale(Sale);
    end;

    local procedure SetupRunSess()
    begin
        Sess.Construct();
        RunSess.Construct();
        RunSess.Start();
        RunSess.GetSale(Sale);
    end;

    // The C12 tree, written: the sale, the session's own state and the session's view.
    local procedure Dirty()
    begin
        Sale.Dirty();
        Sess.Dirty();
        Sess.DirtyView(7);
    end;

    local procedure ReadBase(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('test sale', Sale.State());
        Observer.Observe('sess view', Sess.ViewState());
        Observer.Observe('sess', Sess.State());
    end;

    local procedure ReadRunSess(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('test sale', Sale.State());
        Observer.Observe('run sess view', RunSess.ViewState());
        Observer.Observe('run sess', RunSess.State());
    end;

    // ---- Shape 1: ClearAll() in OnRun of a plain codeunit, started by Run() or by Codeunit.Run(id).

    [Test]
    procedure Run_PlainOwner_Variable()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run Owner";
        Ok: Boolean;
    begin
        Setup();
        Dirty();
        Owner.Take(Sale);
        Ok := Owner.Run();
        Observer.Observe('run', Format(Ok));
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('run', 'Yes');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    // Codeunit.Run(id) makes its own instance: the owner variable that took the sale is not the one that runs.
    [Test]
    procedure Run_PlainOwner_ById_OtherInstance()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run Owner";
        Ok: Boolean;
    begin
        Setup();
        Dirty();
        Owner.Take(Sale);
        Ok := Codeunit.Run(Codeunit::"WS Run Owner");
        Observer.Observe('run', Format(Ok));
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('run', 'Yes');
        Observer.Expect('test sale', 'Sale[1|Yes|Front[9|Yes|Stack[3]|Stack[3]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[1|Yes|Front[9|Yes|Stack[3]|Stack[3]|1]]');
        Observer.Verify();
    end;

    // ---- Shape 2: the same with a TableNo codeunit, Run(Rec).

    [Test]
    procedure Run_TableNoOwner_Variable()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run TableNo Owner";
        Rec: Record "XRS Other Row";
        Ok: Boolean;
    begin
        Setup();
        Dirty();
        Owner.Take(Sale);
        Ok := Owner.Run(Rec);
        Observer.Observe('run', Format(Ok));
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('run', 'Yes');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    // ---- Shape 3: Codeunit.Run on the SingleInstance session itself, OnRun runs ClearAll().

    [Test]
    procedure Run_Session_ById()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        SetupRunSess();
        Sale.Dirty();
        RunSess.Dirty();
        RunSess.DirtyView(7);
        ReadRunSess(Observer);
        Ok := Codeunit.Run(Codeunit::"WS Run Sess");
        Observer.Observe('run', Format(Ok));
        ReadRunSess(Observer);
        Observer.Expect('test sale', 'Sale[1|Yes|Front[9|Yes|Stack[3]|Stack[3]|2]]');
        Observer.Expect('run sess view', 'View[7|t]');
        Observer.Expect('run sess', 'Sess[4|Yes]');
        Observer.Expect('run', 'Yes');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|2]]');
        Observer.Expect('run sess view', 'View[0|]');
        Observer.Expect('run sess', 'Sess[0|No]');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Session_Variable()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        SetupRunSess();
        Sale.Dirty();
        RunSess.Dirty();
        RunSess.DirtyView(7);
        Ok := RunSess.Run();
        Observer.Observe('run', Format(Ok));
        ReadRunSess(Observer);
        Observer.Expect('run', 'Yes');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|2]]');
        Observer.Expect('run sess view', 'View[0|]');
        Observer.Expect('run sess', 'Sess[0|No]');
        Observer.Verify();
    end;

    // ---- Shape 4: the owner's procedure called through an Interface variable.

    [Test]
    procedure Iface_OwnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run Owner";
        Owned: Interface "WS Clear Owner";
    begin
        Setup();
        Dirty();
        Owner.Take(Sale);
        Owned := Owner;
        Owned.ClearGlobals();
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    // ---- Shape 5: the owner's procedure has an Integer parameter (by value).

    [Test]
    procedure Owner_IntegerParameter()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run Owner";
        Returned: Integer;
    begin
        Setup();
        Dirty();
        Owner.Take(Sale);
        Returned := Owner.ClearWithInt(5);
        Observer.Observe('returned parameter', Format(Returned));
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('returned parameter', '5');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    // ---- Shape 6: a test helper without parameters calls the owner (two frames above the test method).

    local procedure HelperToOwner()
    begin
        OwnerG.Take(Sale);
        OwnerG.ClearGlobals();
    end;

    [Test]
    procedure Helper_NoParameter_CallsOwner()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clear(OwnerG);
        Setup();
        Dirty();
        HelperToOwner();
        ReadBase(Observer);
        Observer.Observe('owner sale', OwnerG.SaleState());
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    // ---- Shape 7: two nested test helpers, ClearAll() in the inner one (the test codeunit is the owner).

    local procedure Inner()
    begin
        ClearAll();
    end;

    local procedure Outer()
    begin
        Inner();
    end;

    [Test]
    procedure Helper_TwoNested_InnerClearAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Dirty();
        Outer();
        ReadBase(Observer);
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Verify();
    end;

    // ---- Shape 8: a TryFunction helper runs ClearAll(), its result used or not used, or it fails after it.

    [TryFunction]
    local procedure TryClear()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryClearThenError()
    begin
        ClearAll();
        Error('after clearall');
    end;

    [Test]
    procedure Try_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Setup();
        Dirty();
        Ok := TryClear();
        Observer.Observe('try result', Format(Ok));
        ReadBase(Observer);
        Observer.Expect('try result', 'Yes');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Verify();
    end;

    [Test]
    procedure Try_ResultNotUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Dirty();
        TryClear();
        ReadBase(Observer);
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Verify();
    end;

    [Test]
    procedure Try_FailsAfterClearAll()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Setup();
        Dirty();
        Ok := TryClearThenError();
        Observer.Observe('try result', Format(Ok));
        Observer.ObserveError('try error');
        ReadBase(Observer);
        Observer.Expect('try result', 'No');
        Observer.Expect('try error|text', 'after clearall');
        Observer.Expect('try error|code', 'Dialog');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Verify();
    end;

    // ---- Shape 9: a helper with a codeunit parameter that holds the sale (by value, by var) or Front, ClearAll() in the helper.

    local procedure ClearWithSaleByValue(SaleIn: Codeunit "WS Sale"; var Observer: Codeunit "Probe Observer")
    begin
        ClearAll();
        Observer.Observe('param sale', SaleIn.State());
        Observer.Observe('test sale', Sale.State());
        SaleIn.Dirty();
        Observer.Observe('test sale after write via param', Sale.State());
    end;

    local procedure ClearWithSaleByVar(var SaleIn: Codeunit "WS Sale"; var Observer: Codeunit "Probe Observer")
    begin
        ClearAll();
        Observer.Observe('param sale', SaleIn.State());
        Observer.Observe('test sale', Sale.State());
        SaleIn.Dirty();
        Observer.Observe('test sale after write via param', Sale.State());
    end;

    local procedure ClearWithFrontByValue(FrontIn: Codeunit "WS Front"; var Observer: Codeunit "Probe Observer")
    begin
        ClearAll();
        Observer.Observe('param front', FrontIn.State());
        Observer.Observe('test sale', Sale.State());
        FrontIn.Dirty();
        Observer.Observe('test sale after write via param', Sale.State());
    end;

    [Test]
    procedure Helper_SaleParameter_ByValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Dirty();
        ClearWithSaleByValue(Sale, Observer);
        Observer.Observe('sess view', Sess.ViewState());
        Observer.Expect('param sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale after write via param', 'Sale[1|No|Front[9|No|Stack[3]|Stack[3]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Verify();
    end;

    [Test]
    procedure Helper_SaleParameter_ByVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Dirty();
        ClearWithSaleByVar(Sale, Observer);
        Observer.Observe('sess view', Sess.ViewState());
        Observer.Expect('param sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale after write via param', 'Sale[1|No|Front[9|No|Stack[3]|Stack[3]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Verify();
    end;

    // The parameter holds a node below the sale (Front), taken from the session.
    [Test]
    procedure Helper_FrontParameter_ByValue()
    var
        Observer: Codeunit "Probe Observer";
        Fr: Codeunit "WS Front";
    begin
        Setup();
        Dirty();
        Sess.GetFront(Fr);
        ClearWithFrontByValue(Fr, Observer);
        Observer.Observe('sess view', Sess.ViewState());
        Observer.Expect('param front', 'Front[0|No|Stack[0]|Stack[0]|1]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale after write via param', 'Sale[0|No|Front[9|No|Stack[3]|Stack[3]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Verify();
    end;

    // ---- Shape 17: a shared tree that a test ClearAll() reset and nothing wrote since, then ClearAll() in each kind of owner.

    local procedure ResetFirst(var Observer: Codeunit "Probe Observer")
    begin
        ClearAll();
        Sess.Dirty();
        Sess.DirtyView(7);
        Observer.Observe('after test clearall, test sale', Sale.State());
    end;

    [Test]
    procedure Unwritten_PlainOwner()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run Owner";
    begin
        Setup();
        ResetFirst(Observer);
        Owner.Take(Sale);
        Owner.ClearGlobals();
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('after test clearall, test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    [Test]
    procedure Unwritten_NormalOwner()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Normal Owner";
    begin
        Setup();
        ResetFirst(Observer);
        Owner.Take(Sale);
        Owner.ClearGlobals();
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('after test clearall, test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    [Test]
    procedure Unwritten_TableNoOwner()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Run TableNo Owner";
        Rec: Record "XRS Other Row";
        Ok: Boolean;
    begin
        Setup();
        ResetFirst(Observer);
        Owner.Take(Sale);
        Ok := Owner.Run(Rec);
        Observer.Observe('run', Format(Ok));
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('after test clearall, test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('run', 'Yes');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    [Test]
    procedure Unwritten_ReportOwner()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Report "WS Report Owner";
    begin
        Setup();
        ResetFirst(Observer);
        Owner.Take(Sale);
        Owner.ClearGlobals();
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('after test clearall, test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    [Test]
    procedure Unwritten_TestOwner()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Other Test";
    begin
        Setup();
        ResetFirst(Observer);
        Owner.Take(Sale);
        Owner.ClearGlobals();
        ReadBase(Observer);
        Observer.Observe('owner sale', Owner.SaleState());
        Observer.Expect('after test clearall, test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Expect('owner sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Verify();
    end;

    // The test itself runs ClearAll() a second time.
    [Test]
    procedure Unwritten_TestClearAllTwice()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        ResetFirst(Observer);
        ClearAll();
        ReadBase(Observer);
        Observer.Expect('after test clearall, test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('test sale', 'Sale[0|No|Front[0|No|Stack[0]|Stack[0]|1]]');
        Observer.Expect('sess view', 'View[7|t]');
        Observer.Expect('sess', 'Sess[4|Yes|1]');
        Observer.Verify();
    end;
}
