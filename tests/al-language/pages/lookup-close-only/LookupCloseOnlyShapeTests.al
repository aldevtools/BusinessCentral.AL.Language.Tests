// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-lookup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of LookupCloseOnlyShapeObjects.al (prefix LKS)
// Probe: al-runner issue 10499, further shapes next to LookupCloseOnlyTests.al. A TableRelation field in the repeater of a List page opened with
//   OpenEdit, Lookup() on it, a ModalPageHandler that only calls Close() on the lookup page (List, Editable = false, no triggers), then List.Close().
//   The questions: (1) a new row with only non-key fields typed; (2) a property of the looked-up table field; (3) a relation onto a non-key field, a
//   secondary-key field or a temporary table; (4) a handler that also calls a procedure which reads a row, writes a temporary record, runs a page onto
//   its own trap, or raises an event that a manual subscriber of this codeunit handles.
// Each test asserts: the SetValue outcomes ('key set', 'set <field>'), 'typed' (stored host rows after the typing), 'lookup' (error code of Lookup(),
//   how often the handler ran during it, the value the field shows, the stored host rows, and for (4) 'inside': what the called code logged) and
//   'close' (error code of List.Close(), stored host rows after it). A row reads as its key followed by " field=value" for each field that is not empty.
// Derived from LookupCloseOnlyTests.al (same flow, cells State and K2): Lookup() comes back without an error and changes no field and no stored row; a new
//   untouched row is not stored; a row with a typed key is stored only at List.Close(); SetValue of a non-key field on a new untouched row stores a
//   row with a blank key at once.
// Not derived, the CI run decides:
//   - what the row stored by that SetValue holds before List.Close(), with one and with several typed fields, and after it (Typed_*);
//   - whether Lookup() calls the lookup page at all, and raises nothing, when the table field has Editable = false or Enabled = false (Prop_NotEditable_*,
//     Prop_NotEnabled_*), and whether NotBlank, ValidateTableRelation, TestTableRelation, Numeric or InitValue on it change anything (the other Prop_*);
//   - that the three kinds of relation target behave as a relation onto the primary key (Relation_*);
//   - what the called procedure sees and leaves behind (Callee_*), in particular a SetValue on the host TestPage from the event subscriber.
// local object: none of its own besides the fixtures of LookupCloseOnlyShapeObjects.al (they are what the cells vary)
// BC versions: 27, 28, 29 by CI

codeunit 51456 "LKS Lookup Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    EventSubscriberInstance = Manual;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LKS Log";
        Work: Codeunit "LKS Work";
        GList: TestPage "LKS Host List";
        Mode: Integer;
        Events: Integer;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Typed_Note_HostEmpty()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('set Note', Outcome(TrySet_Host_Note(List, 'n')));
        Observer.Observe('typed', 'host=' + Rows_Host());
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('set Note', 'none');
        Observer.Expect('typed', 'host=,');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=,');
        Observer.Expect('close', 'close=none;host= Note=n,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Typed_Note_HostRows2()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'X1';
        Host.Insert(false);
        Host.Init();
        Host."No." := 'X2';
        Host.Insert(false);
        List.OpenEdit();
        List.New();
        Observer.Observe('set Note', Outcome(TrySet_Host_Note(List, 'n')));
        Observer.Observe('typed', 'host=' + Rows_Host());
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('set Note', 'none');
        Observer.Expect('typed', 'host=,X1,X2,');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=,X1,X2,');
        Observer.Expect('close', 'close=none;host= Note=n,X1,X2,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Typed_Amount_HostEmpty()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('set Amount', Outcome(TrySet_Host_Amount(List, '5')));
        Observer.Observe('typed', 'host=' + Rows_Host());
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('set Amount', 'none');
        Observer.Expect('typed', 'host=,');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=,');
        Observer.Expect('close', 'close=none;host= Amount=5,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Typed_FourFields_HostEmpty()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('set Note', Outcome(TrySet_Host_Note(List, 'n')));
        Observer.Observe('set Note2', Outcome(TrySet_Host_Note2(List, 'm')));
        Observer.Observe('set Amount', Outcome(TrySet_Host_Amount(List, '5')));
        Observer.Observe('set Flag', Outcome(TrySet_Host_Flag(List, 'Yes')));
        Observer.Observe('typed', 'host=' + Rows_Host());
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('set Note', 'none');
        Observer.Expect('set Note2', 'none');
        Observer.Expect('set Amount', 'none');
        Observer.Expect('set Flag', 'none');
        Observer.Expect('typed', 'host=,');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=,');
        Observer.Expect('close', 'close=none;host= Note=n Note2=m Amount=5 Flag=Yes,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Typed_FourFields_HostRows2()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'X1';
        Host.Insert(false);
        Host.Init();
        Host."No." := 'X2';
        Host.Insert(false);
        List.OpenEdit();
        List.New();
        Observer.Observe('set Note', Outcome(TrySet_Host_Note(List, 'n')));
        Observer.Observe('set Note2', Outcome(TrySet_Host_Note2(List, 'm')));
        Observer.Observe('set Amount', Outcome(TrySet_Host_Amount(List, '5')));
        Observer.Observe('set Flag', Outcome(TrySet_Host_Flag(List, 'Yes')));
        Observer.Observe('typed', 'host=' + Rows_Host());
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('set Note', 'none');
        Observer.Expect('set Note2', 'none');
        Observer.Expect('set Amount', 'none');
        Observer.Expect('set Flag', 'none');
        Observer.Expect('typed', 'host=,X1,X2,');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=,X1,X2,');
        Observer.Expect('close', 'close=none;host= Note=n Note2=m Amount=5 Flag=Yes,X1,X2,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Typed_NoteAndLookedUpField_HostEmpty()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('set Note', Outcome(TrySet_Host_Note(List, 'n')));
        Observer.Observe('set Ref', Outcome(TrySet_Host_Ref(List, 'C1')));
        Observer.Observe('typed', 'host=' + Rows_Host());
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('set Note', 'none');
        Observer.Expect('set Ref', 'none');
        Observer.Expect('typed', 'host=,');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=C1;host=,');
        Observer.Expect('close', 'close=none;host= Note=n Ref=C1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotEditable_NewUntouched()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotEditable(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotEditable(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotEditable_NewTypedKey()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostP_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotEditable(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotEditable(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotEditable_Stored()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotEditable(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotEditable(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotEnabled_NewUntouched()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotEnabled(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotEnabled(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotEnabled_NewTypedKey()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostP_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotEnabled(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotEnabled(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotEnabled_Stored()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotEnabled(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotEnabled(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotBlankRef_NewTypedKey()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostP_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotBlankRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotBlankRef(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NotBlankRef_Stored()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NotBlankRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NotBlankRef(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NoValidate_NewTypedKey()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostP_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NoValidate(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NoValidate(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NoValidate_Stored()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NoValidate(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NoValidate(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NoTest_NewTypedKey()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostP_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NoTest(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NoTest(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NoTest_Stored()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NoTest(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NoTest(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NumericRef_NewTypedKey()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostP_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NumericRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NumericRef(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_NumericRef_Stored()
    var
        List: TestPage "LKS HostP List";
        Host: Record "LKS HostP";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostP_NumericRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostP_NumericRef(List, Value), Value);
        Result += ';host=' + Rows_HostP();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostP(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostP());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_InitValue_NewUntouched()
    var
        List: TestPage "LKS HostI List";
        Host: Record "LKS HostI";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostI_InitRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostI_InitRef(List, Value), Value);
        Result += ';host=' + Rows_HostI();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostI(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostI());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=C1;host=none');
        Observer.Expect('close', 'close=none;host=none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_InitValue_NewTypedKey()
    var
        List: TestPage "LKS HostI List";
        Host: Record "LKS HostI";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostI_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostI_InitRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostI_InitRef(List, Value), Value);
        Result += ';host=' + Rows_HostI();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostI(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostI());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=C1;host=none');
        Observer.Expect('close', 'close=none;host=N1 InitRef=C1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Prop_InitValue_Stored()
    var
        List: TestPage "LKS HostI List";
        Host: Record "LKS HostI";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostI_InitRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostI_InitRef(List, Value), Value);
        Result += ';host=' + Rows_HostI();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostI(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostI());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=C1;host=H1 InitRef=C1,');
        Observer.Expect('close', 'close=none;host=H1 InitRef=C1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Relation_NonKeyField_NewUntouched()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_NonKey(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostR_NonKey(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Relation_NonKeyField_NewTypedKey()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostR_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_NonKey(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostR_NonKey(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Relation_NonKeyField_Stored()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_NonKey(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostR_NonKey(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Relation_SecondaryKeyField_NewUntouched()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_SecKey(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostR_SecKey(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Relation_SecondaryKeyField_NewTypedKey()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostR_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_SecKey(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostR_SecKey(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Look')]
    procedure Relation_SecondaryKeyField_Stored()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_SecKey(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_HostR_SecKey(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Tmp')]
    procedure Relation_TemporaryTable_NewUntouched()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_TempRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Tmp Look");
        Result += ';field=' + Shown(TryVal_HostR_TempRef(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Tmp')]
    procedure Relation_TemporaryTable_NewTypedKey()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_HostR_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_TempRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Tmp Look");
        Result += ';field=' + Shown(TryVal_HostR_TempRef(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Tmp')]
    procedure Relation_TemporaryTable_Stored()
    var
        List: TestPage "LKS HostR List";
        Host: Record "LKS HostR";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_HostR_TempRef(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Tmp Look");
        Result += ';field=' + Shown(TryVal_HostR_TempRef(List, Value), Value);
        Result += ';host=' + Rows_HostR();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_HostR(List));
        Observer.Observe('close', Result + ';host=' + Rows_HostR());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Read')]
    procedure Callee_ReadsRow_NewTypedKey()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_Host_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none;inside=read C1;');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Temp')]
    procedure Callee_WritesTemporary_NewTypedKey()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_Host_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none;inside=temp 1;');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Page')]
    procedure Callee_RunsPageOnItsTrap_NewTypedKey()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_Host_No(List, 'N1')));
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none;inside=side open C1;side shows C1;side close;');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Raise')]
    procedure Callee_EventCounted_NewTypedKey()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Mode := 1;
        List.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_Host_No(List, 'N1')));
        Log.Clear();
        BindSubscription(this);
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        UnbindSubscription(this);
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none;inside=count 1;');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Read')]
    procedure Callee_ReadsRow_Stored()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,;inside=read C1;');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Temp')]
    procedure Callee_WritesTemporary_Stored()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,;inside=temp 1;');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Page')]
    procedure Callee_RunsPageOnItsTrap_Stored()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,;inside=side open C1;side shows C1;side close;');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Raise')]
    procedure Callee_EventCounted_Stored()
    var
        List: TestPage "LKS Host List";
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Mode := 1;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        List.OpenEdit();
        Log.Clear();
        BindSubscription(this);
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(List));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(List, Value), Value);
        Result += ';host=' + Rows_Host();
        UnbindSubscription(this);
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(List));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,;inside=count 1;');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Raise')]
    procedure Callee_EventReadsTestPage_NewTypedKey()
    var
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Mode := 2;
        GList.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_Host_No(GList, 'N1')));
        Log.Clear();
        BindSubscription(this);
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(GList));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(GList, Value), Value);
        Result += ';host=' + Rows_Host();
        UnbindSubscription(this);
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(GList));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none;inside=saw N1,;');
        Observer.Expect('close', 'close=none;host=N1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Raise')]
    procedure Callee_EventSetsTestPage_NewTypedKey()
    var
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Mode := 3;
        GList.OpenEdit();
        Observer.Observe('key set', Outcome(TrySet_Host_No(GList, 'N1')));
        Log.Clear();
        BindSubscription(this);
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(GList));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(GList, Value), Value);
        Result += ';host=' + Rows_Host();
        UnbindSubscription(this);
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(GList));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('key set', 'none');
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=none;inside=set t;');
        Observer.Expect('close', 'close=none;host=N1 Note=t,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Raise')]
    procedure Callee_EventReadsTestPage_Stored()
    var
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Mode := 2;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GList.OpenEdit();
        Log.Clear();
        BindSubscription(this);
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(GList));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(GList, Value), Value);
        Result += ';host=' + Rows_Host();
        UnbindSubscription(this);
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(GList));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,;inside=saw H1,;');
        Observer.Expect('close', 'close=none;host=H1,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Raise')]
    procedure Callee_EventSetsTestPage_Stored()
    var
        Host: Record "LKS Host";
        Value: Text;
        Result: Text;
    begin
        Start();
        Mode := 3;
        Host.Init();
        Host."No." := 'H1';
        Host.Insert(false);
        GList.OpenEdit();
        Log.Clear();
        BindSubscription(this);
        Result := 'lookup=' + Outcome(TryLookup_Host_Ref(GList));
        Result += ';handler=' + Format(Log.HandlerCount());
        // A registered handler that Lookup() did not call would fail the test: use it up here, after its count is read.
        if Log.HandlerCount() = 0 then
            Page.RunModal(Page::"LKS Look");
        Result += ';field=' + Shown(TryVal_Host_Ref(GList, Value), Value);
        Result += ';host=' + Rows_Host();
        UnbindSubscription(this);
        Result += ';inside=' + Log.Take();
        Observer.Observe('lookup', Result);
        Result := 'close=' + Outcome(TryClose_Host(GList));
        Observer.Observe('close', Result + ';host=' + Rows_Host());
        Observer.Expect('lookup', 'lookup=none;handler=1;field=;host=H1,;inside=set t;');
        Observer.Expect('close', 'close=none;host=H1 Note=t,');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Look(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Tmp(var P: TestPage "LKS Tmp Look")
    begin
        Log.Handler();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Read(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        Work.ReadRow();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        Work.WriteTemp();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Page(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        Work.RunSidePage();
        P.Close();
    end;

    [ModalPageHandler]
    procedure H_Raise(var P: TestPage "LKS Look")
    begin
        Log.Handler();
        Work.Raise(1);
        P.Close();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LKS Work", 'OnWork', '', false, false)]
    local procedure OnWorkSubscriber(Kind: Integer)
    begin
        case Mode of
            1:
                begin
                    Events += 1;
                    Log.Add('count ' + Format(Events));
                end;
            2:
                Log.Add('saw ' + GList."No.".Value() + ',' + GList.Note.Value());
            3:
                begin
                    GList.Note.SetValue('t');
                    Log.Add('set t');
                end;
        end;
    end;

    local procedure Start()
    var
        Rel: Record "LKS Rel";
        Host: Record "LKS Host";
        HostP: Record "LKS HostP";
        HostI: Record "LKS HostI";
        HostR: Record "LKS HostR";
    begin
        Rel.DeleteAll();
        Host.DeleteAll();
        HostP.DeleteAll();
        HostI.DeleteAll();
        HostR.DeleteAll();
        Rel.Init();
        Rel."No." := 'C1';
        Rel.Name := 'Name 1';
        Rel.Alt := 'A1';
        Rel.Sec := 'S1';
        Rel.Insert();
        Log.Clear();
        Work.ResetTemp();
        Mode := 0;
        Events := 0;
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

    local procedure Shown(Ok: Boolean; Value: Text): Text
    begin
        if Ok then
            exit(Value);
        ClearLastError();
        exit('read failed');
    end;

    local procedure Rows_Host() T: Text
    var
        R: Record "LKS Host";
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            T += R."No.";
            if Format(R.Note) <> '' then
                T += ' Note=' + Format(R.Note);
            if Format(R.Note2) <> '' then
                T += ' Note2=' + Format(R.Note2);
            if Format(R.Amount) <> '0' then
                T += ' Amount=' + Format(R.Amount);
            if Format(R.Flag) <> 'No' then
                T += ' Flag=' + Format(R.Flag);
            if Format(R.Ref) <> '' then
                T += ' Ref=' + Format(R.Ref);
            T += ',';
        until R.Next() = 0;
    end;

    local procedure Rows_HostP() T: Text
    var
        R: Record "LKS HostP";
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            T += R."No.";
            if Format(R.Note) <> '' then
                T += ' Note=' + Format(R.Note);
            if Format(R.NotEditable) <> '' then
                T += ' NotEditable=' + Format(R.NotEditable);
            if Format(R.NotEnabled) <> '' then
                T += ' NotEnabled=' + Format(R.NotEnabled);
            if Format(R.NotBlankRef) <> '' then
                T += ' NotBlankRef=' + Format(R.NotBlankRef);
            if Format(R.NoValidate) <> '' then
                T += ' NoValidate=' + Format(R.NoValidate);
            if Format(R.NoTest) <> '' then
                T += ' NoTest=' + Format(R.NoTest);
            if Format(R.NumericRef) <> '' then
                T += ' NumericRef=' + Format(R.NumericRef);
            T += ',';
        until R.Next() = 0;
    end;

    local procedure Rows_HostI() T: Text
    var
        R: Record "LKS HostI";
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            T += R."No.";
            if Format(R.Note) <> '' then
                T += ' Note=' + Format(R.Note);
            if Format(R.InitRef) <> '' then
                T += ' InitRef=' + Format(R.InitRef);
            T += ',';
        until R.Next() = 0;
    end;

    local procedure Rows_HostR() T: Text
    var
        R: Record "LKS HostR";
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            T += R."No.";
            if Format(R.Note) <> '' then
                T += ' Note=' + Format(R.Note);
            if Format(R.NonKey) <> '' then
                T += ' NonKey=' + Format(R.NonKey);
            if Format(R.SecKey) <> '' then
                T += ' SecKey=' + Format(R.SecKey);
            if Format(R.TempRef) <> '' then
                T += ' TempRef=' + Format(R.TempRef);
            T += ',';
        until R.Next() = 0;
    end;

    [TryFunction]
    local procedure TrySet_Host_Note(var List: TestPage "LKS Host List"; NewValue: Text)
    begin
        List.Note.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryLookup_Host_Ref(var List: TestPage "LKS Host List")
    begin
        List.Ref.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_Host_Ref(var List: TestPage "LKS Host List"; var Shown: Text)
    begin
        Shown := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryClose_Host(var List: TestPage "LKS Host List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TrySet_Host_Amount(var List: TestPage "LKS Host List"; NewValue: Text)
    begin
        List.Amount.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TrySet_Host_Note2(var List: TestPage "LKS Host List"; NewValue: Text)
    begin
        List.Note2.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TrySet_Host_Flag(var List: TestPage "LKS Host List"; NewValue: Text)
    begin
        List.Flag.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TrySet_Host_Ref(var List: TestPage "LKS Host List"; NewValue: Text)
    begin
        List.Ref.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NotEditable(var List: TestPage "LKS HostP List")
    begin
        List.NotEditable.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostP_NotEditable(var List: TestPage "LKS HostP List"; var Shown: Text)
    begin
        Shown := List.NotEditable.Value();
    end;

    [TryFunction]
    local procedure TryClose_HostP(var List: TestPage "LKS HostP List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TrySet_HostP_No(var List: TestPage "LKS HostP List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NotEnabled(var List: TestPage "LKS HostP List")
    begin
        List.NotEnabled.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostP_NotEnabled(var List: TestPage "LKS HostP List"; var Shown: Text)
    begin
        Shown := List.NotEnabled.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NotBlankRef(var List: TestPage "LKS HostP List")
    begin
        List.NotBlankRef.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostP_NotBlankRef(var List: TestPage "LKS HostP List"; var Shown: Text)
    begin
        Shown := List.NotBlankRef.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NoValidate(var List: TestPage "LKS HostP List")
    begin
        List.NoValidate.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostP_NoValidate(var List: TestPage "LKS HostP List"; var Shown: Text)
    begin
        Shown := List.NoValidate.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NoTest(var List: TestPage "LKS HostP List")
    begin
        List.NoTest.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostP_NoTest(var List: TestPage "LKS HostP List"; var Shown: Text)
    begin
        Shown := List.NoTest.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostP_NumericRef(var List: TestPage "LKS HostP List")
    begin
        List.NumericRef.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostP_NumericRef(var List: TestPage "LKS HostP List"; var Shown: Text)
    begin
        Shown := List.NumericRef.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostI_InitRef(var List: TestPage "LKS HostI List")
    begin
        List.InitRef.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostI_InitRef(var List: TestPage "LKS HostI List"; var Shown: Text)
    begin
        Shown := List.InitRef.Value();
    end;

    [TryFunction]
    local procedure TryClose_HostI(var List: TestPage "LKS HostI List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TrySet_HostI_No(var List: TestPage "LKS HostI List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryLookup_HostR_NonKey(var List: TestPage "LKS HostR List")
    begin
        List.NonKey.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostR_NonKey(var List: TestPage "LKS HostR List"; var Shown: Text)
    begin
        Shown := List.NonKey.Value();
    end;

    [TryFunction]
    local procedure TryClose_HostR(var List: TestPage "LKS HostR List")
    begin
        List.Close();
    end;

    [TryFunction]
    local procedure TrySet_HostR_No(var List: TestPage "LKS HostR List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryLookup_HostR_SecKey(var List: TestPage "LKS HostR List")
    begin
        List.SecKey.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostR_SecKey(var List: TestPage "LKS HostR List"; var Shown: Text)
    begin
        Shown := List.SecKey.Value();
    end;

    [TryFunction]
    local procedure TryLookup_HostR_TempRef(var List: TestPage "LKS HostR List")
    begin
        List.TempRef.Lookup();
    end;

    [TryFunction]
    local procedure TryVal_HostR_TempRef(var List: TestPage "LKS HostR List"; var Shown: Text)
    begin
        Shown := List.TempRef.Value();
    end;

    [TryFunction]
    local procedure TrySet_Host_No(var List: TestPage "LKS Host List"; NewValue: Text)
    begin
        List."No.".SetValue(NewValue);
    end;
}
