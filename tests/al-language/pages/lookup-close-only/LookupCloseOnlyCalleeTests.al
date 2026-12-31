// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-lookup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of LookupCloseOnlyCalleeObjects.al (prefix LKV); table "LKS Rel", pages "LKS Look" and
//   "LKS HostP List" and table "LKS HostP" of LookupCloseOnlyShapeObjects.al
// Probe: al-runner issue 10499, what the code a lookup handler calls leaves behind, next to LookupCloseOnlyShapeTests.al. A List page opened with
//   OpenEdit, Lookup() on its TableRelation field, a ModalPageHandler that raises an event and then only calls Close(); a manual subscriber of this
//   codeunit sets one value on the host TestPage. The last four cells (Prop_*) have no subscriber: an untouched new row and a property of the looked-up field.
// A reading is, after Lookup(): l=<error code of Lookup()> h=<handler calls> s=<error code of the subscriber's SetValue> ref=<looked-up field on the
//   page> key=<key on the page> set=<set field on the page> rows=<count>:<stored rows> log=<triggers since before Lookup()>; then, after
//   List.Close(): c=<its error code> rows= log=. A row reads as its key (two fields as K1/K2) followed by the fields that are not empty: ref, sr, sk,
//   so, o, c, p, sf.
// A Prop_* reading is shorter: l= h= ref= rows= | c= rows=, with no s=, key=, set= or log=. A row there reads as "No." followed by the looked-up
//   field when that is not empty.
// Measured by corpus CI as of commit 7f7f016498, the same on BC 27.5, 28.5 and 29.0; what BC does stands above each test. In short:
//   - A value a trigger assigns to the looked-up field or to another field stays, and is written with the row.
//   - A key set on a stored row does not stick: no error, the page shows the old key and nothing is renamed.
//   - An OnValidate that assigns the key leaves the old key, and nothing is saved at List.Close().
//   - An OnValidate that raises an error: the subscriber catches it, and Lookup() still raises TestValidation.
// BC versions: 27, 28, 29

codeunit 51547 "LKV Lookup Callee Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LKV Log";
        Work: Codeunit "LKV Work";
        // One page per host cell: a cell that fails before Close() keeps its page open, and the next cell must not meet it.
        GHost: array[20] of TestPage "LKV Host List";
        Cell: Integer;
        GIns: TestPage "LKV HostIns List";
        GTwo: TestPage "LKV Host2 List";
        GKey: TestPage "LKV HostKey List";
        Mode: Integer;
        SetOutcome: Text;

    // BC: the value assigned in OnValidate stays and the row is written at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetAssignsLookedUp_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 1;
        Cell := 1;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 s=none ref=C2 key=H1 set=a rows=1:H1 log=vSR | c=none rows=1:H1 ref=C2 sr=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the row is inserted before OnValidate runs, and the assigned value is written at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetAssignsLookedUp_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 1;
        Cell := 2;
        GHost[Cell].OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Host('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref=C2 key=N1 set=a rows=1:N1 log=pIns,tIns,vSR | c=none rows=1:N1 ref=C2 sr=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: an OnValidate that assigns the key leaves the old key on the page, and nothing is saved at List.Close(), the set field included.
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetAssignsKey_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 2;
        Cell := 3;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=H1 set=a rows=1:H1 log=vSK | c=none rows=1:H1 log=');
        Observer.Verify();
    end;

    // BC: the row inserted under the typed key keeps it after OnValidate assigns another, and nothing more is saved at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetAssignsKey_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 2;
        Cell := 4;
        GHost[Cell].OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Host('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=N1 set=a rows=1:N1 log=pIns,tIns,vSK | c=none rows=1:N1 log=');
        Observer.Verify();
    end;

    // BC: the other field is saved with the set field at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetAssignsOther_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 3;
        Cell := 5;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=H1 set=a rows=1:H1 log=vSO | c=none rows=1:H1 so=a o=x log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the row is inserted before OnValidate runs, and both fields are written at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetAssignsOther_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 3;
        Cell := 6;
        GHost[Cell].OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Host('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=N1 set=a rows=1:N1 log=pIns,tIns,vSO | c=none rows=1:N1 so=a o=x log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the insert during the lookup runs OnInsert, and the page shows its value.
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure OnInsertAssignsLookedUp_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 7;
        GIns.OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Ins('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Ins());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Ins() + ' key=' + Page_Key_Ins() + ' set=' + Page_Set_Ins();
        Reading += ' rows=' + Rows_Ins() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Ins());
        Reading += ' rows=' + Rows_Ins() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref=C2 key=N1 set=a rows=1:N1 ref=C2 log=pIns,tIns,vP | c=none rows=1:N1 ref=C2 p=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the control trigger runs on SetValue, and the row is written at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure ControlValidateAssignsLookedUp_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 4;
        Cell := 8;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 s=none ref=C2 key=H1 set=a rows=1:H1 log=cCtl | c=none rows=1:H1 ref=C2 c=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the row is inserted before the control trigger runs, and its value is written at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure ControlValidateAssignsLookedUp_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 4;
        Cell := 9;
        GHost[Cell].OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Host('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref=C2 key=N1 set=a rows=1:N1 log=pIns,tIns,cCtl | c=none rows=1:N1 ref=C2 c=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the row is stored under the key OnInsert gives it, and the page shows that key.
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure OnInsertAssignsKey_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 10;
        GKey.OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Key('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Key());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Key() + ' key=' + Page_Key_Key() + ' set=' + Page_Set_Key();
        Reading += ' rows=' + Rows_Key() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Key());
        Reading += ' rows=' + Rows_Key() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=Z1 set=a rows=1:Z1 log=pIns,tIns,vP | c=none rows=1:Z1 p=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the error the subscriber caught still comes out of Lookup(); the assigned value is gone and nothing is saved at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure ValidateAssignsLookedUpThenFails_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 9;
        Cell := 11;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=TestValidation h=1 s=TestValidation ref= key=H1 set= rows=1:H1 log=vSF | c=none rows=1:H1 log=');
        Observer.Verify();
    end;

    // BC: the error the subscriber caught still comes out of Lookup(); the row inserted before OnValidate stays, without the assigned value.
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure ValidateAssignsLookedUpThenFails_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 9;
        Cell := 12;
        GHost[Cell].OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Host('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=TestValidation h=1 s=TestValidation ref= key=N1 set= rows=1:N1 log=pIns,tIns,vSF | c=none rows=1:N1 log=');
        Observer.Verify();
    end;

    // BC: a key set on a stored row does not stick: no error, OnValidate runs, the page shows the old key and nothing is renamed.
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetKey_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 5;
        Cell := 13;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=H1 set=H1 rows=1:H1 log=vNo | c=none rows=1:H1 log=');
        Observer.Verify();
    end;

    // BC: the row is inserted once, under the second key, at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetKey_NewTypedKey()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 5;
        Cell := 14;
        GHost[Cell].OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Host('N1')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=N2 set=N2 rows=0: log=vNo | c=none rows=1:N2 log=pIns,tIns');
        Observer.Verify();
    end;

    // BC: a blank second key field does not stop the insert during the lookup.
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure TwoFieldKeyPartTyped_SetPlain()
    var
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 8;
        GTwo.OpenEdit();
        Observer.Observe('key set', Outcome(TrySetKey_Two('K')));
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Two());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Two() + ' key=' + Page_Key_Two() + ' set=' + Page_Set_Two();
        Reading += ' rows=' + Rows_Two() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Two());
        Reading += ' rows=' + Rows_Two() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('key set', 'none');
        Observer.Expect('reading', 'l=none h=1 s=none ref= key=K/ set=a rows=1:K/ log=pIns,tIns,vP | c=none rows=1:K/ p=a log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: the second control validates the field, and the row is written at List.Close().
    [Test]
    [HandlerFunctions('H_Raise')]
    procedure SetSecondControlOverLookedUp_Stored()
    var
        Host: Record "LKV Host";
        LookupCode: Text;
        Reading: Text;
    begin
        Start();
        Mode := 6;
        Cell := 16;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GHost[Cell].OpenEdit();
        Log.Clear();
        BindSubscription(this);
        LookupCode := Outcome(TryLookup_Host());
        UnbindSubscription(this);
        Reading := 'l=' + LookupCode + ' h=' + Format(Log.HandlerCount()) + ' s=' + SetOutcome + ' ref=' + Page_Ref_Host() + ' key=' + Page_Key_Host() + ' set=' + Page_Set_Host();
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Reading += ' | c=' + Outcome(TryClose_Host());
        Reading += ' rows=' + Rows_Host() + ' log=' + Log.Take();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 s=none ref=C2 key=H1 set=C2 rows=1:H1 log=vRef | c=none rows=1:H1 ref=C2 log=pMod,tMod');
        Observer.Verify();
    end;

    // BC: no error and no value in the field, and the untouched new row is not stored.
    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotBlankRef_NewUntouched()
    var
        List: TestPage "LKS HostP List";
        Reading: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Reading := 'l=' + Outcome(TryLookup_HostP_NotBlankRef(List));
        Reading += ' h=' + Format(Log.HandlerCount()) + ' ref=' + Value_HostP_NotBlankRef(List) + ' rows=' + Rows_HostP();
        Reading += ' | c=' + Outcome(TryClose_HostP(List)) + ' rows=' + Rows_HostP();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 ref= rows=0: | c=none rows=0:');
        Observer.Verify();
    end;

    // BC: no error and no value in the field, and the untouched new row is not stored.
    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NoValidate_NewUntouched()
    var
        List: TestPage "LKS HostP List";
        Reading: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Reading := 'l=' + Outcome(TryLookup_HostP_NoValidate(List));
        Reading += ' h=' + Format(Log.HandlerCount()) + ' ref=' + Value_HostP_NoValidate(List) + ' rows=' + Rows_HostP();
        Reading += ' | c=' + Outcome(TryClose_HostP(List)) + ' rows=' + Rows_HostP();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 ref= rows=0: | c=none rows=0:');
        Observer.Verify();
    end;

    // BC: no error and no value in the field, and the untouched new row is not stored.
    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NoTest_NewUntouched()
    var
        List: TestPage "LKS HostP List";
        Reading: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Reading := 'l=' + Outcome(TryLookup_HostP_NoTest(List));
        Reading += ' h=' + Format(Log.HandlerCount()) + ' ref=' + Value_HostP_NoTest(List) + ' rows=' + Rows_HostP();
        Reading += ' | c=' + Outcome(TryClose_HostP(List)) + ' rows=' + Rows_HostP();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 ref= rows=0: | c=none rows=0:');
        Observer.Verify();
    end;

    // BC: no error and no value in the field, and the untouched new row is not stored.
    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NumericRef_NewUntouched()
    var
        List: TestPage "LKS HostP List";
        Reading: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Reading := 'l=' + Outcome(TryLookup_HostP_NumericRef(List));
        Reading += ' h=' + Format(Log.HandlerCount()) + ' ref=' + Value_HostP_NumericRef(List) + ' rows=' + Rows_HostP();
        Reading += ' | c=' + Outcome(TryClose_HostP(List)) + ' rows=' + Rows_HostP();
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'l=none h=1 ref= rows=0: | c=none rows=0:');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Look(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Raise(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        Work.Raise();
        P.Close();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LKV Work", 'OnWork', '', false, false)]
    local procedure OnWorkSubscriber()
    begin
        case Mode of
            1 .. 6, 9:
                SetOutcome := Outcome(TrySet_Host());
            7:
                SetOutcome := Outcome(TrySet_Ins());
            8:
                SetOutcome := Outcome(TrySet_Two());
            10:
                SetOutcome := Outcome(TrySet_Key());
        end;
    end;

    [TryFunction]
    local procedure TrySet_Host()
    begin
        case Mode of
            1:
                GHost[Cell].SetsRef.SetValue('a');
            2:
                GHost[Cell].SetsKey.SetValue('a');
            3:
                GHost[Cell].SetsOther.SetValue('a');
            4:
                GHost[Cell].CtlValue.SetValue('a');
            5:
                GHost[Cell]."No.".SetValue('N2');
            6:
                GHost[Cell].RefAgain.SetValue('C2');
            9:
                GHost[Cell].SetsRefFail.SetValue('a');
        end;
    end;

    [TryFunction]
    local procedure TrySet_Ins()
    begin
        GIns.Plain.SetValue('a');
    end;

    [TryFunction]
    local procedure TrySet_Key()
    begin
        GKey.Plain.SetValue('a');
    end;

    [TryFunction]
    local procedure TrySet_Two()
    begin
        GTwo.Plain.SetValue('a');
    end;

    local procedure Start()
    var
        Rel: Record "LKS Rel";
        Host: Record "LKV Host";
        HostIns: Record "LKV HostIns";
        HostKey: Record "LKV HostKey";
        Host2: Record "LKV Host2";
        HostP: Record "LKS HostP";
    begin
        // A test that fails leaves its observations and its binding behind.
        Clear(Observer);
        if UnbindSubscription(this) then;
        Rel.DeleteAll();
        Host.DeleteAll();
        HostIns.DeleteAll();
        HostKey.DeleteAll();
        Host2.DeleteAll();
        HostP.DeleteAll();
        Rel.Init();
        Rel."No." := 'C1';
        Rel.Name := 'Name 1';
        Rel.Insert();
        // The lookup page stands on C1. Every trigger and the subscriber assign C2, so a reading tells the two apart.
        Rel.Init();
        Rel."No." := 'C2';
        Rel.Name := 'Name 2';
        Rel.Insert();
        Log.Clear();
        Mode := 0;
        SetOutcome := 'not run';
        Cell := 0;
    end;

    local procedure Outcome(Ok: Boolean): Text
    var
        Code: Text;
    begin
        if Ok then
            exit('none');
        Code := GetLastErrorCode();
        ClearLastError();
        exit(Code);
    end;

    local procedure Rows_Host() T: Text
    var
        R: Record "LKV Host";
    begin
        T := Format(R.Count()) + ':';
        if not R.FindSet() then
            exit;
        repeat
            if T[StrLen(T)] <> ':' then
                T += ';';
            T += R."No.";
            if R.Ref <> '' then
                T += ' ref=' + R.Ref;
            if R.SetsRef <> '' then
                T += ' sr=' + R.SetsRef;
            if R.SetsKey <> '' then
                T += ' sk=' + R.SetsKey;
            if R.SetsOther <> '' then
                T += ' so=' + R.SetsOther;
            if R.Other <> '' then
                T += ' o=' + R.Other;
            if R.CtlValue <> '' then
                T += ' c=' + R.CtlValue;
            if R.SetsRefFail <> '' then
                T += ' sf=' + R.SetsRefFail;
        until R.Next() = 0;
    end;

    [TryFunction]
    local procedure TryLookup_Host()
    begin
        GHost[Cell].Ref.Lookup();
    end;

    [TryFunction]
    local procedure TryClose_Host()
    begin
        GHost[Cell].Close();
    end;

    [TryFunction]
    local procedure TrySetKey_Host(NewValue: Text)
    begin
        GHost[Cell]."No.".SetValue(NewValue);
    end;

    local procedure Page_Ref_Host(): Text
    var
        Value: Text;
    begin
        if TryRef_Host(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryRef_Host(var Value: Text)
    begin
        Value := GHost[Cell].Ref.Value();
    end;

    local procedure Page_Key_Host(): Text
    var
        Value: Text;
    begin
        if TryKey_Host(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryKey_Host(var Value: Text)
    begin
        Value := GHost[Cell]."No.".Value();
    end;

    local procedure Page_Set_Host(): Text
    var
        Value: Text;
    begin
        if TrySetRead_Host(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TrySetRead_Host(var Value: Text)
    begin
        case Mode of
            1:
                Value := GHost[Cell].SetsRef.Value();
            2:
                Value := GHost[Cell].SetsKey.Value();
            3:
                Value := GHost[Cell].SetsOther.Value();
            4:
                Value := GHost[Cell].CtlValue.Value();
            5:
                Value := GHost[Cell]."No.".Value();
            6:
                Value := GHost[Cell].RefAgain.Value();
            9:
                Value := GHost[Cell].SetsRefFail.Value();
        end;
    end;

    local procedure Rows_Ins() T: Text
    var
        R: Record "LKV HostIns";
    begin
        T := Format(R.Count()) + ':';
        if not R.FindSet() then
            exit;
        repeat
            if T[StrLen(T)] <> ':' then
                T += ';';
            T += R."No.";
            if R.Ref <> '' then
                T += ' ref=' + R.Ref;
            if R.Plain <> '' then
                T += ' p=' + R.Plain;
        until R.Next() = 0;
    end;

    [TryFunction]
    local procedure TryLookup_Ins()
    begin
        GIns.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TryClose_Ins()
    begin
        GIns.Close();
    end;

    [TryFunction]
    local procedure TrySetKey_Ins(NewValue: Text)
    begin
        GIns."No.".SetValue(NewValue);
    end;

    local procedure Page_Ref_Ins(): Text
    var
        Value: Text;
    begin
        if TryRef_Ins(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryRef_Ins(var Value: Text)
    begin
        Value := GIns.Ref.Value();
    end;

    local procedure Page_Key_Ins(): Text
    var
        Value: Text;
    begin
        if TryKey_Ins(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryKey_Ins(var Value: Text)
    begin
        Value := GIns."No.".Value();
    end;

    local procedure Page_Set_Ins(): Text
    var
        Value: Text;
    begin
        if TrySetRead_Ins(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TrySetRead_Ins(var Value: Text)
    begin
        Value := GIns.Plain.Value();
    end;

    local procedure Rows_Two() T: Text
    var
        R: Record "LKV Host2";
    begin
        T := Format(R.Count()) + ':';
        if not R.FindSet() then
            exit;
        repeat
            if T[StrLen(T)] <> ':' then
                T += ';';
            T += R.K1 + '/' + R.K2;
            if R.Ref <> '' then
                T += ' ref=' + R.Ref;
            if R.Plain <> '' then
                T += ' p=' + R.Plain;
        until R.Next() = 0;
    end;

    [TryFunction]
    local procedure TryLookup_Two()
    begin
        GTwo.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TryClose_Two()
    begin
        GTwo.Close();
    end;

    [TryFunction]
    local procedure TrySetKey_Two(NewValue: Text)
    begin
        GTwo.K1.SetValue(NewValue);
    end;

    local procedure Page_Ref_Two(): Text
    var
        Value: Text;
    begin
        if TryRef_Two(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryRef_Two(var Value: Text)
    begin
        Value := GTwo.Ref.Value();
    end;

    local procedure Page_Key_Two(): Text
    var
        Value: Text;
    begin
        if TryKey_Two(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryKey_Two(var Value: Text)
    begin
        Value := GTwo.K1.Value() + '/' + GTwo.K2.Value();
    end;

    local procedure Page_Set_Two(): Text
    var
        Value: Text;
    begin
        if TrySetRead_Two(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TrySetRead_Two(var Value: Text)
    begin
        Value := GTwo.Plain.Value();
    end;

    local procedure Rows_Key() T: Text
    var
        R: Record "LKV HostKey";
    begin
        T := Format(R.Count()) + ':';
        if not R.FindSet() then
            exit;
        repeat
            if T[StrLen(T)] <> ':' then
                T += ';';
            T += R."No.";
            if R.Ref <> '' then
                T += ' ref=' + R.Ref;
            if R.Plain <> '' then
                T += ' p=' + R.Plain;
        until R.Next() = 0;
    end;

    [TryFunction]
    local procedure TryLookup_Key()
    begin
        GKey.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TryClose_Key()
    begin
        GKey.Close();
    end;

    [TryFunction]
    local procedure TrySetKey_Key(NewValue: Text)
    begin
        GKey."No.".SetValue(NewValue);
    end;

    local procedure Page_Ref_Key(): Text
    var
        Value: Text;
    begin
        if TryRef_Key(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryRef_Key(var Value: Text)
    begin
        Value := GKey.Ref.Value();
    end;

    local procedure Page_Key_Key(): Text
    var
        Value: Text;
    begin
        if TryKey_Key(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryKey_Key(var Value: Text)
    begin
        Value := GKey."No.".Value();
    end;

    local procedure Page_Set_Key(): Text
    var
        Value: Text;
    begin
        if TrySetRead_Key(Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TrySetRead_Key(var Value: Text)
    begin
        Value := GKey.Plain.Value();
    end;

    local procedure Rows_HostP() T: Text
    var
        R: Record "LKS HostP";
    begin
        T := Format(R.Count()) + ':';
        if R.FindSet() then
            repeat
                T += R."No.";
                if R.NotBlankRef <> '' then
                    T += ' NotBlankRef=' + R.NotBlankRef;
                if R.NoValidate <> '' then
                    T += ' NoValidate=' + R.NoValidate;
                if R.NoTest <> '' then
                    T += ' NoTest=' + R.NoTest;
                if R.NumericRef <> '' then
                    T += ' NumericRef=' + R.NumericRef;
                T += ';';
            until R.Next() = 0;
    end;

    [TryFunction]
    local procedure TryClose_HostP(var List: TestPage "LKS HostP List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NotBlankRef(var List: TestPage "LKS HostP List")
    begin
        List.NotBlankRef.Lookup();
    end;

    local procedure Value_HostP_NotBlankRef(var List: TestPage "LKS HostP List"): Text
    var
        Value: Text;
    begin
        if TryValue_HostP_NotBlankRef(List, Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryValue_HostP_NotBlankRef(var List: TestPage "LKS HostP List"; var Value: Text)
    begin
        Value := List.NotBlankRef.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NoValidate(var List: TestPage "LKS HostP List")
    begin
        List.NoValidate.Lookup();
    end;

    local procedure Value_HostP_NoValidate(var List: TestPage "LKS HostP List"): Text
    var
        Value: Text;
    begin
        if TryValue_HostP_NoValidate(List, Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryValue_HostP_NoValidate(var List: TestPage "LKS HostP List"; var Value: Text)
    begin
        Value := List.NoValidate.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NoTest(var List: TestPage "LKS HostP List")
    begin
        List.NoTest.Lookup();
    end;

    local procedure Value_HostP_NoTest(var List: TestPage "LKS HostP List"): Text
    var
        Value: Text;
    begin
        if TryValue_HostP_NoTest(List, Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryValue_HostP_NoTest(var List: TestPage "LKS HostP List"; var Value: Text)
    begin
        Value := List.NoTest.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NumericRef(var List: TestPage "LKS HostP List")
    begin
        List.NumericRef.Lookup();
    end;

    local procedure Value_HostP_NumericRef(var List: TestPage "LKS HostP List"): Text
    var
        Value: Text;
    begin
        if TryValue_HostP_NumericRef(List, Value) then
            exit(Value);
        ClearLastError();
        exit('?');
    end;

    [TryFunction]
    local procedure TryValue_HostP_NumericRef(var List: TestPage "LKS HostP List"; var Value: Text)
    begin
        Value := List.NumericRef.Value();
    end;
}
