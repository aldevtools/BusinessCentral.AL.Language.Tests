// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-getrecord-method
// Scope: in-scope
// Fixtures used: GRL Plain (76590), GRL Val (76591), GRL New (76592) and their List pages (76590-76592), all in
//   GetRecordAfterEmptyLookupObjects.al; Probe Observer (69160).
//
// The caller's record after Page.RunModal(<page id>, Rec) opened over a view with no rows (runner PR 10144, review
// round 2). The return value is used. Closes: TestPage ModalPageHandler that invokes Cancel (TpCancel), returns without
// any action (TpNoAction), calls TP.Close() (TpClose), or invokes OK on no row under asserterror and returns
// (TpOKCaught); Page-typed ModalPageHandler that sets LookupOK or LookupCancel. Filters: none; "No." = ORD-X (key,
// filter group 0); "Grp Code" = GX (non-key). Views: an empty table, and a table whose only row (Order/ORD-A/G1) the
// filter excludes. Tables: GRL Plain, GRL Val (OnValidate of "No." writes Descr), GRL New (OnNewRecord writes Note).
//
// Facts (BC 27.5, 28.5 and 29.0 gave the same results; the same as Page.RunModal(0, Rec)):
// - TpCancel, TpNoAction and TpOKCaught: the action is LookupCancel and the caller's record gets the stamped key, the
//   OnValidate write (Descr) and the OnNewRecord write (Note, also with no filter or the non-key filter); it keeps its
//   filter. No row.
// - Page-typed LookupOK and LookupCancel: the action is the one the handler set; the caller's record stays blank.
// - TpClose: RunModal raises "The RunModal procedure could not close the page <id> as it has already been closed."
//   (code TestCodeUnit); the caller's record stays blank.
// - TpOKCaught and TpClose tests do not count the rows afterwards: the asserterror rollback goes back to the last
//   commit, so the count depends on the test before it.
// Not in the matrix: OK on no row without asserterror in the handler (the test fails with TestActionNotFound and an
// asserterror around Page.RunModal does not catch it, as with RunModal(0, Rec)).
//
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (standalone app first); every literal asserted
// below is what those tiers produced, the same on all three. The corpus CI matrix checks them again.

codeunit 76599 "GRL RunModalId Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModalId_Empty_NoFilter_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModalId_Empty_NoFilter_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModalId_Empty_NoFilter_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModalId_Empty_KeyFg0_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModalId_Empty_KeyFg0_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModalId_Empty_KeyFg0_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModalId_Hidden_KeyFg0_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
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
    procedure RunModalId_Hidden_KeyFg0_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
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
    procedure RunModalId_Hidden_KeyFg0_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModalId_Empty_NonKey_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModalId_Empty_NonKey_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModalId_Empty_NonKey_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpCancel')]
    procedure RunModalId_Hidden_NonKey_Plain_TpCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpCancel')]
    procedure RunModalId_Hidden_NonKey_Val_TpCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpCancel')]
    procedure RunModalId_Hidden_NonKey_New_TpCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpNoAction')]
    procedure RunModalId_Empty_NoFilter_Plain_TpNoAction()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpNoAction')]
    procedure RunModalId_Empty_NoFilter_Val_TpNoAction()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpNoAction')]
    procedure RunModalId_Empty_NoFilter_New_TpNoAction()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpNoAction')]
    procedure RunModalId_Empty_KeyFg0_Plain_TpNoAction()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpNoAction')]
    procedure RunModalId_Empty_KeyFg0_Val_TpNoAction()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpNoAction')]
    procedure RunModalId_Empty_KeyFg0_New_TpNoAction()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpNoAction')]
    procedure RunModalId_Hidden_KeyFg0_Plain_TpNoAction()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpNoAction')]
    procedure RunModalId_Hidden_KeyFg0_Val_TpNoAction()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpNoAction')]
    procedure RunModalId_Hidden_KeyFg0_New_TpNoAction()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpNoAction')]
    procedure RunModalId_Empty_NonKey_Plain_TpNoAction()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpNoAction')]
    procedure RunModalId_Empty_NonKey_Val_TpNoAction()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpNoAction')]
    procedure RunModalId_Empty_NonKey_New_TpNoAction()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpNoAction')]
    procedure RunModalId_Hidden_NonKey_Plain_TpNoAction()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpNoAction')]
    procedure RunModalId_Hidden_NonKey_Val_TpNoAction()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpNoAction')]
    procedure RunModalId_Hidden_NonKey_New_TpNoAction()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpClose')]
    procedure RunModalId_Empty_NoFilter_Plain_TpClose()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        asserterror Page.RunModal(Page::"GRL Plain List", R);
        Observer.ObserveError('runmodal');
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76590 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpClose')]
    procedure RunModalId_Empty_NoFilter_Val_TpClose()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        asserterror Page.RunModal(Page::"GRL Val List", R);
        Observer.ObserveError('runmodal');
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76591 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpClose')]
    procedure RunModalId_Empty_NoFilter_New_TpClose()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        asserterror Page.RunModal(Page::"GRL New List", R);
        Observer.ObserveError('runmodal');
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76592 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpClose')]
    procedure RunModalId_Empty_KeyFg0_Plain_TpClose()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        asserterror Page.RunModal(Page::"GRL Plain List", R);
        Observer.ObserveError('runmodal');
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76590 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpClose')]
    procedure RunModalId_Empty_KeyFg0_Val_TpClose()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        asserterror Page.RunModal(Page::"GRL Val List", R);
        Observer.ObserveError('runmodal');
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76591 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpClose')]
    procedure RunModalId_Empty_KeyFg0_New_TpClose()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        asserterror Page.RunModal(Page::"GRL New List", R);
        Observer.ObserveError('runmodal');
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76592 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpClose')]
    procedure RunModalId_Hidden_KeyFg0_Plain_TpClose()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        asserterror Page.RunModal(Page::"GRL Plain List", R);
        Observer.ObserveError('runmodal');
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76590 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpClose')]
    procedure RunModalId_Hidden_KeyFg0_Val_TpClose()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        asserterror Page.RunModal(Page::"GRL Val List", R);
        Observer.ObserveError('runmodal');
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76591 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpClose')]
    procedure RunModalId_Hidden_KeyFg0_New_TpClose()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        asserterror Page.RunModal(Page::"GRL New List", R);
        Observer.ObserveError('runmodal');
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76592 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpClose')]
    procedure RunModalId_Empty_NonKey_Plain_TpClose()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        asserterror Page.RunModal(Page::"GRL Plain List", R);
        Observer.ObserveError('runmodal');
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76590 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpClose')]
    procedure RunModalId_Empty_NonKey_Val_TpClose()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        asserterror Page.RunModal(Page::"GRL Val List", R);
        Observer.ObserveError('runmodal');
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76591 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpClose')]
    procedure RunModalId_Empty_NonKey_New_TpClose()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        asserterror Page.RunModal(Page::"GRL New List", R);
        Observer.ObserveError('runmodal');
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76592 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpClose')]
    procedure RunModalId_Hidden_NonKey_Plain_TpClose()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        asserterror Page.RunModal(Page::"GRL Plain List", R);
        Observer.ObserveError('runmodal');
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76590 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpClose')]
    procedure RunModalId_Hidden_NonKey_Val_TpClose()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        asserterror Page.RunModal(Page::"GRL Val List", R);
        Observer.ObserveError('runmodal');
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76591 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpClose')]
    procedure RunModalId_Hidden_NonKey_New_TpClose()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        asserterror Page.RunModal(Page::"GRL New List", R);
        Observer.ObserveError('runmodal');
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('runmodal|text', 'The RunModal procedure could not close the page 76592 as it has already been closed.');
        Observer.Expect('runmodal|code', 'TestCodeUnit');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpOKCaught')]
    procedure RunModalId_Empty_NoFilter_Plain_TpOKCaught()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpOKCaught')]
    procedure RunModalId_Empty_NoFilter_Val_TpOKCaught()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpOKCaught')]
    procedure RunModalId_Empty_NoFilter_New_TpOKCaught()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpOKCaught')]
    procedure RunModalId_Empty_KeyFg0_Plain_TpOKCaught()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpOKCaught')]
    procedure RunModalId_Empty_KeyFg0_Val_TpOKCaught()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpOKCaught')]
    procedure RunModalId_Empty_KeyFg0_New_TpOKCaught()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpOKCaught')]
    procedure RunModalId_Hidden_KeyFg0_Plain_TpOKCaught()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote/ORD-X///');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpOKCaught')]
    procedure RunModalId_Hidden_KeyFg0_Val_TpOKCaught()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote/ORD-X//V-ORD-X/');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpOKCaught')]
    procedure RunModalId_Hidden_KeyFg0_New_TpOKCaught()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote/ORD-X///N-ORD-X');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpOKCaught')]
    procedure RunModalId_Empty_NonKey_Plain_TpOKCaught()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpOKCaught')]
    procedure RunModalId_Empty_NonKey_Val_TpOKCaught()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpOKCaught')]
    procedure RunModalId_Empty_NonKey_New_TpOKCaught()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainTpOKCaught')]
    procedure RunModalId_Hidden_NonKey_Plain_TpOKCaught()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsPlain(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValTpOKCaught')]
    procedure RunModalId_Hidden_NonKey_Val_TpOKCaught()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsVal(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewTpOKCaught')]
    procedure RunModalId_Hidden_NonKey_New_TpOKCaught()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        Observer.Observe('last error', GetLastErrorText());
        ObsNew(Observer, 'caller', R, false);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('last error', 'The built-in action = OK is not found on the page.');
        Observer.Expect('caller', 'Quote////N-');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupOK')]
    procedure RunModalId_Empty_NoFilter_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupOK')]
    procedure RunModalId_Empty_NoFilter_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupOK')]
    procedure RunModalId_Empty_NoFilter_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupOK')]
    procedure RunModalId_Empty_KeyFg0_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupOK')]
    procedure RunModalId_Empty_KeyFg0_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupOK')]
    procedure RunModalId_Empty_KeyFg0_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupOK')]
    procedure RunModalId_Hidden_KeyFg0_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupOK')]
    procedure RunModalId_Hidden_KeyFg0_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupOK')]
    procedure RunModalId_Hidden_KeyFg0_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupOK')]
    procedure RunModalId_Empty_NonKey_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupOK')]
    procedure RunModalId_Empty_NonKey_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupOK')]
    procedure RunModalId_Empty_NonKey_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupOK')]
    procedure RunModalId_Hidden_NonKey_Plain_LookupOK()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupOK')]
    procedure RunModalId_Hidden_NonKey_Val_LookupOK()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupOK')]
    procedure RunModalId_Hidden_NonKey_New_LookupOK()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupCancel')]
    procedure RunModalId_Empty_NoFilter_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupCancel')]
    procedure RunModalId_Empty_NoFilter_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupCancel')]
    procedure RunModalId_Empty_NoFilter_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3)');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupCancel')]
    procedure RunModalId_Empty_KeyFg0_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupCancel')]
    procedure RunModalId_Empty_KeyFg0_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupCancel')]
    procedure RunModalId_Empty_KeyFg0_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupCancel')]
    procedure RunModalId_Hidden_KeyFg0_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupCancel')]
    procedure RunModalId_Hidden_KeyFg0_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupCancel')]
    procedure RunModalId_Hidden_KeyFg0_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("No.", 'ORD-X');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field3=1(ORD-X))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupCancel')]
    procedure RunModalId_Empty_NonKey_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupCancel')]
    procedure RunModalId_Empty_NonKey_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupCancel')]
    procedure RunModalId_Empty_NonKey_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(false);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '0');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupCancel')]
    procedure RunModalId_Hidden_NonKey_Plain_LookupCancel()
    var
        R: Record "GRL Plain";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Plain List", R);
        Observer.Observe('action', Format(A));
        ObsPlain(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValLookupCancel')]
    procedure RunModalId_Hidden_NonKey_Val_LookupCancel()
    var
        R: Record "GRL Val";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL Val List", R);
        Observer.Observe('action', Format(A));
        ObsVal(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NewLookupCancel')]
    procedure RunModalId_Hidden_NonKey_New_LookupCancel()
    var
        R: Record "GRL New";
        Observer: Codeunit "Probe Observer";
        A: Action;
    begin
        Start(true);
        Observer.Observe('rows before', Format(R.Count()));
        R.SetRange("Grp Code", 'GX');
        A := Page.RunModal(Page::"GRL New List", R);
        Observer.Observe('action', Format(A));
        ObsNew(Observer, 'caller', R, true);
        Observer.Expect('rows before', '1');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('caller', 'Quote////');
        Observer.Expect('caller find', 'No');
        Observer.Expect('caller view', 'VERSION(1) SORTING(Field1,Field3) WHERE(Field4=1(GX))');
        Observer.Expect('caller rows', '1');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PlainTpCancel(var TP: TestPage "GRL Plain List")
    begin
        TP.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainTpNoAction(var TP: TestPage "GRL Plain List")
    begin
    end;

    [ModalPageHandler]
    procedure PlainTpClose(var TP: TestPage "GRL Plain List")
    begin
        TP.Close();
    end;

    [ModalPageHandler]
    procedure PlainTpOKCaught(var TP: TestPage "GRL Plain List")
    begin
        asserterror TP.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlainLookupOK(var P: Page "GRL Plain List"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure PlainLookupCancel(var P: Page "GRL Plain List"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure ValTpCancel(var TP: TestPage "GRL Val List")
    begin
        TP.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure ValTpNoAction(var TP: TestPage "GRL Val List")
    begin
    end;

    [ModalPageHandler]
    procedure ValTpClose(var TP: TestPage "GRL Val List")
    begin
        TP.Close();
    end;

    [ModalPageHandler]
    procedure ValTpOKCaught(var TP: TestPage "GRL Val List")
    begin
        asserterror TP.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ValLookupOK(var P: Page "GRL Val List"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure ValLookupCancel(var P: Page "GRL Val List"; var Response: Action)
    begin
        Response := Action::LookupCancel;
    end;

    [ModalPageHandler]
    procedure NewTpCancel(var TP: TestPage "GRL New List")
    begin
        TP.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure NewTpNoAction(var TP: TestPage "GRL New List")
    begin
    end;

    [ModalPageHandler]
    procedure NewTpClose(var TP: TestPage "GRL New List")
    begin
        TP.Close();
    end;

    [ModalPageHandler]
    procedure NewTpOKCaught(var TP: TestPage "GRL New List")
    begin
        asserterror TP.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure NewLookupOK(var P: Page "GRL New List"; var Response: Action)
    begin
        Response := Action::LookupOK;
    end;

    [ModalPageHandler]
    procedure NewLookupCancel(var P: Page "GRL New List"; var Response: Action)
    begin
        Response := Action::LookupCancel;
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
        ClearLastError();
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

    local procedure ObsPlain(var Observer: Codeunit "Probe Observer"; Name: Text; var R: Record "GRL Plain"; WithRows: Boolean)
    var
        C: Record "GRL Plain";
        All: Record "GRL Plain";
    begin
        Observer.Observe(Name, StrSubstNo('%1/%2/%3/%4/%5', R."Doc Type", R."No.", R."Grp Code", R.Descr, R.Note));
        C.Copy(R);
        Observer.Observe(Name + ' find', Format(C.Find('=')));
        Observer.Observe(Name + ' view', R.GetView(false));
        if WithRows then
            Observer.Observe(Name + ' rows', Format(All.Count()));
    end;

    local procedure ObsVal(var Observer: Codeunit "Probe Observer"; Name: Text; var R: Record "GRL Val"; WithRows: Boolean)
    var
        C: Record "GRL Val";
        All: Record "GRL Val";
    begin
        Observer.Observe(Name, StrSubstNo('%1/%2/%3/%4/%5', R."Doc Type", R."No.", R."Grp Code", R.Descr, R.Note));
        C.Copy(R);
        Observer.Observe(Name + ' find', Format(C.Find('=')));
        Observer.Observe(Name + ' view', R.GetView(false));
        if WithRows then
            Observer.Observe(Name + ' rows', Format(All.Count()));
    end;

    local procedure ObsNew(var Observer: Codeunit "Probe Observer"; Name: Text; var R: Record "GRL New"; WithRows: Boolean)
    var
        C: Record "GRL New";
        All: Record "GRL New";
    begin
        Observer.Observe(Name, StrSubstNo('%1/%2/%3/%4/%5', R."Doc Type", R."No.", R."Grp Code", R.Descr, R.Note));
        C.Copy(R);
        Observer.Observe(Name + ' find', Format(C.Find('=')));
        Observer.Observe(Name + ' view', R.GetView(false));
        if WithRows then
            Observer.Observe(Name + ' rows', Format(All.Count()));
    end;

}
