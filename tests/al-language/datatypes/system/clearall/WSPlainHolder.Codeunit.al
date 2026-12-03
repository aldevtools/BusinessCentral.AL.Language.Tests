// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "WF View", "WF Holder" and the interface "WF Show" of ClearSharedCodeunitWalkFacts.al and
//   ClearSharedCodeunitWalkFactsNested.al; "WS Other Test" (codeunit 54940, a test codeunit used as a variable) of ClearSharedCodeunitWalkShapesCall.al;
//   self-contained objects 54942 to 54946 ("WS" objects)
// Probe: written against BC 27.5, 28.5 and 29.0 on Linux (al-runner issue 9512), observed first, then asserted.
// Facts: holders of a node that ClearAll() reaches, other than the ones of ClearSharedCodeunitWalkFactsNested.al (C9: the tree of the test
//   codeunit's global A ("WF Holder", a plain root nobody else holds) with its nested view "WF View"; here the view is 5 and the root's
//   Integer is 1 before ClearAll()). Every test writes the tree, adds ONE extra holder of the view (or of the root) and reads it after
//   ClearAll() in the test codeunit. State texts: View[N|Tag] (0 and empty after a reset).
//   Measured on BC 27.5, 28.5 and 29.0, the same on all three:
//   - ClearAll() in a helper of the test codeunit, a helper local holds the view as a Codeunit (Helper_CodeunitLocal_HoldsNested) or as an
//     Interface (Helper_InterfaceLocal_HoldsNested, still bound, "is" Yes), or a test-method local holds it
//     (TestLocal_HoldsNested_ClearAllInHelper): the view is reset in place, the holder reads View[0|], the root's Integer reads 0; a write
//     through a Codeunit holder shows through the root (View[1|]).
//   - The view held by a Variant local (Local_Variant_HoldsNested), a List of Interface local (Local_ListOfInterface_HoldsNested), a
//     Dictionary of Interface local (Local_DictionaryOfInterface_HoldsNested) or an array of Codeunit local (Local_Array_HoldsNested):
//     the view is reset in place and the holder reads View[0|]. The List and the Dictionary keep their entry (Count 1, locals are not
//     cleared); a write through the Variant or the array shows through the root.
//   - The view held by a Codeunit global of a plain codeunit (PlainCodeunitGlobal_HoldsNested), by a global of another test codeunit that
//     is not running (OtherTestCodeunit_HoldsNested), or by a Variant global of a SingleInstance codeunit
//     (VariantGlobalSingleInstance_HoldsNested): reset in place, the holder reads View[0|]. The ROOT held by a Codeunit global of a plain
//     codeunit (PlainCodeunitGlobal_HoldsRoot), of another test codeunit (OtherTestCodeunit_HoldsRoot) or by a Variant global of a
//     SingleInstance codeunit (VariantGlobalSingleInstance_HoldsRoot): the holder's root reads 0 and View[0|] (one instance).
//   - A plain owner (not a test codeunit, not the session) whose List, Dictionary or Variant global holds the view runs ClearAll()
//     in itself: the container is empty afterwards (count 0). When A's own view is in the container (reached, OwnerList_HoldsReachedNode,
//     OwnerDictionary_..., OwnerVariant_...), a test local that also holds it reads View[0|] and a write through the local shows
//     through A (View[1|]). When the container holds a fresh node that A does not reach (OwnerList_HoldsUnreachedNode, ..., only the
//     container and the test local hold it), the local keeps View[5|t].
//   - An Interface global that nothing else holds (bound inside a helper), ClearAll() in the test codeunit
//     (TestOwner_InterfaceGlobal_Unshared) or in a plain owner (PlainOwner_InterfaceGlobal_Unshared): the binding is kept ("is" Yes) and
//     the node reads View[0|]; with a test local also holding the node (TestOwner_InterfaceGlobal_AlsoHeldByLocal) the same, the local
//     reads View[0|].
//   Not measured (a runner must refuse these): Dictionary.Get(Key, var Value) with an Interface value (the call shape of an earlier draft
//   ended the session of BC 28.5, "hub connection closed", twice in a row; the cells use Value := Dictionary.Get(Key)), a node with
//   temporary records or other global kinds than Integer, Text and codeunit links, an owner whose container holds a node that is also held by a SingleInstance codeunit, a Dictionary or a List of Codeunit (the cells
//   use Interface values).
// BC versions: 27, 28, 29

codeunit 54942 "WS Plain Holder"
{
    var
        V: Codeunit "WF View";
        R: Codeunit "WF Holder";

    procedure TakeView(ViewIn: Codeunit "WF View")
    begin
        V := ViewIn;
    end;

    procedure TakeRoot(RootIn: Codeunit "WF Holder")
    begin
        R := RootIn;
    end;

    procedure ViewState(): Text
    begin
        exit(V.State());
    end;

    procedure Bump()
    begin
        V.Bump();
    end;

    procedure RootN(): Integer
    begin
        exit(R.GetN());
    end;

    procedure RootViewState(): Text
    begin
        exit(R.VState());
    end;
}

// A Variant global of a SingleInstance codeunit: holds a root or a nested node taken from the test codeunit.
codeunit 54943 "WS Variant SI"
{
    SingleInstance = true;

    var
        Held: Variant;

    procedure Take(Value: Variant)
    begin
        Held := Value;
    end;

    procedure Forget()
    begin
        Clear(Held);
    end;

    procedure RootN(): Integer
    var
        Root: Codeunit "WF Holder";
    begin
        Root := Held;
        exit(Root.GetN());
    end;

    procedure RootViewState(): Text
    var
        Root: Codeunit "WF Holder";
    begin
        Root := Held;
        exit(Root.VState());
    end;

    procedure ViewState(): Text
    var
        View: Codeunit "WF View";
    begin
        View := Held;
        exit(View.State());
    end;
}

// A plain owner whose List, Dictionary or Variant global holds a node, and which runs ClearAll() in itself. Kind 1 = List, 2 = Dictionary, 3 = Variant.
codeunit 54944 "WS Holder Owner"
{
    var
        A: Codeunit "WF Holder";
        L: List of [Interface "WF Show"];
        D: Dictionary of [Text, Interface "WF Show"];
        Vt: Variant;

    local procedure Store(Kind: Integer; View: Codeunit "WF View")
    var
        Shown: Interface "WF Show";
    begin
        case Kind of
            1:
                begin
                    Shown := View;
                    L.Add(Shown);
                end;
            2:
                begin
                    Shown := View;
                    D.Add('k', Shown);
                end;
            3:
                Vt := View;
        end;
    end;

    // The node is A's own view (A holds it) and is also given to the test.
    procedure FillReached(Kind: Integer; var ViewOut: Codeunit "WF View")
    var
        View: Codeunit "WF View";
    begin
        A.SetN(1);
        A.DirtyV(5);
        A.GetV(View);
        Store(Kind, View);
        ViewOut := View;
    end;

    // The node is a fresh one that only the container and the test hold; A does not reach it.
    procedure FillUnreached(Kind: Integer; var ViewOut: Codeunit "WF View")
    var
        View: Codeunit "WF View";
    begin
        A.SetN(1);
        View.Dirty(5);
        Store(Kind, View);
        ViewOut := View;
    end;

    procedure ClearGlobals()
    begin
        ClearAll();
    end;

    procedure HolderCount(Kind: Integer): Integer
    begin
        case Kind of
            1:
                exit(L.Count());
            2:
                exit(D.Count());
            3:
                if Vt.IsCodeunit() then
                    exit(1);
        end;
        exit(0);
    end;

    procedure AState(): Text
    begin
        exit(StrSubstNo('A[%1|%2]', A.GetN(), A.VState()));
    end;
}

// A plain owner with an Interface global.
codeunit 54945 "WS Iface Owner"
{
    var
        Shown: Interface "WF Show";
        Seen: Text;

    procedure Bind(NewN: Integer)
    var
        Fresh: Codeunit "WF View";
    begin
        Fresh.Dirty(NewN);
        Shown := Fresh;
    end;

    procedure ClearGlobals()
    begin
        ClearAll();
    end;

    [TryFunction]
    local procedure TryShow()
    begin
        Seen := Shown.Show();
    end;

    procedure ShownText(): Text
    var
        Ok: Boolean;
    begin
        Seen := '';
        Ok := TryShow();
        if Ok then
            exit(StrSubstNo('%1 is %2', Seen, Shown is "WF Show"));
        exit(StrSubstNo('no call: %1', GetLastErrorText()));
    end;
}

codeunit 54946 "WS Holder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        A: Codeunit "WF Holder";
        Shown: Interface "WF Show";
        ShowResult: Text;

    local procedure Prepare()
    begin
        Clear(A);
        A.SetN(1);
        A.DirtyV(5);
    end;

    // ---- Shapes 10 and 11: ClearAll() in a helper of the test codeunit, a helper local or a test-method local holds the nested node.

    local procedure ClearWithCodeunitLocal(var Observer: Codeunit "Probe Observer")
    var
        Y: Codeunit "WF View";
    begin
        A.GetV(Y);
        Observer.Observe('pre local', Y.State());
        ClearAll();
        Observer.Observe('post local', Y.State());
        Observer.Observe('post root view', A.VState());
        Y.Bump();
        Observer.Observe('bump via local, root view', A.VState());
    end;

    local procedure BindToNested(var ShownOut: Interface "WF Show")
    var
        Y: Codeunit "WF View";
    begin
        A.GetV(Y);
        ShownOut := Y;
    end;

    local procedure ClearWithInterfaceLocal(var Observer: Codeunit "Probe Observer")
    var
        Held: Interface "WF Show";
    begin
        BindToNested(Held);
        Observer.Observe('pre iface', Held.Show());
        ClearAll();
        Observer.Observe('post iface', Held.Show());
        Observer.Observe('post root view', A.VState());
        Observer.Observe('post iface is', Format(Held is "WF Show"));
    end;

    local procedure JustClearAll()
    begin
        ClearAll();
    end;

    [Test]
    procedure Helper_CodeunitLocal_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare();
        ClearWithCodeunitLocal(Observer);
        Observer.Observe('post root N', Format(A.GetN()));
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('post local', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('bump via local, root view', 'View[1|]');
        Observer.Expect('post root N', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Helper_InterfaceLocal_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Prepare();
        ClearWithInterfaceLocal(Observer);
        Observer.Observe('post root N', Format(A.GetN()));
        Observer.Expect('pre iface', 'View[5|t]');
        Observer.Expect('post iface', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('post iface is', 'Yes');
        Observer.Expect('post root N', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TestLocal_HoldsNested_ClearAllInHelper()
    var
        Observer: Codeunit "Probe Observer";
        Y: Codeunit "WF View";
    begin
        Prepare();
        A.GetV(Y);
        Observer.Observe('pre local', Y.State());
        JustClearAll();
        Observer.Observe('post local', Y.State());
        Observer.Observe('post root view', A.VState());
        Observer.Observe('post root N', Format(A.GetN()));
        Y.Bump();
        Observer.Observe('bump via local, root view', A.VState());
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('post local', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('post root N', '0');
        Observer.Expect('bump via local, root view', 'View[1|]');
        Observer.Verify();
    end;

    // ---- Shape 12: the nested node is held by a Variant, a List of Interface, a Dictionary of Interface or an array, all test-method locals.

    local procedure FillVariant(var Held: Variant)
    var
        Y: Codeunit "WF View";
    begin
        A.GetV(Y);
        Held := Y;
    end;

    local procedure FillList(var Held: List of [Interface "WF Show"])
    var
        Y: Codeunit "WF View";
        ViaInterface: Interface "WF Show";
    begin
        A.GetV(Y);
        ViaInterface := Y;
        Held.Add(ViaInterface);
    end;

    local procedure FillDictionary(var Held: Dictionary of [Text, Interface "WF Show"])
    var
        Y: Codeunit "WF View";
        ViaInterface: Interface "WF Show";
    begin
        A.GetV(Y);
        ViaInterface := Y;
        Held.Add('k', ViaInterface);
    end;

    local procedure FillArray(var Held: array[2] of Codeunit "WF View")
    begin
        A.GetV(Held[1]);
    end;

    [Test]
    procedure Local_Variant_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        Back: Codeunit "WF View";
    begin
        Prepare();
        FillVariant(Held);
        Back := Held;
        Observer.Observe('pre variant', Back.State());
        ClearAll();
        Back := Held;
        Observer.Observe('post variant', Back.State());
        Observer.Observe('post root view', A.VState());
        Back.Bump();
        Observer.Observe('bump via variant, root view', A.VState());
        Observer.Expect('pre variant', 'View[5|t]');
        Observer.Expect('post variant', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('bump via variant, root view', 'View[1|]');
        Observer.Verify();
    end;

    [Test]
    procedure Local_ListOfInterface_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Held: List of [Interface "WF Show"];
        Back: Interface "WF Show";
    begin
        Prepare();
        FillList(Held);
        Held.Get(1, Back);
        Observer.Observe('pre list', Back.Show());
        ClearAll();
        Observer.Observe('post list count', Format(Held.Count()));
        Held.Get(1, Back);
        Observer.Observe('post list', Back.Show());
        Observer.Observe('post root view', A.VState());
        Observer.Expect('pre list', 'View[5|t]');
        Observer.Expect('post list count', '1');
        Observer.Expect('post list', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Verify();
    end;

    [Test]
    procedure Local_DictionaryOfInterface_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Held: Dictionary of [Text, Interface "WF Show"];
        Back: Interface "WF Show";
    begin
        Prepare();
        FillDictionary(Held);
        Back := Held.Get('k');
        Observer.Observe('pre dictionary', Back.Show());
        ClearAll();
        Observer.Observe('post dictionary count', Format(Held.Count()));
        Back := Held.Get('k');
        Observer.Observe('post dictionary', Back.Show());
        Observer.Observe('post root view', A.VState());
        Observer.Expect('pre dictionary', 'View[5|t]');
        Observer.Expect('post dictionary count', '1');
        Observer.Expect('post dictionary', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Verify();
    end;

    [Test]
    procedure Local_Array_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Held: array[2] of Codeunit "WF View";
    begin
        Prepare();
        FillArray(Held);
        Observer.Observe('pre array', Held[1].State());
        ClearAll();
        Observer.Observe('post array', Held[1].State());
        Observer.Observe('post root view', A.VState());
        Held[1].Bump();
        Observer.Observe('bump via array, root view', A.VState());
        Observer.Expect('pre array', 'View[5|t]');
        Observer.Expect('post array', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('bump via array, root view', 'View[1|]');
        Observer.Verify();
    end;

    // ---- Shape 13: the nested node (or the root) is held by a Codeunit global of a plain codeunit.

    local procedure GiveViewTo(var Holder: Codeunit "WS Plain Holder")
    var
        Y: Codeunit "WF View";
    begin
        A.GetV(Y);
        Holder.TakeView(Y);
    end;

    [Test]
    procedure PlainCodeunitGlobal_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "WS Plain Holder";
    begin
        Prepare();
        GiveViewTo(Holder);
        Observer.Observe('pre holder', Holder.ViewState());
        ClearAll();
        Observer.Observe('post holder', Holder.ViewState());
        Observer.Observe('post root view', A.VState());
        Holder.Bump();
        Observer.Observe('bump via holder, root view', A.VState());
        Observer.Expect('pre holder', 'View[5|t]');
        Observer.Expect('post holder', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('bump via holder, root view', 'View[1|]');
        Observer.Verify();
    end;

    [Test]
    procedure PlainCodeunitGlobal_HoldsRoot()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "WS Plain Holder";
    begin
        Prepare();
        Holder.TakeRoot(A);
        Observer.Observe('pre holder root', StrSubstNo('%1 %2', Holder.RootN(), Holder.RootViewState()));
        ClearAll();
        Observer.Observe('post holder root', StrSubstNo('%1 %2', Holder.RootN(), Holder.RootViewState()));
        Observer.Observe('post root view', A.VState());
        Observer.Observe('post root N', Format(A.GetN()));
        Observer.Expect('pre holder root', '1 View[5|t]');
        Observer.Expect('post holder root', '0 View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('post root N', '0');
        Observer.Verify();
    end;

    // ---- Shape 14: the node (or the root) is held by a global of another test codeunit that is not running.

    local procedure GiveViewToOther(var Other: Codeunit "WS Other Test")
    var
        Y: Codeunit "WF View";
    begin
        A.GetV(Y);
        Other.TakeView(Y);
    end;

    [Test]
    procedure OtherTestCodeunit_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Other: Codeunit "WS Other Test";
    begin
        Prepare();
        GiveViewToOther(Other);
        Observer.Observe('pre other', Other.ViewState());
        ClearAll();
        Observer.Observe('post other', Other.ViewState());
        Observer.Observe('post root view', A.VState());
        Observer.Expect('pre other', 'View[5|t]');
        Observer.Expect('post other', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Verify();
    end;

    [Test]
    procedure OtherTestCodeunit_HoldsRoot()
    var
        Observer: Codeunit "Probe Observer";
        Other: Codeunit "WS Other Test";
    begin
        Prepare();
        Other.TakeRoot(A);
        Observer.Observe('pre other root', StrSubstNo('%1 %2', Other.RootN(), Other.RootViewState()));
        ClearAll();
        Observer.Observe('post other root', StrSubstNo('%1 %2', Other.RootN(), Other.RootViewState()));
        Observer.Observe('post root view', A.VState());
        Observer.Observe('post root N', Format(A.GetN()));
        Observer.Expect('pre other root', '1 View[5|t]');
        Observer.Expect('post other root', '0 View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('post root N', '0');
        Observer.Verify();
    end;

    // ---- Shape 15: the root (or the nested node) is held by a Variant global of a SingleInstance codeunit.

    [Test]
    procedure VariantGlobalSingleInstance_HoldsRoot()
    var
        Observer: Codeunit "Probe Observer";
        Si: Codeunit "WS Variant SI";
    begin
        Prepare();
        Si.Take(A);
        Observer.Observe('pre si root', StrSubstNo('%1 %2', Si.RootN(), Si.RootViewState()));
        ClearAll();
        Observer.Observe('post si root', StrSubstNo('%1 %2', Si.RootN(), Si.RootViewState()));
        Observer.Observe('post root view', A.VState());
        Observer.Observe('post root N', Format(A.GetN()));
        Si.Forget();
        Observer.Expect('pre si root', '1 View[5|t]');
        Observer.Expect('post si root', '0 View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Expect('post root N', '0');
        Observer.Verify();
    end;

    local procedure GiveViewToSi(var Si: Codeunit "WS Variant SI")
    var
        Y: Codeunit "WF View";
    begin
        A.GetV(Y);
        Si.Take(Y);
    end;

    [Test]
    procedure VariantGlobalSingleInstance_HoldsNested()
    var
        Observer: Codeunit "Probe Observer";
        Si: Codeunit "WS Variant SI";
    begin
        Prepare();
        GiveViewToSi(Si);
        Observer.Observe('pre si view', Si.ViewState());
        ClearAll();
        Observer.Observe('post si view', Si.ViewState());
        Observer.Observe('post root view', A.VState());
        Si.Forget();
        Observer.Expect('pre si view', 'View[5|t]');
        Observer.Expect('post si view', 'View[0|]');
        Observer.Expect('post root view', 'View[0|]');
        Observer.Verify();
    end;

    // ---- Shape 16: a plain owner (not a test codeunit, not the session) whose List, Dictionary or Variant global holds a node and which runs ClearAll().
    // "reached": the node is A's own view, A being a global of the owner. "unreached": a fresh node that only the container and a test local hold.

    local procedure OwnerCell(Kind: Integer; Reached: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Owner: Codeunit "WS Holder Owner";
        Y: Codeunit "WF View";
    begin
        if Reached then
            Owner.FillReached(Kind, Y)
        else
            Owner.FillUnreached(Kind, Y);
        Observer.Observe('pre local', Y.State());
        Observer.Observe('pre holder count', Format(Owner.HolderCount(Kind)));
        Owner.ClearGlobals();
        Observer.Observe('post local', Y.State());
        Observer.Observe('post holder count', Format(Owner.HolderCount(Kind)));
        Observer.Observe('post owner A', Owner.AState());
        Y.Bump();
        Observer.Observe('bump via local, owner A', Owner.AState());
    end;

    [Test]
    procedure OwnerList_HoldsReachedNode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OwnerCell(1, true, Observer);
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('pre holder count', '1');
        Observer.Expect('post local', 'View[0|]');
        Observer.Expect('post holder count', '0');
        Observer.Expect('post owner A', 'A[0|View[0|]]');
        Observer.Expect('bump via local, owner A', 'A[0|View[1|]]');
        Observer.Verify();
    end;

    [Test]
    procedure OwnerList_HoldsUnreachedNode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OwnerCell(1, false, Observer);
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('pre holder count', '1');
        Observer.Expect('post local', 'View[5|t]');
        Observer.Expect('post holder count', '0');
        Observer.Expect('post owner A', 'A[0|View[0|]]');
        Observer.Expect('bump via local, owner A', 'A[0|View[0|]]');
        Observer.Verify();
    end;

    [Test]
    procedure OwnerDictionary_HoldsReachedNode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OwnerCell(2, true, Observer);
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('pre holder count', '1');
        Observer.Expect('post local', 'View[0|]');
        Observer.Expect('post holder count', '0');
        Observer.Expect('post owner A', 'A[0|View[0|]]');
        Observer.Expect('bump via local, owner A', 'A[0|View[1|]]');
        Observer.Verify();
    end;

    [Test]
    procedure OwnerDictionary_HoldsUnreachedNode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OwnerCell(2, false, Observer);
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('pre holder count', '1');
        Observer.Expect('post local', 'View[5|t]');
        Observer.Expect('post holder count', '0');
        Observer.Expect('post owner A', 'A[0|View[0|]]');
        Observer.Expect('bump via local, owner A', 'A[0|View[0|]]');
        Observer.Verify();
    end;

    [Test]
    procedure OwnerVariant_HoldsReachedNode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OwnerCell(3, true, Observer);
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('pre holder count', '1');
        Observer.Expect('post local', 'View[0|]');
        Observer.Expect('post holder count', '0');
        Observer.Expect('post owner A', 'A[0|View[0|]]');
        Observer.Expect('bump via local, owner A', 'A[0|View[1|]]');
        Observer.Verify();
    end;

    [Test]
    procedure OwnerVariant_HoldsUnreachedNode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        OwnerCell(3, false, Observer);
        Observer.Expect('pre local', 'View[5|t]');
        Observer.Expect('pre holder count', '1');
        Observer.Expect('post local', 'View[5|t]');
        Observer.Expect('post holder count', '0');
        Observer.Expect('post owner A', 'A[0|View[0|]]');
        Observer.Expect('bump via local, owner A', 'A[0|View[0|]]');
        Observer.Verify();
    end;

    // ---- Shape 18: an Interface global that nothing else holds (the node was bound inside a helper), then ClearAll() in the owner.

    local procedure BindGlobal(NewN: Integer)
    var
        Fresh: Codeunit "WF View";
    begin
        Fresh.Dirty(NewN);
        Shown := Fresh;
    end;

    [TryFunction]
    local procedure TryShow()
    begin
        ShowResult := Shown.Show();
    end;

    local procedure ShownText(): Text
    var
        Ok: Boolean;
    begin
        ShowResult := '';
        Ok := TryShow();
        if Ok then
            exit(StrSubstNo('%1 is %2', ShowResult, Shown is "WF Show"));
        exit(StrSubstNo('no call: %1', GetLastErrorText()));
    end;

    [Test]
    procedure TestOwner_InterfaceGlobal_Unshared()
    var
        Observer: Codeunit "Probe Observer";
    begin
        BindGlobal(7);
        Observer.Observe('pre shown', ShownText());
        ClearAll();
        Observer.Observe('post shown', ShownText());
        Observer.Expect('pre shown', 'View[7|t] is Yes');
        Observer.Expect('post shown', 'View[0|] is Yes');
        Observer.Verify();
    end;

    // A test local also holds the node.
    [Test]
    procedure TestOwner_InterfaceGlobal_AlsoHeldByLocal()
    var
        Observer: Codeunit "Probe Observer";
        Y: Codeunit "WF View";
    begin
        Y.Dirty(7);
        Shown := Y;
        Observer.Observe('pre shown', ShownText());
        ClearAll();
        Observer.Observe('post shown', ShownText());
        Observer.Observe('post local', Y.State());
        Observer.Expect('pre shown', 'View[7|t] is Yes');
        Observer.Expect('post shown', 'View[0|] is Yes');
        Observer.Expect('post local', 'View[0|]');
        Observer.Verify();
    end;

    [Test]
    procedure PlainOwner_InterfaceGlobal_Unshared()
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "WS Iface Owner";
    begin
        Owner.Bind(7);
        Observer.Observe('pre shown', Owner.ShownText());
        Owner.ClearGlobals();
        Observer.Observe('post shown', Owner.ShownText());
        Observer.Expect('pre shown', 'View[7|t] is Yes');
        Observer.Expect('post shown', 'View[0|] is Yes');
        Observer.Verify();
    end;
}
