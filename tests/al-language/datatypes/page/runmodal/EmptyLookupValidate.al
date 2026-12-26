// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: ELK Hdr (76580), ELK Plain (76581), ELK Rev (76582), ELK List (76580), ELK List Ed (76581),
//   ELK List NoIns (76582), ELK List Temp (76583), ELK Card (76584), ELK Plain List (76585), ELK Worksheet (76586),
//   ELK Rev List (76587), ELK Log (76580), ELK Subscribers (76581); all in EmptyLookupValidateObjects.al.
// local object: page types, page properties and page triggers are what these tests check, so every page and its
//   source table is an own object.
// Related pins: datatypes/page/runmodal/Y9LookupNoRow.al (lookup over an empty table, no validation log) and
//   pages/run-modal/PageVarOpenRow.al.
//
// What a page does when it opens over a view with no rows (runner issue 10118). Every trigger appends to a log:
// table field OnValidate (T.VDT, T.VNo with xRec and CurrFieldNo, T.VG; T.PVNo on ELK Plain; T.RVNo, T.RVDT on ELK Rev),
// OnBefore/OnAfterValidateEvent subscribers (S.BVNo, S.AVNo), the page OnNewRecordEvent subscriber (S.LNew), the page
// triggers (<letter>.Init, Open, New, AGR, AGCR, Close; the record is shown as DocType/No./GroupCode, on ELK Rev as
// No./DocType) and the ModalPageHandler (H, the field values it reads and First()).
//
// Facts:
// - Lookup mode is Page.RunModal with its return value used (Page.RunModal(0, Rec), Page.RunModal(PageId, Rec)) or a
//   Page variable with LookupMode(true). After OnOpenPage, on an empty view, BC copies each primary-key field that has
//   a single-value filter onto a blank record and validates it: OnBeforeValidateEvent, the field's OnValidate (xRec
//   blank, CurrFieldNo 0), OnAfterValidateEvent. Then OnNewRecord (BelowxRec true, the stamped values visible),
//   OnAfterGetCurrRecord, then the handler. First() is false in the handler.
// - Single-value filter, measured: SetRange(f, v), SetRange(f, v, v) and SetFilter(f, v), in filter groups 0, 1, 2, 3,
//   4, 5, 6, 7 and -1 (all stamp). The same value in groups 0 and 2 stamps once; different values in groups 0 and 2
//   do not stamp. Not stamped: SetFilter(f, 'v..v'), ranges, OR filters, wildcards, and single-value filters on fields
//   outside the primary key (the blank record does not get them and their OnValidate does not run).
// - Order: the fields are validated in primary-key order. ELK Rev has key ("No.", "Doc Type") against field-number
//   order (3, 1): "No." is validated first whatever order and filter group the filters were set in. ELK Hdr
//   (key "Doc Type", "No.") validates "Doc Type" first, also when "No." was filtered first.
// - What the handler reads on the new line: the List pages (Editable = false, editable, InsertAllowed = false,
//   SourceTableTemporary = true, ELK Plain List) and the Card read blank fields. The Worksheet reads the stamped values
//   (OK and Cancel). In non-lookup mode the editable List and the Worksheet read the stamped values, the Card reads
//   blank fields.
// - If an OnValidate errors in lookup mode, the open stops with code ClientPageAbort:FormAbort and the OnValidate's own
//   text: no OnAfterValidateEvent, no later key field, no OnNewRecord, no handler, no OnClosePage. Measured for List
//   with Editable = false, editable List, InsertAllowed = false, SourceTableTemporary = true, a temporary record
//   variable, ELK Plain (no LookupPageId, explicit page id), Card, Worksheet and a Page variable with LookupMode.
//   A declared handler that did not run does not fail the test. Without a declared ModalPageHandler the open fails
//   earlier: MissingUIHandler right after OnInit.
// - Card and Worksheet validate and run OnNewRecord twice before the handler (lookup and non-lookup mode).
// - Page.RunModal(0, Rec) on a table without LookupPageId: no trigger runs; code AL:MetadataNotFound, text "You tried to
//   invoke the Page object with the ID 0 from the object <caller>. An object with that ID does not exist in the current
//   application compiled with emit version <n>." (the caller is the test runner, so it is not asserted).
// - A view with rows: no stamping, no OnNewRecord; OnAfterGetRecord twice, OnAfterGetCurrRecord, handler on the row.
// - Page.RunModal used as a statement (no return value) and a Page variable without LookupMode: not lookup mode.
//   A List with Editable = false then opens with no row and no stamping (only OnOpenPage, then the handler). An
//   editable List, a Card and a Worksheet stamp and validate twice. An OnValidate error there does not stop the page:
//   it stays in GetLastErrorText, OnNewRecord does not run and the handler runs. The editable List and the Worksheet
//   then validate once; the Card validates twice (OnBeforeValidateEvent and OnValidate, two times).
// - Page.Run (TestPage.Trap), TestPage.OpenView and OpenEdit of a List with Editable = false: no stamping, no
//   OnNewRecord. Page.Run of an editable List: stamping and OnNewRecord twice; with an OnValidate error it validates
//   once, opens with blank fields and the error stays in GetLastErrorText. OpenEdit of an editable List with no
//   filter: OnNewRecord twice.
//
// Probe: written against a local BC 29.0.54011.55816 service tier (standalone app first, then this case); every
// literal asserted below is what that tier produced. Local 28.5 and 27.5 gave the same values, and the corpus CI
// matrix (27.5, 28.5, 29.0) measured the first 59 tests with the same values.
// BC versions: 27.5, 28.5, 29.0

codeunit 76582 "ELK Empty Lookup Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "ELK Log";

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg2()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(2);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg2_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.FilterGroup(2);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        asserterror Result := Page.RunModal(0, Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_DocTypeGroupFg2()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(2);
        Hdr.SetRange("Doc Type", Hdr."Doc Type"::Order);
        Hdr.SetFilter("Group Code", 'GRP-B');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);T.VDT(Order,x=Quote,cf=0);L.New(Order//,below=Yes);S.LNew();L.AGCR(Order//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkRange()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetFilter("No.", 'A..B');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkOr()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetFilter("No.", 'X1|Y1');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkSetFilterSingle()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetFilter("No.", 'ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkWildcard()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetFilter("No.", 'ORD*');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_GroupFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("Group Code", 'GRP-B');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_GroupFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailGroup(true);
        Hdr.SetRange("Group Code", 'GRP-B');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal0_Empty_PkFg0_Fails_NoHandler()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'Unhandled UI: ModalPage 76580');
        Observer.Expect('run|code', 'MissingUIHandler');
        Observer.Expect('trace', 'L.Init');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure RunModal0_Empty_PkFg0_Fails_OKHandler()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_FilteredEmpty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(true);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '1');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_FilteredEmpty_IssueShape_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(true);
        Log.SetFailNo(true);
        Hdr.SetView('Sorting("No.") Order(Ascending) Where("No."=Const(ORD-001))');
        Hdr.FilterGroup(2);
        Hdr.SetRange("Doc Type", Hdr."Doc Type"::Order);
        Hdr.SetFilter("Group Code", 'GRP-B');
        Hdr.FilterGroup(0);
        if Hdr.FindFirst() then;
        asserterror Result := Page.RunModal(0, Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-001');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);T.VDT(Order,x=Quote,cf=0);S.BVNo(ORD-001);T.VNo(ORD-001,x=,cf=0)');
        Observer.Ignore('rows'); // the row seeded before asserterror: 0 or 1 between local runs; own probe: corpus issue 1879
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_NonEmpty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(true);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-001');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.AGR(Order/ORD-001/GRP-A);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);H(Order/ORD-001/GRP-A,first=Yes);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);L.Close');
        Observer.Expect('rows', '1');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_NonEmpty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(true);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.AGR(Order/ORD-001/GRP-A);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);H(Order/ORD-001/GRP-A,first=Yes);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);L.Close');
        Observer.Expect('rows', '1');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_DocTypeAndPkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("Doc Type", Hdr."Doc Type"::Order);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.SetRange("Group Code", 'GRP-B');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);T.VDT(Order,x=Quote,cf=0);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Order/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Order/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModalId_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK List", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure Instance_LookupMode_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        ListPage: Page "ELK List";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        ListPage.SetTableView(Hdr);
        ListPage.LookupMode(true);
        Result := ListPage.RunModal();
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure Instance_NoLookupMode_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        ListPage: Page "ELK List";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        ListPage.SetTableView(Hdr);
        Result := ListPage.RunModal();
        ObsAll(Observer, Result);
        Observer.Expect('action', 'OK');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure Instance_NoLookupMode_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        ListPage: Page "ELK List";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        ListPage.SetTableView(Hdr);
        Result := ListPage.RunModal();
        ObsAll(Observer, Result);
        Observer.Expect('action', 'OK');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure Instance_LookupMode_Empty_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        ListPage: Page "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        ListPage.SetTableView(Hdr);
        ListPage.LookupMode(true);
        asserterror ListPage.RunModal();
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunTrap_Empty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        ListTP.Trap();
        Page.Run(Page::"ELK List", Hdr);
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);TP(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunTrap_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        ListTP.Trap();
        Page.Run(Page::"ELK List", Hdr);
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);TP(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunTrap_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        ListTP.Trap();
        Page.Run(Page::"ELK List", Hdr);
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);TP(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunTrapEd_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        EdTP: TestPage "ELK List Ed";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        EdTP.Trap();
        Page.Run(Page::"ELK List Ed", Hdr);
        Log.Add(StrSubstNo('TP(%1/%2,first=%3)', EdTP."Doc Type".Value, EdTP."No.".Value, EdTP.First()));
        EdTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);E.New(Quote/ORD-X/,below=Yes);E.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);E.New(Quote/ORD-X/,below=Yes);E.AGCR(Quote/ORD-X/);TP(Quote/ORD-X,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunTrap_NonEmpty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Hdr.SetRange("No.", 'ORD-001');
        ListTP.Trap();
        Page.Run(Page::"ELK List", Hdr);
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.AGR(Order/ORD-001/GRP-A);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);TP(Order/ORD-001/GRP-A,first=Yes);L.Close');
        Observer.Expect('rows', '1');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Empty()
    var
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        ListTP.OpenView();
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);TP(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_Empty()
    var
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        ListTP.OpenEdit();
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);TP(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_Empty_FilterAfterOpen()
    var
        ListTP: TestPage "ELK List";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        ListTP.OpenView();
        ListTP.Filter.SetFilter("No.", 'ORD-X');
        ObsListTP(ListTP);
        ListTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);TP(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EditablePage_Empty()
    var
        EdTP: TestPage "ELK List Ed";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        EdTP.OpenEdit();
        Log.Add(StrSubstNo('TP(%1/%2,first=%3)', EdTP."Doc Type".Value, EdTP."No.".Value, EdTP.First()));
        EdTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);E.New(Quote//,below=Yes);E.AGCR(Quote//);E.New(Quote//,below=Yes);E.AGCR(Quote//);TP(Quote/,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EdCancel')]
    procedure RunModalEd_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK List Ed", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);E.New(Quote/ORD-X/,below=Yes);E.AGCR(Quote/ORD-X/);H(//,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EdCancel')]
    procedure RunModalEd_Empty_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(Page::"ELK List Ed", Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EdCancel')]
    procedure RunModalEd_Empty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Result := Page.RunModal(Page::"ELK List Ed", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);E.New(Quote//,below=Yes);E.AGCR(Quote//);H(//,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoInsCancel')]
    procedure RunModalNoIns_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK List NoIns", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'N.Init;N.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);N.New(Quote/ORD-X/,below=Yes);N.AGCR(Quote/ORD-X/);H(//,first=No);N.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempCancel')]
    procedure RunModalTemp_RecNormal_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK List Temp", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'M.Init;M.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);M.New(Quote/ORD-X/,below=Yes);M.AGCR(Quote/ORD-X/);H(//,first=No);M.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempCancel')]
    procedure RunModalTemp_RecNormal_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Result := Page.RunModal(Page::"ELK List Temp", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'M.Init;M.Open(Quote//);M.New(Quote//,below=Yes);M.AGCR(Quote//);H(//,first=No);M.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempCancel')]
    procedure RunModalTemp_RecNormalWithRow_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(true);
        Hdr.SetRange("No.", 'ORD-001');
        Result := Page.RunModal(Page::"ELK List Temp", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'M.Init;M.Open(Quote//);M.AGR(Order/ORD-001/GRP-A);M.AGR(Order/ORD-001/GRP-A);M.AGCR(Order/ORD-001/GRP-A);H(Order/ORD-001/GRP-A,first=Yes);M.AGR(Order/ORD-001/GRP-A);M.AGCR(Order/ORD-001/GRP-A);M.Close');
        Observer.Expect('rows', '1');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_TempRec_Empty_PkFg0()
    var
        TempHdr: Record "ELK Hdr" temporary;
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        TempHdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, TempHdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_TempRec_WithRow_PkFg0()
    var
        TempHdr: Record "ELK Hdr" temporary;
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        TempHdr."Doc Type" := TempHdr."Doc Type"::Order;
        TempHdr."No." := 'ORD-001';
        TempHdr."Group Code" := 'GRP-A';
        TempHdr.Insert(false);
        TempHdr.SetRange("No.", 'ORD-001');
        Result := Page.RunModal(0, TempHdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Order/ORD-001/GRP-A);L.AGR(Order/ORD-001/GRP-A);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);H(Order/ORD-001/GRP-A,first=Yes);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_TempRec_WithRow_FilteredEmpty()
    var
        TempHdr: Record "ELK Hdr" temporary;
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        TempHdr."Doc Type" := TempHdr."Doc Type"::Order;
        TempHdr."No." := 'ORD-001';
        TempHdr."Group Code" := 'GRP-A';
        TempHdr.Insert(false);
        TempHdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, TempHdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Order/ORD-001/GRP-A);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempCancel')]
    procedure RunModalTemp_TempRec_WithRow()
    var
        TempHdr: Record "ELK Hdr" temporary;
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        TempHdr."Doc Type" := TempHdr."Doc Type"::Order;
        TempHdr."No." := 'ORD-001';
        TempHdr."Group Code" := 'GRP-A';
        TempHdr.Insert(false);
        Result := Page.RunModal(Page::"ELK List Temp", TempHdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'M.Init;M.Open(Order/ORD-001/GRP-A);M.AGR(Order/ORD-001/GRP-A);M.AGR(Order/ORD-001/GRP-A);M.AGCR(Order/ORD-001/GRP-A);H(Order/ORD-001/GRP-A,first=Yes);M.AGR(Order/ORD-001/GRP-A);M.AGCR(Order/ORD-001/GRP-A);M.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempCancel')]
    procedure RunModalTemp_TempRec_Empty_PkFg0()
    var
        TempHdr: Record "ELK Hdr" temporary;
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        TempHdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK List Temp", TempHdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'M.Init;M.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);M.New(Quote/ORD-X/,below=Yes);M.AGCR(Quote/ORD-X/);H(//,first=No);M.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardCancel')]
    procedure RunModalCard_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK Card", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'C.Init;C.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);C.New(Quote/ORD-X/,below=Yes);C.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);C.New(Quote/ORD-X/,below=Yes);C.AGCR(Quote/ORD-X/);H(//,first=No);C.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardCancel')]
    procedure RunModalCard_Empty_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(Page::"ELK Card", Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'C.Init;C.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardOK')]
    procedure Stmt_RunModalCard_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(Page::"ELK Card", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'C.Init;C.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);C.New(Quote/ORD-X/,below=Yes);C.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);C.New(Quote/ORD-X/,below=Yes);C.AGCR(Quote/ORD-X/);H(//,first=No);C.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardCancel')]
    procedure RunModalCard_Empty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Result := Page.RunModal(Page::"ELK Card", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'C.Init;C.Open(Quote//);C.New(Quote//,below=Yes);C.AGCR(Quote//);C.New(Quote//,below=Yes);C.AGCR(Quote//);H(//,first=No);C.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainCancel')]
    procedure RunModalPlain_Empty_PkFg0()
    var
        Plain: Record "ELK Plain";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Plain.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK Plain List", Plain);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'P.Init;P.Open(Quote//);T.PVNo(ORD-X,x=,cf=0);P.New(Quote/ORD-X/,below=Yes);P.AGCR(Quote/ORD-X/);H(//,first=No);P.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal0_Plain_Empty()
    var
        Plain: Record "ELK Plain";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Plain.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Plain);
        Observer.Observe('run code', GetLastErrorCode());
        ClearLastError();
        ObsTrace(Observer);
        Observer.Expect('run code', 'AL:MetadataNotFound');
        Observer.Expect('trace', '');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure Stmt_RunModal0_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(0, Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure Stmt_RunModal0_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(0, Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure Stmt_RunModal0_Empty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Page.RunModal(0, Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListOK')]
    procedure Stmt_RunModal0_NonEmpty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Hdr.SetRange("No.", 'ORD-001');
        Page.RunModal(0, Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.AGR(Order/ORD-001/GRP-A);L.AGR(Order/ORD-001/GRP-A);L.AGCR(Order/ORD-001/GRP-A);H(Order/ORD-001/GRP-A,first=Yes);L.Close');
        Observer.Expect('rows', '1');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EdOK')]
    procedure Stmt_RunModalEd_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(Page::"ELK List Ed", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);E.New(Quote/ORD-X/,below=Yes);E.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);E.New(Quote/ORD-X/,below=Yes);E.AGCR(Quote/ORD-X/);H(Quote/ORD-X/,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EdOK')]
    procedure Stmt_RunModalEd_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(Page::"ELK List Ed", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);H(//,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', 'ELK No. validate ORD-X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EdOK')]
    procedure Stmt_RunModalEd_Empty_NoFilter()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Page.RunModal(Page::"ELK List Ed", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);E.New(Quote//,below=Yes);E.AGCR(Quote//);E.New(Quote//,below=Yes);E.AGCR(Quote//);H(Quote//,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WsOK')]
    procedure RunModalWs_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK Worksheet", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('trace', 'W.Init;W.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);W.New(Quote/ORD-X/,below=Yes);W.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);W.New(Quote/ORD-X/,below=Yes);W.AGCR(Quote/ORD-X/);H(Quote/ORD-X/,first=No);W.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NoInsCancel')]
    procedure RunModalNoIns_Empty_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(Page::"ELK List NoIns", Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'N.Init;N.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempCancel')]
    procedure RunModalTemp_RecNormal_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(Page::"ELK List Temp", Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'M.Init;M.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_TempRec_Empty_PkFg0_Fails()
    var
        TempHdr: Record "ELK Hdr" temporary;
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        TempHdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, TempHdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainCancel')]
    procedure RunModalPlain_Empty_PkFg0_Fails()
    var
        Plain: Record "ELK Plain";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Plain.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(Page::"ELK Plain List", Plain);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK Plain No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'P.Init;P.Open(Quote//);T.PVNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WsOK')]
    procedure RunModalWs_Empty_PkFg0_Fails()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(Page::"ELK Worksheet", Hdr);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'W.Init;W.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WsCancel')]
    procedure RunModalWs_Empty_PkFg0_Cancel()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(Page::"ELK Worksheet", Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'W.Init;W.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);W.New(Quote/ORD-X/,below=Yes);W.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);W.New(Quote/ORD-X/,below=Yes);W.AGCR(Quote/ORD-X/);H(Quote/ORD-X/,first=No);W.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardOK')]
    procedure Stmt_RunModalCard_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(Page::"ELK Card", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'C.Init;C.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);H(//,first=No);C.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', 'ELK No. validate ORD-X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WsOK')]
    procedure Stmt_RunModalWs_Empty_PkFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(Page::"ELK Worksheet", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'W.Init;W.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);W.New(Quote/ORD-X/,below=Yes);W.AGCR(Quote/ORD-X/);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);W.New(Quote/ORD-X/,below=Yes);W.AGCR(Quote/ORD-X/);H(Quote/ORD-X/,first=No);W.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('WsOK')]
    procedure Stmt_RunModalWs_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        Page.RunModal(Page::"ELK Worksheet", Hdr);
        ObsTrace(Observer);
        Observer.Expect('trace', 'W.Init;W.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);H(//,first=No);W.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', 'ELK No. validate ORD-X');
        Observer.Verify();
    end;

    [Test]
    procedure RunTrapEd_Empty_PkFg0_FailFlag()
    var
        Hdr: Record "ELK Hdr";
        EdTP: TestPage "ELK List Ed";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Log.SetFailNo(true);
        Hdr.SetRange("No.", 'ORD-X');
        EdTP.Trap();
        Page.Run(Page::"ELK List Ed", Hdr);
        Log.Add(StrSubstNo('TP(%1/%2,first=%3)', EdTP."Doc Type".Value, EdTP."No.".Value, EdTP.First()));
        EdTP.Close();
        ObsTrace(Observer);
        Observer.Expect('trace', 'E.Init;E.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);TP(/,first=No);E.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', 'ELK No. validate ORD-X');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_DocTypeThenNoFg0()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Rev.SetRange("Doc Type", Rev."Doc Type"::Order);
        Rev.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Rev);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0);T.RVDT(Order,x=Quote,cf=0);R.New(ORD-X/Order,below=Yes);R.AGCR(ORD-X/Order);H(/,first=No);R.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_NoThenDocTypeFg0()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Rev.SetRange("No.", 'ORD-X');
        Rev.SetRange("Doc Type", Rev."Doc Type"::Order);
        Result := Page.RunModal(0, Rev);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0);T.RVDT(Order,x=Quote,cf=0);R.New(ORD-X/Order,below=Yes);R.AGCR(ORD-X/Order);H(/,first=No);R.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_DocTypeFg2_NoFg0()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Rev.FilterGroup(2);
        Rev.SetRange("Doc Type", Rev."Doc Type"::Order);
        Rev.FilterGroup(0);
        Rev.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Rev);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0);T.RVDT(Order,x=Quote,cf=0);R.New(ORD-X/Order,below=Yes);R.AGCR(ORD-X/Order);H(/,first=No);R.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_NoFg2_DocTypeFg0()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Rev.FilterGroup(2);
        Rev.SetRange("No.", 'ORD-X');
        Rev.FilterGroup(0);
        Rev.SetRange("Doc Type", Rev."Doc Type"::Order);
        Result := Page.RunModal(0, Rev);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0);T.RVDT(Order,x=Quote,cf=0);R.New(ORD-X/Order,below=Yes);R.AGCR(ORD-X/Order);H(/,first=No);R.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_Both_NoFails()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailNo(true);
        Rev.SetRange("Doc Type", Rev."Doc Type"::Order);
        Rev.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Rev);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK Rev No. validate ORD-X');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_Both_DocTypeFails()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Log.SetFailDocType(true);
        Rev.SetRange("Doc Type", Rev."Doc Type"::Order);
        Rev.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Rev);
        Observer.ObserveError('run');
        ObsTrace(Observer);
        Observer.Expect('run|text', 'ELK Rev Doc Type validate Order');
        Observer.Expect('run|code', 'ClientPageAbort:FormAbort');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0);T.RVDT(Order,x=Quote,cf=0)');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RevCancel')]
    procedure RunModal0_Rev_Empty_NoOnlyFg0()
    var
        Rev: Record "ELK Rev";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Rev.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Rev);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'R.Init;R.Open(/Quote);T.RVNo(ORD-X,x=,cf=0);R.New(ORD-X/Quote,below=Yes);R.AGCR(ORD-X/Quote);H(/,first=No);R.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_NoThenDocTypeFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.SetRange("Doc Type", Hdr."Doc Type"::Order);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);T.VDT(Order,x=Quote,cf=0);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Order/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Order/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_NoFg2_DocTypeFg0()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(2);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Hdr.SetRange("Doc Type", Hdr."Doc Type"::Order);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);T.VDT(Order,x=Quote,cf=0);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Order/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Order/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg1()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(1);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg3()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(3);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg4()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(4);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg5()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(5);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg6()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(6);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg7()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(7);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFgMinus1()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(-1);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkSetRangeEqualEnds()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetRange("No.", 'ORD-X', 'ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkSetFilterEqualRange()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.SetFilter("No.", 'ORD-X..ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg0AndFg2_Same()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(2);
        Hdr.SetRange("No.", 'ORD-X');
        Hdr.FilterGroup(0);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);S.BVNo(ORD-X);T.VNo(ORD-X,x=,cf=0);S.AVNo(ORD-X);L.New(Quote/ORD-X/,below=Yes);S.LNew(ORD-X);L.AGCR(Quote/ORD-X/);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListCancel')]
    procedure RunModal0_Empty_PkFg0AndFg2_Differ()
    var
        Hdr: Record "ELK Hdr";
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Start(false);
        Hdr.FilterGroup(2);
        Hdr.SetRange("No.", 'ORD-Y');
        Hdr.FilterGroup(0);
        Hdr.SetRange("No.", 'ORD-X');
        Result := Page.RunModal(0, Hdr);
        ObsAll(Observer, Result);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('trace', 'L.Init;L.Open(Quote//);L.New(Quote//,below=Yes);S.LNew();L.AGCR(Quote//);H(//,first=No);L.Close');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal0_Plain_Empty_ErrorText()
    var
        Plain: Record "ELK Plain";
        Observer: Codeunit "Probe Observer";
        Result: Action;
        ErrText: Text;
        ErrCode: Text;
        CallerStart: Integer;
        CallerEnd: Integer;
    begin
        // The text names the calling object (the test runner, which differs by host) and the emit version
        // (differs by BC version): the caller is replaced by <caller> here, the Observer replaces the version by n.
        Start(false);
        Plain.SetRange("No.", 'ORD-X');
        asserterror Result := Page.RunModal(0, Plain);
        ErrText := GetLastErrorText();
        ErrCode := GetLastErrorCode();
        ClearLastError();
        CallerStart := ErrText.IndexOf(' from the object ') + StrLen(' from the object ');
        CallerEnd := ErrText.IndexOf('. An object with that ID ');
        if (CallerStart > StrLen(' from the object ')) and (CallerEnd > CallerStart) then
            ErrText := CopyStr(ErrText, 1, CallerStart - 1) + '<caller>' + CopyStr(ErrText, CallerEnd);
        Observer.Observe('run|text', ErrText);
        Observer.Observe('run|code', ErrCode);
        ObsTrace(Observer);
        Observer.Expect('run|text', 'You tried to invoke the Page object with the ID 0 from the object <caller>. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('run|code', 'AL:MetadataNotFound');
        Observer.Expect('trace', '');
        Observer.Expect('rows', '0');
        Observer.Expect('last error', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure WsCancel(var P: TestPage "ELK Worksheet")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure RevCancel(var P: TestPage "ELK Rev List")
    var
        No: Text;
        DocType: Text;
        IsFirst: Boolean;
    begin
        No := P."No.".Value;
        DocType := P."Doc Type".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2,first=%3)', No, DocType, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure ListCancel(var P: TestPage "ELK List")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure ListOK(var P: TestPage "ELK List")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure EdCancel(var P: TestPage "ELK List Ed")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure NoInsCancel(var P: TestPage "ELK List NoIns")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure TempCancel(var P: TestPage "ELK List Temp")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure CardCancel(var P: TestPage "ELK Card")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure CardOK(var P: TestPage "ELK Card")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure EdOK(var P: TestPage "ELK List Ed")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainCancel(var P: TestPage "ELK Plain List")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure WsOK(var P: TestPage "ELK Worksheet")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := P."Doc Type".Value;
        No := P."No.".Value;
        Grp := P."Group Code".Value;
        IsFirst := P.First();
        Log.Add(StrSubstNo('H(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
        P.OK().Invoke();
    end;

    local procedure Start(WithRow: Boolean)
    var
        Hdr: Record "ELK Hdr";
        Plain: Record "ELK Plain";
        Rev: Record "ELK Rev";
    begin
        Hdr.DeleteAll();
        Plain.DeleteAll();
        Rev.DeleteAll();
        if WithRow then begin
            Hdr."Doc Type" := Hdr."Doc Type"::Order;
            Hdr."No." := 'ORD-001';
            Hdr."Group Code" := 'GRP-A';
            Hdr.Insert(false);
        end;
        Log.Reset();
        ClearLastError();
    end;

    local procedure ObsListTP(var TP: TestPage "ELK List")
    var
        DocType: Text;
        No: Text;
        Grp: Text;
        IsFirst: Boolean;
    begin
        DocType := TP."Doc Type".Value;
        No := TP."No.".Value;
        Grp := TP."Group Code".Value;
        IsFirst := TP.First();
        Log.Add(StrSubstNo('TP(%1/%2/%3,first=%4)', DocType, No, Grp, IsFirst));
    end;

    local procedure ObsTrace(var Observer: Codeunit "Probe Observer")
    var
        Hdr: Record "ELK Hdr";
    begin
        Observer.Observe('trace', Log.Value());
        Observer.Observe('rows', Format(Hdr.Count()));
        Observer.Observe('last error', GetLastErrorText());
    end;

    local procedure ObsAll(var Observer: Codeunit "Probe Observer"; Result: Action)
    begin
        Observer.Observe('action', Format(Result));
        ObsTrace(Observer);
    end;
}
