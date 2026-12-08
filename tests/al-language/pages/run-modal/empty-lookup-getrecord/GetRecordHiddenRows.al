// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-getrecord-method
// Scope: in-scope
// Fixtures used: GRL Plain (76590), GRL Val (76591), GRL New (76592) and their List pages (76590-76592), all in
//   GetRecordAfterEmptyLookupObjects.al; Probe Observer (69160).
//
// Page.GetRecord, and the record the caller holds, after a lookup page opens over a view with no rows (runner issue
// 10142, follow-up of 10118). Openers: a Page variable (SetTableView, LookupMode(true), RunModal, GetRecord) and
// Page.RunModal(0, Rec) with its return value used. Closes: a Page-typed ModalPageHandler that sets LookupOK or
// LookupCancel, and a TestPage-typed handler that invokes Cancel. Filters: none; a single-value key filter in filter
// group 0, 1 or 2; both key fields; a key and a non-key filter (group 0 or 2); a range on the key. Tables: GRL Plain
// (no trigger), GRL Val (the OnValidate of "No." writes Descr), GRL New (the page's OnNewRecord writes Note). Views:
// an empty table, and a table whose only row the filter excludes. A record is shown as DocType/No./Grp/Descr/Note.
//
// Facts (BC 27.5, 28.5 and 29.0 gave the same results):
// - Page-typed handler (LookupOK or LookupCancel): GetRecord returns a blank record and the caller's record stays
//   blank, for every filter, table and view. No stamped value and no trigger write reaches either.
// - TestPage handler that invokes Cancel, Page variable: GetRecord returns the page's record as the open left it:
//   the single-value key filters stamped (filter group 0, 1 or 2; a non-key filter and a range are not stamped),
//   plus what the key's OnValidate wrote (Descr) and what OnNewRecord wrote (Note, also with no filter or a range).
//   The record has no row (Find('=') is false) and carries no filters. The caller's record stays blank.
// - TestPage Cancel, Page.RunModal(0, Rec): the caller's record gets the same values (stamped key, OnValidate and
//   OnNewRecord writes) and keeps its filters, although the action is LookupCancel.
// - The same with rows that the filter excludes. No row is inserted.
// - A filter in filter group 1 applies to every record variable of the table in the session: with it set, Count of
//   another variable skips the excluded row ('rows' 0 in the Hidden tests of GetRecordGlobalFilter.al). It stays
//   after the test, so every test there removes it at the end.
// Not measured here: a TestPage OK on no row (TestActionNotFound) leaves the page open and breaks the tests after it;
// Y68LookupGetRecord.al pins that error.
//
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (standalone app first); every literal asserted
// below is what those tiers produced, the same on all three. The corpus CI matrix checks them again.

codeunit 76595 "GRL Hidden Rows Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure PageVar_Hidden_KeyFg0_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure PageVar_Hidden_KeyFg0_Val_LookupOK()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure PageVar_Hidden_KeyFg0_New_LookupOK()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure PageVar_Hidden_KeyFg0_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure PageVar_Hidden_KeyFg0_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure PageVar_Hidden_KeyFg0_New_LookupCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure PageVar_Hidden_KeyFg0_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure PageVar_Hidden_KeyFg0_Val_TpCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure PageVar_Hidden_KeyFg0_New_TpCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure PageVar_Hidden_KeyFg2_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure PageVar_Hidden_KeyFg2_Val_LookupOK()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure PageVar_Hidden_KeyFg2_New_LookupOK()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure PageVar_Hidden_KeyFg2_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure PageVar_Hidden_KeyFg2_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure PageVar_Hidden_KeyFg2_New_LookupCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure PageVar_Hidden_KeyFg2_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure PageVar_Hidden_KeyFg2_Val_TpCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure PageVar_Hidden_KeyFg2_New_TpCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure PageVar_Hidden_TwoKeys_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure PageVar_Hidden_TwoKeys_Val_LookupOK()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure PageVar_Hidden_TwoKeys_New_LookupOK()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure PageVar_Hidden_TwoKeys_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure PageVar_Hidden_TwoKeys_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure PageVar_Hidden_TwoKeys_New_LookupCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure PageVar_Hidden_TwoKeys_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Order/ORD-X///');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure PageVar_Hidden_TwoKeys_Val_TpCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Order/ORD-X//V-ORD-X/');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure PageVar_Hidden_TwoKeys_New_TpCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Order/ORD-X///N-ORD-X');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure PageVar_Hidden_KeyAndNonKey_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure PageVar_Hidden_KeyAndNonKey_Val_LookupOK()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure PageVar_Hidden_KeyAndNonKey_New_LookupOK()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure PageVar_Hidden_KeyAndNonKey_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure PageVar_Hidden_KeyAndNonKey_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure PageVar_Hidden_KeyAndNonKey_New_LookupCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure PageVar_Hidden_KeyAndNonKey_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure PageVar_Hidden_KeyAndNonKey_Val_TpCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure PageVar_Hidden_KeyAndNonKey_New_TpCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_Val_LookupOK()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_New_LookupOK()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_New_LookupCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_Val_TpCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure PageVar_Hidden_KeyAndNonKeyFg2_New_TpCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure PageVar_Hidden_Range_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure PageVar_Hidden_Range_Val_LookupOK()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure PageVar_Hidden_Range_New_LookupOK()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure PageVar_Hidden_Range_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure PageVar_Hidden_Range_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure PageVar_Hidden_Range_New_LookupCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure PageVar_Hidden_Range_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Got: Record "GRL Plain";
        Pg: Page "GRL Plain List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsPlain(Observer, 'getrecord', Got);
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure PageVar_Hidden_Range_Val_TpCancel()
    var
        R: Record "GRL Val";
        Got: Record "GRL Val";
        Pg: Page "GRL Val List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsVal(Observer, 'getrecord', Got);
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure PageVar_Hidden_Range_New_TpCancel()
    var
        R: Record "GRL New";
        Got: Record "GRL New";
        Pg: Page "GRL New List";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        Pg.SetTableView(R);
        Pg.LookupMode(true);
        A := Pg.RunModal();
        Observer.Observe('action', Format(A));
        Pg.GetRecord(Got);
        ObsNew(Observer, 'getrecord', Got);
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('getrecord', 'Quote////N-');
        Observer.Expect('getrecord find', 'No');
        Observer.Expect('getrecord view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('getrecord rows', '1');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure RunModal0_Hidden_KeyFg0_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure RunModal0_Hidden_KeyFg0_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure RunModal0_Hidden_KeyFg0_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure RunModal0_Hidden_KeyFg0_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure RunModal0_Hidden_KeyFg0_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure RunModal0_Hidden_KeyFg0_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModal0_Hidden_KeyFg0_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModal0_Hidden_KeyFg0_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModal0_Hidden_KeyFg0_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure RunModal0_Hidden_KeyFg2_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure RunModal0_Hidden_KeyFg2_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure RunModal0_Hidden_KeyFg2_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure RunModal0_Hidden_KeyFg2_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure RunModal0_Hidden_KeyFg2_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure RunModal0_Hidden_KeyFg2_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModal0_Hidden_KeyFg2_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModal0_Hidden_KeyFg2_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModal0_Hidden_KeyFg2_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.FilterGroup(2);
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure RunModal0_Hidden_TwoKeys_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure RunModal0_Hidden_TwoKeys_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure RunModal0_Hidden_TwoKeys_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure RunModal0_Hidden_TwoKeys_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure RunModal0_Hidden_TwoKeys_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure RunModal0_Hidden_TwoKeys_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModal0_Hidden_TwoKeys_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Order/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModal0_Hidden_TwoKeys_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Order/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModal0_Hidden_TwoKeys_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Doc Type", R."Doc Type"::Order);
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Order/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field1=1(1),Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure RunModal0_Hidden_KeyAndNonKey_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure RunModal0_Hidden_KeyAndNonKey_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure RunModal0_Hidden_KeyAndNonKey_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure RunModal0_Hidden_KeyAndNonKey_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure RunModal0_Hidden_KeyAndNonKey_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure RunModal0_Hidden_KeyAndNonKey_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModal0_Hidden_KeyAndNonKey_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModal0_Hidden_KeyAndNonKey_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModal0_Hidden_KeyAndNonKey_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.SetRange("Grp Code", 'G1');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X),Field4=1(G1))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModal0_Hidden_KeyAndNonKeyFg2_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        R.FilterGroup(2);
        R.SetRange("Grp Code", 'G1');
        R.FilterGroup(0);
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgOK')]
    procedure RunModal0_Hidden_Range_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgOK')]
    procedure RunModal0_Hidden_Range_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgOK')]
    procedure RunModal0_Hidden_Range_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainPgCancel')]
    procedure RunModal0_Hidden_Range_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValPgCancel')]
    procedure RunModal0_Hidden_Range_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewPgCancel')]
    procedure RunModal0_Hidden_Range_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModal0_Hidden_Range_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModal0_Hidden_Range_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModal0_Hidden_Range_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'P', 'Z');
        A := Page.RunModal(0, R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(P..Z))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PlainPgOK(var P: Page "GRL Plain List"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure PlainPgCancel(var P: Page "GRL Plain List"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure PlainTpCancel(var TP: TestPage "GRL Plain List")
    begin
        TP.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure ValPgOK(var P: Page "GRL Val List"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure ValPgCancel(var P: Page "GRL Val List"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure ValTpCancel(var TP: TestPage "GRL Val List")
    begin
        TP.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure NewPgOK(var P: Page "GRL New List"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure NewPgCancel(var P: Page "GRL New List"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure NewTpCancel(var TP: TestPage "GRL New List")
    begin
        TP.Cancel().Invoke();
    end;

    local procedure Start(WithRow: Boolean)
    var
        P: Record "GRL Plain";
        V: Record "GRL Val";
        N: Record "GRL New";
    begin
        P.DeleteAll();
        V.DeleteAll();
        N.DeleteAll();
        if WithRow then begin
            P."Doc Type" := P."Doc Type"::Order;
            P."No." := 'ORD-A';
            P."Grp Code" := 'G1';
            P.Insert(false);
            V."Doc Type" := V."Doc Type"::Order;
            V."No." := 'ORD-A';
            V."Grp Code" := 'G1';
            V.Insert(false);
            N."Doc Type" := N."Doc Type"::Order;
            N."No." := 'ORD-A';
            N."Grp Code" := 'G1';
            N.Insert(false);
        end;
    end;

    local procedure ObsPlain(var Observer: Codeunit "Probe Observer"; Name: Text; var R: Record "GRL Plain")
    var
        C: Record "GRL Plain";
        All: Record "GRL Plain";
    begin
        Observer.Observe(Name, StrSubstNo('%1/%2/%3/%4/%5', R."Doc Type", R."No.", R."Grp Code", R.Descr, R.Note));
        C.Copy(R);
        Observer.Observe(Name + ' find', Format(C.Find('=')));
        Observer.Observe(Name + ' view', R.GetView(false));
        Observer.Observe(Name + ' rows', Format(All.Count()));
    end;

    local procedure ObsVal(var Observer: Codeunit "Probe Observer"; Name: Text; var R: Record "GRL Val")
    var
        C: Record "GRL Val";
        All: Record "GRL Val";
    begin
        Observer.Observe(Name, StrSubstNo('%1/%2/%3/%4/%5', R."Doc Type", R."No.", R."Grp Code", R.Descr, R.Note));
        C.Copy(R);
        Observer.Observe(Name + ' find', Format(C.Find('=')));
        Observer.Observe(Name + ' view', R.GetView(false));
        Observer.Observe(Name + ' rows', Format(All.Count()));
    end;

    local procedure ObsNew(var Observer: Codeunit "Probe Observer"; Name: Text; var R: Record "GRL New")
    var
        C: Record "GRL New";
        All: Record "GRL New";
    begin
        Observer.Observe(Name, StrSubstNo('%1/%2/%3/%4/%5', R."Doc Type", R."No.", R."Grp Code", R.Descr, R.Note));
        C.Copy(R);
        Observer.Observe(Name + ' find', Format(C.Find('=')));
        Observer.Observe(Name + ' view', R.GetView(false));
        Observer.Observe(Name + ' rows', Format(All.Count()));
    end;
}
