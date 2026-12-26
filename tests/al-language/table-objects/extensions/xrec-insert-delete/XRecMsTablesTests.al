// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tables "XA XSM Many8" (54100), "XA XSM Many10" (54101), "XA XSM Own" (54102), "XA XSM Parent"
//   (54103), the log "XA XSM Log" (54104) and "XA XSM Events" (54105); table extensions in XApp B (54120-54132), XApp C (54140-54150) and
//   XApp D (54160-54170); the main app's extensions and codeunits in XRecMsTablesObjects.al (54201-54203, 54210-54215, 54217-54222); Base Application
//   tables Sales Header, Sales Line, Item, Location, Purchase Header, Vendor and Sales Invoice Header (rows with codes XSM.. only, written inside
//   the tests and deleted with DeleteAll(false) at the start of each test)
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of table extensions of Microsoft tables that
//   partner apps extend (Sales Header, Sales Line, Item, Location, Purchase Header, Vendor, Sales Invoice Header), with extensions in XApp B
//   (all six triggers), XApp C (OnAfterInsert and OnAfterDelete), XApp D (OnBeforeInsert) and this app (all six, on every table but Sales Invoice Header, see below); what xRec holds after the
//   Microsoft table's own OnInsert and OnDelete ran; a table whose own trigger runs one record method on Rec (Validate, TestField, GetFilter,
//   LockTable, CalcFields, a Get of another row, Modify, SetRange, a table procedure that reads xRec); a table with eight and a table with ten
//   extensions; Insert(true) and Delete(true) from the test method, from the OnRun of a codeunit started by Codeunit.Run, from the OnInsert
//   and OnDelete of another table, from an event subscriber, after TransferFields (Sales Invoice Header from a Sales Header) and with a single
//   value SetRange on the record; a Location extension whose OnAfterInsert and OnAfterDelete pass Rec to a codeunit procedure that reads the
//   xRec of its table extension procedure, and one that calls Validate on an extension field whose OnValidate does that.
//   Each log line reads: trigger tag, r= (Rec: key, the field the caller validated, whether a field the table sets itself is still empty),
//   x= (the same for xRec, read in a local procedure), f= (Format(xRec) = Format(Rec)), rp= (xRec read in a table extension procedure).
// Facts (BC 27.5, 28.5 and 29.0 gave the same values in a standalone app with all extensions in one app; the corpus run differs only in
//   the order of apps: XApp B, then XApp D, then XApp C, then this app):
//   - In every insert and delete trigger of every extension (OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete,
//     OnAfterDelete) xRec holds the record as the caller passed it to Insert(true) or as Get read it for Delete(true): key, the field the
//     caller validated and a field the table's own trigger sets later. Read inline, in a local procedure and in a table extension
//     procedure, it is the same. The table's own OnInsert and OnDelete does not change it: on Sales Header, Purchase Header, Item and Vendor
//     the table sets a date in Rec (r shows No from OnInsert on, x keeps Yes and Format(xRec) = Format(Rec) turns No), on Sales Line,
//     Location and Sales Invoice Header it sets nothing the log shows.
//   - The same holds with one to eight and ten extensions (XA XSM Many8 and Many10; Rec and xRec equal at every trigger), with a single
//     value SetRange on the caller's record, and from the OnRun of a codeunit started by Codeunit.Run, from the OnInsert and OnDelete
//     of another table, from an event subscriber and after TransferFields.
//   - A record method on Rec in the table's own OnInsert or OnDelete (Validate, TestField, GetFilter, LockTable, CalcFields, SetRange,
//     a table procedure) changes Rec only (Validate: r shows the new Aux, x keeps the old); xRec stays the caller's record. Get of another
//     row into Rec in the table's own OnDelete makes the later triggers see the other row in Rec and still the caller's row in xRec (the
//     same Get in OnInsert would insert that row again: not probed, a duplicate key raises only at the end of the test).
//     Modify in the table's own OnInsert raises DB:RecordNotFound after the extensions' OnBeforeInsert ran; in OnDelete it raises nothing.
//   - A Location extension that passes Rec from OnAfterInsert or OnAfterDelete to a codeunit procedure reading xRec through a table
//     extension procedure, or validates an extension field whose OnValidate does that, reads the caller's xRec.
//   - Sales Invoice Header: Delete(true) raises the Dialog error about Allow Document Deletion Before after OnBeforeDelete ran.
// Not measured: Modify, Rename and ModifyAll of these tables (other probes); extensions of Microsoft apps on these tables (no such extension in
//   the corpus app set); RecordRef, pages and reports as caller; TryFunction callers (the test session runs with DisableWriteInsideTryFunctions);
//   Insert and Delete with other open modes of the extensions' triggers than the ones above; the order of apps beyond what the log shows;
//   Insert(false), Insert() and Delete(false) (they run no trigger); the Microsoft codeunit chains of posting (the posting codeunits are not run).
// No main-app extension of Sales Invoice Header: a second table extension of Sales Invoice Header in this app (next to
//   "LT R7144 SIH Ext" of R7144ExtFieldCaption.al) made R7144_FieldCaption_Dutch and R7144_FieldRefCaption_Dutch read 'Payment ID'
//   instead of the nl-NL 'Betalings-ID' on BC 27.5, 28.5 and 29.0 (corpus PR CI, 2026-12-03). Without it they pass again (local
//   BC 29.0). Not measured: which of the two extensions' translation units BC uses, and the same with other tables.
// Subscriber acts (the *_Sub* tests at the end, al-runner issue 6924, a partner suite): an OnBeforeInsertEvent or OnBeforeDeleteEvent
//   subscriber in XApp B ("XB XSV Subs", 54133) runs one act on Rec before the extensions' triggers: read a field (control), Validate the
//   field the extensions log, Validate a second field, assign the field the extensions log, TestField of a key field, FieldCaption,
//   FieldName and TableCaption; on Sales Line, Sales Header, Item and Purchase Header, Insert(true) and Delete(true). The subscriber logs
//   Rec after its act (S.<table>.BIE / BDE). Measured on BC 27.5, 28.5 and 29.0 (same values): what the subscriber writes shows in
//   Rec of every later trigger, never in xRec (the rule XRecPartialDepTests.al measures for an assignment on XApp A's tables), and no
//   act changes xRec. Not measured: two acts in a row in the subscriber, and a Validate of a table extension field (follow-up).
// BC versions: 27, 28, 29

codeunit 54200 "LT XSM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XSM Log";
        XsmMode: Codeunit "XA XSM Mode";
        XptErrorText: Text;
        XptModalErrorText: Text;

    local procedure Start()
    var
        SHx: Record "Sales Header";
        SLx: Record "Sales Line";
        ITx: Record "Item";
        LOx: Record "Location";
        PHx: Record "Purchase Header";
        VEx: Record "Vendor";
        SIx: Record "Sales Invoice Header";
        M8: Record "XA XSM Many8";
        M10: Record "XA XSM Many10";
        Own: Record "XA XSM Own";
        Par: Record "XA XSM Parent";
        Loc: Record Location;
    begin
        SHx.SetFilter("No.", 'XSM*');
        SHx.DeleteAll(false);
        SLx.SetFilter("Document No.", 'XSM*');
        SLx.DeleteAll(false);
        ITx.SetFilter("No.", 'XSM*');
        ITx.DeleteAll(false);
        LOx.SetFilter(Code, 'XSM*');
        LOx.DeleteAll(false);
        PHx.SetFilter("No.", 'XSM*');
        PHx.DeleteAll(false);
        VEx.SetFilter("No.", 'XSM*');
        VEx.DeleteAll(false);
        SIx.SetFilter("No.", 'XSM*');
        SIx.DeleteAll(false);
        M8.DeleteAll(false);
        M10.DeleteAll(false);
        Own.DeleteAll(false);
        Par.DeleteAll(false);
        Loc.SetRange(Code, 'XSMP');
        Loc.DeleteAll(false);
        Log.Reset();
        XsmMode.SetMode('');
    end;

    local procedure Seed(EntryNo: Integer; NewName: Text[30])
    var
        Row: Record "XA XSM Own";
    begin
        Row."Entry No." := EntryNo;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    [Test]
    procedure SalesHeader_Insert_True()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SetRange()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.SetRange("No.", 'XSM100');
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SetRange()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.SetRange("No.", 'XSM100');
        R.Get(R."Document Type"::Order, 'XSM100');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'D.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'M.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'B.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'C.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'M.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l2', 'M.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'B.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'M.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'B.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'C.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'M.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SetRange()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.SetRange("No.", 'XSM100');
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SetRange()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.SetRange("No.", 'XSM100');
        R.Get('XSM100');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l2', 'M.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'B.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'M.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'B.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'C.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'M.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Insert_True()
    var
        R: Record "Location";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R.Code := 'XSM1';
        R.Validate(R."Name", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Delete_True()
    var
        R: Record "Location";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R.Code := 'XSM1';
        R.Validate(R."Name", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM1');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Insert_True_SetRange()
    var
        R: Record "Location";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.SetRange(Code, 'XSM100');
        R.Init();
        R.Code := 'XSM1';
        R.Validate(R."Name", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Delete_True_SetRange()
    var
        R: Record "Location";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R.Code := 'XSM1';
        R.Validate(R."Name", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.SetRange(Code, 'XSM100');
        R.Get('XSM1');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'M.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'B.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'M.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'B.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'C.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'M.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Vendor_Insert_True()
    var
        R: Record "Vendor";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Name", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.VE.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.VE.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.VE.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.VE.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.VE.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.VE.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.VE.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.VE.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Vendor_Delete_True()
    var
        R: Record "Vendor";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Name", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.VE.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l2', 'M.VE.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'B.VE.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'M.VE.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'B.VE.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'C.VE.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'M.VE.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesInvoiceHeader_Insert_True()
    var
        R: Record "Sales Invoice Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSMI1';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'B.SI.BI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l2', 'D.SI.BI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l3', 'B.SI.I r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l4', 'B.SI.AI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l5', 'C.SI.AI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesInvoiceHeader_Delete_True()
    var
        R: Record "Sales Invoice Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSMI1';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSMI1');
        asserterror R.Delete(true);
        Observer.ObserveError('delete');
        ObserveLog(Observer);
        Observer.Expect('delete|text', 'The date Allow Document Deletion Before must be set on the page Sales & Receivables Setup before deleting sales documents.');
        Observer.Expect('delete|code', 'Dialog');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.SI.BD r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Many8_Insert_True()
    var
        R: Record "XA XSM Many8";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Entry No." := 1;
        R.Validate(R.Name, 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('l1', 'B8a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l2', 'B8b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l3', 'D8a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l4', 'D8b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l5', 'C8a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l6', 'C8b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l7', 'M8a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l8', 'M8b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l9', 'T8.I r=1|CALLER x=1|CALLER');
        Observer.Expect('l10', 'B8a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l11', 'B8b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l12', 'D8a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l13', 'D8b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l14', 'C8a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l15', 'C8b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l16', 'M8a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l17', 'M8b.AI r=1|CALLER x=1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Many8_Delete_True()
    var
        R: Record "XA XSM Many8";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Entry No." := 1;
        R.Validate(R.Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'T8.D r=1|CALLER x=1|CALLER');
        Observer.Expect('l2', 'B8a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l3', 'B8b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l4', 'D8a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l5', 'D8b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l6', 'C8a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l7', 'C8b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l8', 'M8a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l9', 'M8b.AD r=1|CALLER x=1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Many10_Insert_True()
    var
        R: Record "XA XSM Many10";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Entry No." := 1;
        R.Validate(R.Name, 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '21');
        Observer.Expect('l1', 'B10a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l2', 'B10b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l3', 'B10c.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l4', 'D10a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l5', 'D10b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l6', 'C10a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l7', 'C10b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l8', 'M10a.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l9', 'M10b.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l10', 'M10c.BI r=1|CALLER x=1|CALLER');
        Observer.Expect('l11', 'T10.I r=1|CALLER x=1|CALLER');
        Observer.Expect('l12', 'B10a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l13', 'B10b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l14', 'B10c.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l15', 'D10a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l16', 'D10b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l17', 'C10a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l18', 'C10b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l19', 'M10a.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l20', 'M10b.AI r=1|CALLER x=1|CALLER');
        Observer.Expect('l21', 'M10c.AI r=1|CALLER x=1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Many10_Delete_True()
    var
        R: Record "XA XSM Many10";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Entry No." := 1;
        R.Validate(R.Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'T10.D r=1|CALLER x=1|CALLER');
        Observer.Expect('l2', 'B10a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l3', 'B10b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l4', 'B10c.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l5', 'D10a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l6', 'D10b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l7', 'C10a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l8', 'C10b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l9', 'M10a.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l10', 'M10b.AD r=1|CALLER x=1|CALLER');
        Observer.Expect('l11', 'M10c.AD r=1|CALLER x=1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Own_None_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l5', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_None_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Validate_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('validate');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.post r=1|CALLER|AUXV x=1|CALLER|AUX0');
        Observer.Expect('l5', 'B.OW.I r=1|CALLER|AUXV x=1|CALLER|AUX0');
        Observer.Expect('l6', 'M.OW.I r=1|CALLER|AUXV x=1|CALLER|AUX0');
        Observer.Expect('l7', 'B.OW.AI r=1|CALLER|AUXV x=1|CALLER|AUX0');
        Observer.Expect('l8', 'M.OW.AI r=1|CALLER|AUXV x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Validate_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('validate');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER|AUXV x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER|AUXV x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER|AUXV x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER|AUXV x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER|AUXV x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Testfield_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('testfield');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l5', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Testfield_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('testfield');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Getfilter_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('getfilter');
        R.SetRange("Entry No.", 1, 5);
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.gf=1..5');
        Observer.Expect('l5', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l9', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Getfilter_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('getfilter');
        R.SetRange("Entry No.", 1, 5);
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.gf=1..5');
        Observer.Expect('l5', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l9', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Locktable_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('locktable');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l5', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Locktable_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('locktable');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Calcfields_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('calcfields');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l5', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Calcfields_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('calcfields');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Setrange_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('setrange');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l5', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Setrange_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('setrange');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Ownproc_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('ownproc');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l4', 'OI.rp=1|CALLER|AUX0');
        Observer.Expect('l5', 'OI.post r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l6', 'B.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l7', 'M.OW.I r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l8', 'B.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l9', 'M.OW.AI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Ownproc_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('ownproc');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.rp=1|CALLER|');
        Observer.Expect('l5', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l9', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Getother_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('getother');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=900|SEED| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=900|SEED| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=900|SEED| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=900|SEED| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=900|SEED| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Modify_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        XsmMode.SetMode('modify');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        asserterror R.Insert(true);
        Observer.ObserveError('insert');
        ObserveLog(Observer);
        Observer.Expect('insert|text', 'The XA XSM Own does not exist. Identification fields and values: Entry No.=''1''');
        Observer.Expect('insert|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'B.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l2', 'M.OW.BI r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Expect('l3', 'OI.pre r=1|CALLER|AUX0 x=1|CALLER|AUX0');
        Observer.Verify();
    end;

    [Test]
    procedure Own_Modify_Delete()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Seed(1, 'CALLER');
        Log.Reset();
        XsmMode.SetMode('modify');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'M.OW.BD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'OD.pre r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'OD.post r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'B.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M.OW.D r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'B.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M.OW.AD r=1|CALLER| x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Insert_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        XsmMode.SetMode('inslo');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Delete_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        XsmMode.SetMode('inslo');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        Log.Reset();
        XsmMode.SetMode('dello');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        XsmMode.SetMode('inssh');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        XsmMode.SetMode('inssh');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        Log.Reset();
        XsmMode.SetMode('delsh');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Insert_FromOtherTableOnInsert()
    var
        Par: Record "XA XSM Parent";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Par."Entry No." := 1;
        Par.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Delete_FromOtherTableOnDelete()
    var
        Par: Record "XA XSM Parent";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Par."Entry No." := 1;
        Par.Insert(true);
        Log.Reset();
        Par.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMP|CALLER|Yes x=XSMP|CALLER|Yes f=Yes rp=XSMP|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Insert_FromSubscriber()
    var
        Events: Codeunit "XA XSM Events";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Events.Raise('inslo');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Delete_FromSubscriber()
    var
        Events: Codeunit "XA XSM Events";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Events.Raise('inslo');
        Log.Reset();
        Events.Raise('dello');
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSM3|CALLER|Yes x=XSM3|CALLER|Yes f=Yes rp=XSM3|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_FromSubscriber()
    var
        Events: Codeunit "XA XSM Events";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Events.Raise('inssh');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesInvoiceHeader_Insert_AfterTransferFields()
    var
        SH: Record "Sales Header";
        SI: Record "Sales Invoice Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XSMI1';
        SH."Your Reference" := 'CALLER';
        SH.Insert(false);
        Log.Reset();
        SI.Init();
        SI.TransferFields(SH);
        SI.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'B.SI.BI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l2', 'D.SI.BI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l3', 'B.SI.I r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l4', 'B.SI.AI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Expect('l5', 'C.SI.AI r=XSMI1|CALLER|Yes x=XSMI1|CALLER|Yes f=Yes rp=XSMI1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Chain_OnAfterInsert_CodeunitProc()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        XsmMode.SetMode('chain1');
        Loc.Init();
        Loc.Code := 'XSM1';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l9', 'chain1 rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Chain_OnAfterInsert_Validate()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        XsmMode.SetMode('chain2');
        Loc.Init();
        Loc.Code := 'XSM1';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l9', 'chain2 rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Chain_OnAfterDelete_CodeunitProc()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Loc.Init();
        Loc.Code := 'XSM1';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
        Log.Reset();
        XsmMode.SetMode('chain1');
        Loc.Get('XSM1');
        Loc.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l8', 'chain1 rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Location_Chain_OnAfterDelete_Validate()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Loc.Init();
        Loc.Code := 'XSM1';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
        Log.Reset();
        XsmMode.SetMode('chain2');
        Loc.Get('XSM1');
        Loc.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSM1|CALLER|Yes x=XSM1|CALLER|Yes f=Yes rp=XSM1|CALLER|Yes');
        Observer.Expect('l8', 'chain2 rp=XSM1|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True_SubReadsField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.read');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SL.BIE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'D.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'M.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'B.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'C.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l9', 'M.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True_SubValidatesShownField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.validate');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SL.BIE r=Order/XSM100/10000|SUBV|Yes');
        Observer.Expect('l2', 'B.SL.BI r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'D.SL.BI r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.BI r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.I r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'M.SL.I r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'B.SL.AI r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'C.SL.AI r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l9', 'M.SL.AI r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True_SubValidatesSecondField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.validate2');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SL.BIE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'D.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'M.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'B.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'C.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l9', 'M.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True_SubAssignsShownField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.assign');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SL.BIE r=Order/XSM100/10000|SUBA|Yes');
        Observer.Expect('l2', 'B.SL.BI r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'D.SL.BI r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.BI r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.I r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'M.SL.I r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'B.SL.AI r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'C.SL.AI r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l9', 'M.SL.AI r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True_SubTestFieldKey()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.testfield');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SL.BIE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'D.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'M.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'B.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'C.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l9', 'M.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Insert_True_SubReadsCaptions()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.captions');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SL.BIE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'D.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'M.SL.BI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'B.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'M.SL.I r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'B.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'C.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l9', 'M.SL.AI r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True_SubReadsField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        XsmMode.SetMode('xsv.read');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SL.BDE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True_SubValidatesShownField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        XsmMode.SetMode('xsv.validate');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SL.BDE r=Order/XSM100/10000|SUBV|Yes');
        Observer.Expect('l2', 'B.SL.BD r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BD r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.D r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.D r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AD r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AD r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AD r=Order/XSM100/10000|SUBV|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True_SubValidatesSecondField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        XsmMode.SetMode('xsv.validate2');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SL.BDE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True_SubAssignsShownField()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        XsmMode.SetMode('xsv.assign');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SL.BDE r=Order/XSM100/10000|SUBA|Yes');
        Observer.Expect('l2', 'B.SL.BD r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BD r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.D r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.D r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AD r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AD r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AD r=Order/XSM100/10000|SUBA|Yes x=Order/XSM100/10000|CALLER|Yes f=No rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True_SubTestFieldKey()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        XsmMode.SetMode('xsv.testfield');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SL.BDE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesLine_Delete_True_SubReadsCaptions()
    var
        R: Record "Sales Line";
        Hdr: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Hdr.Init(); Hdr."Document Type" := Hdr."Document Type"::Order; Hdr."No." := 'XSM100'; Hdr.Insert(false);
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."Document No." := 'XSM100'; R."Line No." := 10000;
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100', 10000);
        XsmMode.SetMode('xsv.captions');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SL.BDE r=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l2', 'B.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l3', 'M.SL.BD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l4', 'B.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l5', 'M.SL.D r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l6', 'B.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l7', 'C.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Expect('l8', 'M.SL.AD r=Order/XSM100/10000|CALLER|Yes x=Order/XSM100/10000|CALLER|Yes f=Yes rp=Order/XSM100/10000|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SubReadsField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.read');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SubValidatesShownField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.validate');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SH.BIE r=Order/XSM100|SUBV|Yes');
        Observer.Expect('l2', 'B.SH.BI r=Order/XSM100|SUBV|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.SH.BI r=Order/XSM100|SUBV|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.SH.BI r=Order/XSM100|SUBV|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.SH.I r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.SH.I r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.SH.AI r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.SH.AI r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.SH.AI r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SubValidatesSecondField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.validate2');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SubAssignsShownField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.assign');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SH.BIE r=Order/XSM100|SUBA|Yes');
        Observer.Expect('l2', 'B.SH.BI r=Order/XSM100|SUBA|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.SH.BI r=Order/XSM100|SUBA|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.SH.BI r=Order/XSM100|SUBA|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.SH.I r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.SH.I r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.SH.AI r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.SH.AI r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.SH.AI r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SubTestFieldKey()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.testfield');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_True_SubReadsCaptions()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.captions');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.SH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.SH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.SH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.SH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SubReadsField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.read');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SubValidatesShownField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.validate');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SH.BDE r=Order/XSM100|SUBV|No');
        Observer.Expect('l2', 'B.SH.BD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.SH.BD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.SH.D r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.SH.D r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.SH.AD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.SH.AD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.SH.AD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SubValidatesSecondField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.validate2');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SubAssignsShownField()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.assign');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SH.BDE r=Order/XSM100|SUBA|No');
        Observer.Expect('l2', 'B.SH.BD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.SH.BD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.SH.D r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.SH.D r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.SH.AD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.SH.AD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.SH.AD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SubTestFieldKey()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.testfield');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_True_SubReadsCaptions()
    var
        R: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.captions');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.SH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.SH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.SH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.SH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SubReadsField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.read');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.IT.BIE r=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SubValidatesShownField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.validate');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.IT.BIE r=XSM100|SUBV|Yes');
        Observer.Expect('l2', 'B.IT.BI r=XSM100|SUBV|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.IT.BI r=XSM100|SUBV|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.IT.BI r=XSM100|SUBV|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.IT.I r=XSM100|SUBV|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.IT.I r=XSM100|SUBV|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.IT.AI r=XSM100|SUBV|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.IT.AI r=XSM100|SUBV|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.IT.AI r=XSM100|SUBV|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SubValidatesSecondField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.validate2');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.IT.BIE r=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SubAssignsShownField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.assign');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.IT.BIE r=XSM100|SUBA|Yes');
        Observer.Expect('l2', 'B.IT.BI r=XSM100|SUBA|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.IT.BI r=XSM100|SUBA|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.IT.BI r=XSM100|SUBA|Yes x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.IT.I r=XSM100|SUBA|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.IT.I r=XSM100|SUBA|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.IT.AI r=XSM100|SUBA|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.IT.AI r=XSM100|SUBA|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.IT.AI r=XSM100|SUBA|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SubTestFieldKey()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.testfield');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.IT.BIE r=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Insert_True_SubReadsCaptions()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        XsmMode.SetMode('xsv.captions');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.IT.BIE r=XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.IT.BI r=XSM100|CALLER|Yes x=XSM100|CALLER|Yes f=Yes rp=XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.IT.I r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.IT.AI r=XSM100|CALLER|No x=XSM100|CALLER|Yes f=No rp=XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SubReadsField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        XsmMode.SetMode('xsv.read');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.IT.BDE r=XSM100|CALLER|No');
        Observer.Expect('l2', 'B.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'M.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'B.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'M.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'B.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'C.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l8', 'M.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SubValidatesShownField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        XsmMode.SetMode('xsv.validate');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.IT.BDE r=XSM100|SUBV|No');
        Observer.Expect('l2', 'B.IT.BD r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'M.IT.BD r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'B.IT.D r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'M.IT.D r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'B.IT.AD r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'C.IT.AD r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l8', 'M.IT.AD r=XSM100|SUBV|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SubValidatesSecondField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        XsmMode.SetMode('xsv.validate2');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.IT.BDE r=XSM100|CALLER|No');
        Observer.Expect('l2', 'B.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'M.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'B.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'M.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'B.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'C.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l8', 'M.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SubAssignsShownField()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        XsmMode.SetMode('xsv.assign');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.IT.BDE r=XSM100|SUBA|No');
        Observer.Expect('l2', 'B.IT.BD r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'M.IT.BD r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'B.IT.D r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'M.IT.D r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'B.IT.AD r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'C.IT.AD r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Expect('l8', 'M.IT.AD r=XSM100|SUBA|No x=XSM100|CALLER|No f=No rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SubTestFieldKey()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        XsmMode.SetMode('xsv.testfield');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.IT.BDE r=XSM100|CALLER|No');
        Observer.Expect('l2', 'B.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'M.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'B.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'M.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'B.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'C.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l8', 'M.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure Item_Delete_True_SubReadsCaptions()
    var
        R: Record "Item";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."No." := 'XSM100';
        R.Validate(R."Description", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XSM100');
        XsmMode.SetMode('xsv.captions');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.IT.BDE r=XSM100|CALLER|No');
        Observer.Expect('l2', 'B.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l3', 'M.IT.BD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l4', 'B.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l5', 'M.IT.D r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l6', 'B.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l7', 'C.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Expect('l8', 'M.IT.AD r=XSM100|CALLER|No x=XSM100|CALLER|No f=Yes rp=XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True_SubReadsField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.read');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.PH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True_SubValidatesShownField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.validate');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.PH.BIE r=Order/XSM100|SUBV|Yes');
        Observer.Expect('l2', 'B.PH.BI r=Order/XSM100|SUBV|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.PH.BI r=Order/XSM100|SUBV|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.PH.BI r=Order/XSM100|SUBV|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.PH.I r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.PH.I r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.PH.AI r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.PH.AI r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.PH.AI r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True_SubValidatesSecondField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.validate2');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.PH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True_SubAssignsShownField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.assign');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.PH.BIE r=Order/XSM100|SUBA|Yes');
        Observer.Expect('l2', 'B.PH.BI r=Order/XSM100|SUBA|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.PH.BI r=Order/XSM100|SUBA|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.PH.BI r=Order/XSM100|SUBA|Yes x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.PH.I r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.PH.I r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.PH.AI r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.PH.AI r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.PH.AI r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True_SubTestFieldKey()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.testfield');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.PH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert_True_SubReadsCaptions()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.Reset();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        XsmMode.SetMode('xsv.captions');
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.PH.BIE r=Order/XSM100|CALLER|Yes');
        Observer.Expect('l2', 'B.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l3', 'D.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l4', 'M.PH.BI r=Order/XSM100|CALLER|Yes x=Order/XSM100|CALLER|Yes f=Yes rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l5', 'B.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l6', 'M.PH.I r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l7', 'B.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l8', 'C.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Expect('l9', 'M.PH.AI r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|Yes f=No rp=Order/XSM100|CALLER|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True_SubReadsField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.read');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.PH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True_SubValidatesShownField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.validate');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.PH.BDE r=Order/XSM100|SUBV|No');
        Observer.Expect('l2', 'B.PH.BD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.PH.BD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.PH.D r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.PH.D r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.PH.AD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.PH.AD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.PH.AD r=Order/XSM100|SUBV|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True_SubValidatesSecondField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.validate2');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.PH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True_SubAssignsShownField()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.assign');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.PH.BDE r=Order/XSM100|SUBA|No');
        Observer.Expect('l2', 'B.PH.BD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.PH.BD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.PH.D r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.PH.D r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.PH.AD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.PH.AD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.PH.AD r=Order/XSM100|SUBA|No x=Order/XSM100|CALLER|No f=No rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True_SubTestFieldKey()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.testfield');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.PH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete_True_SubReadsCaptions()
    var
        R: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Init();
        R."Document Type" := R."Document Type"::Order; R."No." := 'XSM100';
        R.Validate(R."Your Reference", 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(R."Document Type"::Order, 'XSM100');
        XsmMode.SetMode('xsv.captions');
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.PH.BDE r=Order/XSM100|CALLER|No');
        Observer.Expect('l2', 'B.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l3', 'M.PH.BD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l4', 'B.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l5', 'M.PH.D r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l6', 'B.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l7', 'C.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Expect('l8', 'M.PH.AD r=Order/XSM100|CALLER|No x=Order/XSM100|CALLER|No f=Yes rp=Order/XSM100|CALLER|No');
        Observer.Verify();
    end;

    // ---- A page as the caller of the chains (al-runner issue 11090) ----
    // Probe: the chains of Location_Chain_* above with a page as the caller. Mode chain1: the OnAfterInsert and OnAfterDelete of "LT XSM Location Ext"
    //   pass Rec to a codeunit procedure (var parameter) that reads xRec through the table extension procedure ReadXRecM. Mode chain2: they call
    //   Validate("LT XSM Chain", 1), whose OnValidate calls that codeunit. Mode chain3: they call Validate("LT XSM Chain X", 1), whose OnValidate
    //   logs Rec and xRec itself (r=, x= in a local procedure, xi= inline with the validated field of xRec, ri= the validated field of Rec) and
    //   then calls the codeunit. Pages: XRecPageChainObjects.al. stored = Code|Name|"LT XSM Chain"|"LT XSM Chain X" of the row afterwards.
    // Facts (BC 28.5 in a standalone app with one Location extension; the corpus run adds the extensions of XApp B, C and D):
    //   - In every cell the chain reads the xRec of the running trigger: the codeunit's read through ReadXRecM (chain1), the same read under the
    //     Validate (chain2), and the OnValidate's own xRec (chain3, x= and xi=) all equal the x= of the M.LO.AI or M.LO.AD line. The Validate in
    //     the trigger does not hand its OnValidate the record before the Validate.
    //   - That xRec is: the blank new record for a card insert after a typed key; the row the cursor was on for a list New(); the record after
    //     OnNewRecord for a card whose OnNewRecord sets Name; Rec for Rec.Insert(true) called by page code (OnInsertRecord, an action) and for
    //     Rec.Delete(true) called by a page action (with a Name edited before it in both); Rec for a direct call.
    //   - The value the Validate wrote in OnAfterInsert is stored only when the page modifies the row later (the Name typed after the key on a
    //     card and on a list: stored 1); a card closed right after the key, a card whose OnNewRecord set the Name, and Rec.Insert(true) from
    //     page code store 0.
    // Not measured: the chains in OnBeforeInsert, OnInsert, OnBeforeDelete and OnDelete; Modify and Rename; a part; the built-in page delete.

    local procedure StartXph()
    begin
        Start();
    end;

    local procedure SeedXph(CodeValue: Code[10]; NameValue: Text[100])
    var
        Loc: Record Location;
    begin
        Loc.Init();
        Loc.Code := CodeValue;
        Loc.Name := NameValue;
        Loc.Insert(false);
        Log.Reset();
    end;

    local procedure ObserveStoredXph(var Observer: Codeunit "Probe Observer"; CodeValue: Code[10])
    var
        Loc: Record Location;
    begin
        if Loc.Get(CodeValue) then
            Observer.Observe('stored', Loc.Code + '|' + Loc.Name + '|' + Format(Loc."LT XSM Chain") + '|' + Format(Loc."LT XSM Chain X"))
        else
            Observer.Observe('stored', 'none');
    end;

    [Test]
    procedure XPH_Direct_Insert_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Location;
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        R.Init();
        R.Code := 'XSMC1';
        R.Validate(R.Name, 'CALLER');
        XsmMode.SetMode(M);
        R.Insert(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l9', 'chain3 V r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes xi=XSMC1|CALLER|0 ri=1');
        Observer.Expect('l10', 'chain2 rp=XSMC1|CALLER|Yes');
        Observer.Expect('stored', 'XSMC1|CALLER|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Direct_Delete_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Location;
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        SeedXph('XSMC1', 'CALLER');
        R.Get('XSMC1');
        XsmMode.SetMode(M);
        R.Delete(true);
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes f=Yes rp=XSMC1|CALLER|Yes');
        Observer.Expect('l8', 'chain3 V r=XSMC1|CALLER|Yes x=XSMC1|CALLER|Yes xi=XSMC1|CALLER|0 ri=1');
        Observer.Expect('l9', 'chain2 rp=XSMC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenNew_KeyName_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'chain1 rp=||Yes');
        Observer.Expect('stored', 'XSMC1|PAGE|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenNew_KeyName_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'chain2 rp=||Yes');
        Observer.Expect('stored', 'XSMC1|PAGE|1|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenNew_KeyName_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'chain3 V r=XSMC1||Yes x=||Yes xi=||0 ri=1');
        Observer.Expect('l10', 'chain2 rp=||Yes');
        Observer.Expect('stored', 'XSMC1|PAGE|0|1');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenNew_KeyClose_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'chain1 rp=||Yes');
        Observer.Expect('stored', 'XSMC1||0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenNew_KeyClose_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'chain2 rp=||Yes');
        Observer.Expect('stored', 'XSMC1||0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenNew_KeyClose_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'chain3 V r=XSMC1||Yes x=||Yes xi=||0 ri=1');
        Observer.Expect('l10', 'chain2 rp=||Yes');
        Observer.Expect('stored', 'XSMC1||0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_List_New_AfterGoToKey_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPH List";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        List.OpenEdit();
        List.GoToKey('XSMC1');
        List.New();
        List.Code.SetValue('XSMC2');
        List.Name.SetValue('PAGE');
        List.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC2');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l9', 'chain1 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'XSMC2|PAGE|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_List_New_AfterGoToKey_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPH List";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        List.OpenEdit();
        List.GoToKey('XSMC1');
        List.New();
        List.Code.SetValue('XSMC2');
        List.Name.SetValue('PAGE');
        List.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC2');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l9', 'chain2 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'XSMC2|PAGE|1|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_List_New_AfterGoToKey_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPH List";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        List.OpenEdit();
        List.GoToKey('XSMC1');
        List.New();
        List.Code.SetValue('XSMC2');
        List.Name.SetValue('PAGE');
        List.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC2');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC2||Yes x=XSMC1|ONE|Yes f=No rp=XSMC1|ONE|Yes');
        Observer.Expect('l9', 'chain3 V r=XSMC2||Yes x=XSMC1|ONE|Yes xi=XSMC1|ONE|0 ri=1');
        Observer.Expect('l10', 'chain2 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'XSMC2|PAGE|0|1');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_CardDef_OpenNew_OnNewRecord_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card Def";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l9', 'chain1 rp=|DEF|Yes');
        Observer.Expect('stored', 'XSMC1|DEF|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_CardDef_OpenNew_OnNewRecord_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card Def";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l9', 'chain2 rp=|DEF|Yes');
        Observer.Expect('stored', 'XSMC1|DEF|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_CardDef_OpenNew_OnNewRecord_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card Def";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l9', 'chain3 V r=XSMC1|DEF|Yes x=|DEF|Yes xi=|DEF|0 ri=1');
        Observer.Expect('l10', 'chain2 rp=|DEF|Yes');
        Observer.Expect('stored', 'XSMC1|DEF|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_CardSelf_OnInsertRecord_InsertsItself_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card Self";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l9', 'chain1 rp=XSMC1|SELF|Yes');
        Observer.Expect('stored', 'XSMC1|SELF|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_CardSelf_OnInsertRecord_InsertsItself_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card Self";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l9', 'chain2 rp=XSMC1|SELF|Yes');
        Observer.Expect('stored', 'XSMC1|SELF|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_CardSelf_OnInsertRecord_InsertsItself_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card Self";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        XsmMode.SetMode(M);
        Card.OpenNew();
        Card.Code.SetValue('XSMC1');
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes f=Yes rp=XSMC1|SELF|Yes');
        Observer.Expect('l9', 'chain3 V r=XSMC1|SELF|Yes x=XSMC1|SELF|Yes xi=XSMC1|SELF|0 ri=1');
        Observer.Expect('l10', 'chain2 rp=XSMC1|SELF|Yes');
        Observer.Expect('stored', 'XSMC1|SELF|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenEdit_InsertAction_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.InsertWithCode.Invoke();
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMCB');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l9', 'chain1 rp=XSMCB|ACT|Yes');
        Observer.Expect('stored', 'XSMCB|ACT|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenEdit_InsertAction_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.InsertWithCode.Invoke();
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMCB');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l9', 'chain2 rp=XSMCB|ACT|Yes');
        Observer.Expect('stored', 'XSMCB|ACT|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_OpenEdit_InsertAction_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.InsertWithCode.Invoke();
        Card.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMCB');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l4', 'B.LO.I r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l5', 'M.LO.I r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes f=Yes rp=XSMCB|ACT|Yes');
        Observer.Expect('l9', 'chain3 V r=XSMCB|ACT|Yes x=XSMCB|ACT|Yes xi=XSMCB|ACT|0 ri=1');
        Observer.Expect('l10', 'chain2 rp=XSMCB|ACT|Yes');
        Observer.Expect('stored', 'XSMCB|ACT|0|0');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_Delete_Action_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.DeleteTrue.Invoke();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'chain1 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_Delete_Action_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.DeleteTrue.Invoke();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'chain2 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_Delete_Action_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.DeleteTrue.Invoke();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'chain3 V r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes xi=XSMC1|ONE|0 ri=1');
        Observer.Expect('l9', 'chain2 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_Delete_Action_AfterEdit_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.Name.SetValue('EDITED');
        Card.DeleteTrue.Invoke();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l8', 'chain1 rp=XSMC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_Delete_Action_AfterEdit_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.Name.SetValue('EDITED');
        Card.DeleteTrue.Invoke();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l8', 'chain2 rp=XSMC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_Card_Delete_Action_AfterEdit_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPH Card";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        Card.OpenEdit();
        Card.GoToKey('XSMC1');
        Card.Name.SetValue('EDITED');
        Card.DeleteTrue.Invoke();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes f=Yes rp=XSMC1|EDITED|Yes');
        Observer.Expect('l8', 'chain3 V r=XSMC1|EDITED|Yes x=XSMC1|EDITED|Yes xi=XSMC1|EDITED|0 ri=1');
        Observer.Expect('l9', 'chain2 rp=XSMC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_List_Delete_Action_Chain1()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPH List";
        M: Text;
    begin
        StartXph();
        M := 'chain1';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        List.OpenEdit();
        List.GoToKey('XSMC1');
        List.DeleteTrue.Invoke();
        List.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'chain1 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_List_Delete_Action_Chain2()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPH List";
        M: Text;
    begin
        StartXph();
        M := 'chain2';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        List.OpenEdit();
        List.GoToKey('XSMC1');
        List.DeleteTrue.Invoke();
        List.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'chain2 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure XPH_List_Delete_Action_Chain3()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPH List";
        M: Text;
    begin
        StartXph();
        M := 'chain3';
        SeedXph('XSMC1', 'ONE');
        XsmMode.SetMode(M);
        List.OpenEdit();
        List.GoToKey('XSMC1');
        List.DeleteTrue.Invoke();
        List.Close();
        XsmMode.SetMode('');
        ObserveLog(Observer);
        ObserveStoredXph(Observer, 'XSMC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l3', 'B.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l4', 'M.LO.D r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes f=Yes rp=XSMC1|ONE|Yes');
        Observer.Expect('l8', 'chain3 V r=XSMC1|ONE|Yes x=XSMC1|ONE|Yes xi=XSMC1|ONE|0 ri=1');
        Observer.Expect('l9', 'chain2 rp=XSMC1|ONE|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    // ---- Page as caller (al-runner 6924), tests of corpus PR "xRec in table extension triggers when a page is the caller" ----
    // Scope: in-scope
    // Fixtures used: Probe Observer (69160); XApp A "XA XSM Log" (54104); the Location extensions of XApp B, XApp C, XApp D and the main app
    //   ("LT XSM Location Ext", XRecMsTablesObjects.al); own pages in XRecPageCallerObjects.al (54230-54235)
    // Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of a table extension when a page is the caller. Table: Location, extended by
    //   XApp B (all six triggers), XApp D (OnBeforeInsert), XApp C (OnAfterInsert, OnAfterDelete) and the main app (all six), so both the
    //   cross-app and the own-app extension are measured. Callers: Rec.Insert(true) and Rec.Delete(true) in a test (ties the cells to
    //   XRecMsTablesTests.al), TestPage OpenNew with SetValue of the key, of the key and a field, of the field before the key and with Close,
    //   a card whose OnNewRecord sets a field, Microsoft's own "Location Card", a list with New() after First(), after Last() and after
    //   GoToKey on a filtered view, a card whose OnInsertRecord changes Rec and one that calls Rec.Insert(true) itself, an action of a card
    //   that inserts another row with Rec.Insert(true), and the page action DeleteTrue (Rec.Delete(true)) of a card and of a list, with and
    //   without a field edited before the action. Line format: see XRecMsTablesTests.al (r= Rec, x= xRec in a local procedure, f= Format(xRec) = Format(Rec),
    //   rp= xRec in a table extension procedure); PAGE.NR (Rec) and PAGE.IR (Rec, xRec) lines are the page triggers.
    // Facts (BC 27.5, 28.5 and 29.0 gave the same values; every trigger line of the extensions of XApp B, C, D and the main app shows the same r and x, so
    //   the cross-app and the own-app extension behave alike):
    //   - Rec.Insert(true) and Rec.Delete(true) in a test: xRec equals Rec as the caller passed it (f=Yes), as in XRecMsTablesTests.al.
    //   - Insert through a card (TestPage.OpenNew): the page inserts the row when the next field is edited, or at Close() when nothing follows (see the n_ cells below). xRec in every insert trigger is the blank new
    //     record (no Code, no Name; f=No), not Rec and not the row the page showed before. A Name typed after the key is saved by a later modify
    //     (stored PAGE), so the insert triggers see Rec without a Name. A Name typed before the key is in Rec (r shows PAGE) and xRec stays blank.
    //     The same on Microsoft's "Location Card".
    //   - A card whose OnNewRecord sets Name to DEF: xRec in the extension triggers has Name DEF and no Code (the new record after OnNewRecord, before the key).
    //   - A card whose OnInsertRecord sets Name to TRIG and lets the page insert: xRec in the extension triggers is blank (no Name), Rec has TRIG; the
    //     page trigger itself sees xRec blank.
    //   - A card whose OnInsertRecord calls Rec.Insert(true) and exits false: the extension triggers see xRec equal to Rec (f=Yes), as for a direct call.
    //   - Insert through a list (New(), then SetValue of Code and Name): xRec is the row the cursor was on when New() was called (XPC1 after GoToKey,
    //     XPC1 after First() and XPC3 after Last() on a view filtered to XPC*), with its Name; Rec is the new row with Code only (f=No).
    //   - An action of a card opened with OpenEdit that calls Rec.Init, sets another key and calls Rec.Insert(true): xRec equals Rec (f=Yes).
    //   - Delete through the action DeleteTrue of a card or a list (Rec.Delete(true)): xRec equals Rec in OnBeforeDelete, OnDelete and OnAfterDelete
    //     (f=Yes), including a Name that was edited on the page before the action (EDITED in both Rec and xRec). The row is gone afterwards.
    //   - Order and set of triggers as in XRecMsTablesTests.al: insert B, D, M OnBefore; B, M OnInsert; B, C, M OnAfter; delete B, M OnBefore; B, M OnDelete; B, C, M OnAfter.
    //   - When the page inserts (n_ lines count the log lines after each step; TestPage sets no insert at SetValue of the key itself, the insert comes
    //     at the next step): a card without DelayedInsert inserts at the next field edit or at New(); a card with DelayedInsert = true ("LT XPC Card
    //     Delayed") inserts at Close(), at an action (Noop, which does nothing to Rec) and at New(), 8 trigger lines each time. xRec is the blank new
    //     record (f=No) in every one of these, as for the immediate insert. With DelayedInsert a Name typed after the key is already in Rec when the
    //     insert runs (r shows PAGE) and stored is XPC1|PAGE.
    //   - Key set by the page (OnNewRecord sets Code to XPC1, "LT XPC Card OnNew Key"), no DelayedInsert: OpenNew, Close and an action insert nothing
    //     (0 lines, no row); a Name typed inserts at that edit, Rec has the key and no Name yet, xRec equals Rec (XPC1, f=Yes), Name is stored later (PAGE).
    //     With DelayedInsert = true ("LT XPC Card Del OnNew Key"): OpenNew, Close and an action insert nothing; Name typed then Close inserts at Close
    //     with Rec = XPC1|PAGE and xRec = XPC1| (the new record after OnNewRecord, f=No).
    //   - Microsoft's "Location Card" (no DelayedInsert): key typed, then New(): inserts at New(), xRec blank.
    // Not measured: a TestPage cannot call the built-in delete of a page (no OnDeleteRecord run); Modify and Rename (other probes); RecordRef
    //   and reports as caller; a list opened on an empty table (data of the test database); an action that sets the key and inserts on a card
    //   opened with OpenNew (the action ran nothing and stored no row on BC 28.5, not explained).
    // BC versions: 27, 28, 29


    local procedure StartXpc()
    var
        Loc: Record Location;
    begin
        Loc.SetFilter(Code, 'XPC*|XPB');
        Loc.DeleteAll(false);
        Log.Reset();
    end;

    local procedure SeedRow(CodeValue: Code[10]; NameValue: Text[100])
    var
        Loc: Record Location;
    begin
        Loc.Init();
        Loc.Code := CodeValue;
        Loc.Name := NameValue;
        Loc.Insert(false);
        Log.Reset();
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer"; CodeValue: Code[10])
    var
        Loc: Record Location;
    begin
        if Loc.Get(CodeValue) then
            Observer.Observe('stored', Loc.Code + '|' + Loc.Name)
        else
            Observer.Observe('stored', 'none');
    end;

    [Test]
    procedure Direct_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Location;
    begin
        StartXpc();
        R.Init();
        R.Code := 'XPC1';
        R.Validate(R.Name, 'CALLER');
        R.Insert(true);
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'XPC1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Location;
    begin
        StartXpc();
        SeedRow('XPC1', 'CALLER');
        R.Get('XPC1');
        R.Delete(true);
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_CodeAndName()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_CodeOnly()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_NameThenCode()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Name.SetValue('PAGE');
        Card.Code.SetValue('XPC1');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardDef_OpenNew_OnNewRecord()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Def";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'PAGE.NR r=|');
        Observer.Expect('l2', 'B.LO.BI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l3', 'D.LO.BI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l4', 'M.LO.BI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l5', 'B.LO.I r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l6', 'M.LO.I r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l7', 'B.LO.AI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l8', 'C.LO.AI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('l9', 'M.LO.AI r=XPC1|DEF|Yes x=|DEF|Yes f=No rp=|DEF|Yes');
        Observer.Expect('stored', 'XPC1|DEF');
        Observer.Verify();
    end;

    [Test]
    procedure StdLocationCard_OpenNew_CodeAndName()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "Location Card";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardTrig_OpenNew_OnInsertRecord_Modifies()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Trig";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'PAGE.IR r=XPC1| x=|');
        Observer.Expect('l2', 'B.LO.BI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'D.LO.BI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'M.LO.BI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'B.LO.I r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.I r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.AI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'C.LO.AI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'M.LO.AI r=XPC1|TRIG|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardSelf_OpenNew_OnInsertRecord_InsertsItself()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Self";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'PAGE.IR r=XPC1| x=|');
        Observer.Expect('l2', 'B.LO.BI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l3', 'D.LO.BI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l4', 'M.LO.BI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l5', 'B.LO.I r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l6', 'M.LO.I r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l7', 'B.LO.AI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l8', 'C.LO.AI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('l9', 'M.LO.AI r=XPC1|SELF|Yes x=XPC1|SELF|Yes f=Yes rp=XPC1|SELF|Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure List_New_AfterGoToKey()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        StartXpc();
        SeedRow('XPC1', 'ONE');
        List.OpenEdit();
        List.GoToKey('XPC1');
        List.New();
        List.Code.SetValue('XPC2');
        List.Name.SetValue('PAGE');
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC2');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('stored', 'XPC2|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure List_New_AfterFirst_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        StartXpc();
        SeedRow('XPC1', 'ONE');
        SeedRow('XPC3', 'THREE');
        List.OpenEdit();
        List.Filter.SetFilter(Code, 'XPC*');
        Observer.Observe('first', Format(List.First()) + ' ' + List.Code.Value());
        List.New();
        List.Code.SetValue('XPC2');
        List.Name.SetValue('PAGE');
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC2');
        Observer.Expect('first', 'Yes XPC1');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC2||Yes x=XPC1|ONE|Yes f=No rp=XPC1|ONE|Yes');
        Observer.Expect('stored', 'XPC2|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure List_New_AfterLast_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        StartXpc();
        SeedRow('XPC1', 'ONE');
        SeedRow('XPC3', 'THREE');
        List.OpenEdit();
        List.Filter.SetFilter(Code, 'XPC*');
        Observer.Observe('last', Format(List.Last()) + ' ' + List.Code.Value());
        List.New();
        List.Code.SetValue('XPC2');
        List.Name.SetValue('PAGE');
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC2');
        Observer.Expect('last', 'Yes XPC3');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC2||Yes x=XPC3|THREE|Yes f=No rp=XPC3|THREE|Yes');
        Observer.Expect('stored', 'XPC2|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenEdit_InsertOtherRowAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Act";
    begin
        StartXpc();
        SeedRow('XPC1', 'SEEDED');
        Card.OpenEdit();
        Card.GoToKey('XPC1');
        Card.InsertWithCode.Invoke();
        Observer.Observe('after_action', Card.Code.Value() + '|' + Card.Name.Value());
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPB');
        Observer.Expect('after_action', 'XPB|ACT');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l4', 'B.LO.I r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l5', 'M.LO.I r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPB|ACT|Yes x=XPB|ACT|Yes f=Yes rp=XPB|ACT|Yes');
        Observer.Expect('stored', 'XPB|ACT');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Delete_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        StartXpc();
        SeedRow('XPC1', 'CALLER');
        Card.OpenEdit();
        Card.GoToKey('XPC1');
        Card.DeleteTrue.Invoke();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Delete_Action_AfterEdit()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        StartXpc();
        SeedRow('XPC1', 'CALLER');
        Card.OpenEdit();
        Card.GoToKey('XPC1');
        Card.Name.SetValue('EDITED');
        Log.Reset();
        Card.DeleteTrue.Invoke();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure List_Delete_Action()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        StartXpc();
        SeedRow('XPC1', 'CALLER');
        List.OpenEdit();
        List.GoToKey('XPC1');
        List.DeleteTrue.Invoke();
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes f=Yes rp=XPC1|CALLER|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure List_Delete_Action_AfterEdit()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT XPC List";
    begin
        StartXpc();
        SeedRow('XPC1', 'CALLER');
        List.OpenEdit();
        List.GoToKey('XPC1');
        List.Name.SetValue('EDITED');
        Log.Reset();
        List.DeleteTrue.Invoke();
        List.Close();
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'B.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l2', 'M.LO.BD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l3', 'B.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l4', 'M.LO.D r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l5', 'B.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l6', 'C.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('l7', 'M.LO.AD r=XPC1|EDITED|Yes x=XPC1|EDITED|Yes f=Yes rp=XPC1|EDITED|Yes');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_Key_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_KeyName_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Name.SetValue('PAGE');
        Observer.Observe('n_after_name', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_name', '0');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_Key_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.Noop.Invoke();
        Observer.Observe('n_after_action', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_action', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure CardDel_OpenNew_Key_New()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Delayed";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.New();
        Observer.Observe('n_after_new', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_new', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew_Key_New()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.New();
        Observer.Observe('n_after_new', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_new', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    [Test]
    procedure CardOnNewKey_OpenNew_Name()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card OnNew Key";
    begin
        StartXpc();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Name.SetValue('PAGE');
        Observer.Observe('n_after_name', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_name', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=XPC1||Yes f=Yes rp=XPC1||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardOnNewKey_OpenNew_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card OnNew Key";
    begin
        StartXpc();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardOnNewKey_OpenNew_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card OnNew Key";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Noop.Invoke();
        Observer.Observe('n_after_action', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_action', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardDelOnNewKey_OpenNew_Name_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Del OnNew Key";
    begin
        StartXpc();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Name.SetValue('PAGE');
        Observer.Observe('n_after_name', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_name', '0');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1|PAGE|Yes x=XPC1||Yes f=No rp=XPC1||Yes');
        Observer.Expect('stored', 'XPC1|PAGE');
        Observer.Verify();
    end;

    [Test]
    procedure CardDelOnNewKey_OpenNew_Close()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Del OnNew Key";
    begin
        StartXpc();
        Card.OpenNew();
        Observer.Observe('n_after_open', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_open', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure CardDelOnNewKey_OpenNew_Action()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XPC Card Del OnNew Key";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Noop.Invoke();
        Observer.Observe('n_after_action', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_action', '0');
        Observer.Expect('n_after_close', '0');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure StdLocationCard_OpenNew_Key_New()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "Location Card";
    begin
        StartXpc();
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Observer.Observe('n_after_key', Format(Log.Count()));
        Card.New();
        Observer.Observe('n_after_new', Format(Log.Count()));
        Card.Close();
        Observer.Observe('n_after_close', Format(Log.Count()));
        ObserveLog(Observer);
        ObserveStored(Observer, 'XPC1');
        Observer.Expect('n_after_key', '0');
        Observer.Expect('n_after_new', '8');
        Observer.Expect('n_after_close', '8');
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'B.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l2', 'D.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l3', 'M.LO.BI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l4', 'B.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'M.LO.I r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'B.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'C.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.AI r=XPC1||Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('stored', 'XPC1|');
        Observer.Verify();
    end;

    // ---- A list part as the caller (al-runner issue 6924) ----
    // Probe: what xRec holds in the insert triggers of a table extension when a list part inserts the row. The cells above measure a card and a list.
    //   Pages: XRecPartCallerObjects.al (51636-51651), seven list parts on Location in host pages on Country/Region.
    // Area (one test per cell):
    //   part: the seven parts; host: Card, and Document for the parts Plain and Var; the part shows 0 rows, or 2 rows with New() called on the first or on the
    //   last one (0 rows with OpenEdit: the host goes to country XPS, whose part shows the row XPA, and then to XPT without rows); typed: the key only, the key
    //   and Name, or two new rows after each other (part Var: Name, or Name and Name 2, because its OnInsertRecord sets the key); opened by the test (OpenEdit) or by Page.RunModal.
    //   The parts Update and Save have the cells that type Name only: without it they are the part Delayed.
    //   Where SetValue of Name raises (names *_NameRaises), only the error text of that step is observed.
    // Observed: the log lines (l1, l2, ...) with a line #new, #key, #name, #name2, #close after each step, so the step that inserts is visible; the stored
    //   rows (Code|Name|Name 2). PAGE lines: Code|Name|Country/Region Code of Rec and xRec.
    // Not measured: whether insert triggers ran before SetValue of Name raises, a part without SubPageLink, a link field in the primary key, a part of a list or worksheet host, a temporary part, AutoSplitKey, Rec.Insert(true) called by code of the
    //   part, the chains of Location_Chain_*, Modify, Rename and Delete from a part.
    // Results (BC 27.5, 28.5 and 29.0 gave the same values):
    //   - Within one insert every insert trigger of every extension reads the same xRec, in a local procedure (x=) and in a table extension procedure (rp=).
    //   - The page inserts the row when the row is left (New() on the next row, or Close): xRec is the row the part stood on before New() (XPT1 after First(),
    //     XPT2 after Last(), the first new row as stored for the second new row). With no row in the part it is the row that the part showed for the country
    //     before (XPA of XPS), and a blank record when Page.RunModal opened the host on XPT.
    //   - CurrPage.Update(true) or CurrPage.SaveRecord() in the OnValidate of a control inserts the row: xRec is the new row as it was before that
    //     control was typed (part Update and Save: XPT5 without Name; part Var: a blank record).
    //   - OnInsertRecord (PAGE.IR) reads the same xRec as the triggers of the table. OnNewRecord (PAGE.NR) reads the last row (XPT2), also after First().
    //   - The link field "Country/Region Code" is not in the primary key and no part sets PopulateAllFields: it is blank on the new row (PAGE.IR), so the
    //     new row is outside the link of the part. Typing Name after the key in the parts Plain, New and Trig raises for that reason, and in part Var
    //     Name 2 goes to another row than Name (0 rows: a second new row; 2 rows: XPT2).
    //     The caught error rolls the new row back. When Page.RunModal opened the host, Page.RunModal then raises that Location XPT5 does not exist.

    local procedure StartXpt(TwoRows: Boolean)
    var
        Loc: Record Location;
    begin
        XsmMode.SetMode('');
        XptErrorText := '';
        Loc.SetFilter(Code, 'XPA|XPT*');
        Loc.DeleteAll(false);
        SeedXptCountry('XPS');
        SeedXptCountry('XPT');
        SeedXpt('XPA', 'OUT', 'XPS');
        if TwoRows then begin
            SeedXpt('XPT1', 'ONE', 'XPT');
            SeedXpt('XPT2', 'TWO', 'XPT');
        end;
        Log.Reset();
    end;

    local procedure SeedXptCountry(CodeValue: Code[10])
    var
        Country: Record "Country/Region";
    begin
        if Country.Get(CodeValue) then
            exit;
        Country.Init();
        Country.Code := CodeValue;
        Country.Insert(false);
    end;

    local procedure SeedXpt(CodeValue: Code[10]; NameValue: Text[100]; CountryCode: Code[10])
    var
        Loc: Record Location;
    begin
        Loc.Init();
        Loc.Code := CodeValue;
        Loc.Name := NameValue;
        Loc."Country/Region Code" := CountryCode;
        Loc.Insert(false);
    end;

    local procedure ObserveXpt(var Observer: Codeunit "Probe Observer")
    var
        Loc: Record Location;
        Stored: Text;
        i: Integer;
    begin
        Log.Add('#close');
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
        Loc.SetFilter(Code, 'XPT*');
        if Loc.FindSet() then
            repeat
                Stored += Loc.Code + '|' + Loc.Name + '|' + Loc."Name 2" + ' ';
            until Loc.Next() = 0;
        Observer.Observe('stored', Stored.TrimEnd());
    end;

    local procedure StepsXptCardPlain(var Host: TestPage "LT XPT Card Plain"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            asserterror Host.Lines.NameF.SetValue('PAGE');
            XptErrorText := GetLastErrorText();
            exit;
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptCardPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card Plain";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardPlain(Host, TwoRows, AtLast, SecondStep, SecondRow);
        if SecondStep then
            exit;
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptCardDelayed(var Host: TestPage "LT XPT Card Delayed"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            Host.Lines.NameF.SetValue('PAGE');
            Log.Add('#name');
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptCardDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card Delayed";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardDelayed(Host, TwoRows, AtLast, SecondStep, SecondRow);
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptCardNew(var Host: TestPage "LT XPT Card New"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            asserterror Host.Lines.NameF.SetValue('PAGE');
            XptErrorText := GetLastErrorText();
            exit;
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptCardNew(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card New";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardNew(Host, TwoRows, AtLast, SecondStep, SecondRow);
        if SecondStep then
            exit;
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptCardTrig(var Host: TestPage "LT XPT Card Trig"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            asserterror Host.Lines.NameF.SetValue('PAGE');
            XptErrorText := GetLastErrorText();
            exit;
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptCardTrig(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card Trig";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardTrig(Host, TwoRows, AtLast, SecondStep, SecondRow);
        if SecondStep then
            exit;
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptCardUpdate(var Host: TestPage "LT XPT Card Update"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            Host.Lines.NameF.SetValue('PAGE');
            Log.Add('#name');
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptCardUpdate(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card Update";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardUpdate(Host, TwoRows, AtLast, SecondStep, SecondRow);
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptCardSave(var Host: TestPage "LT XPT Card Save"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            Host.Lines.NameF.SetValue('PAGE');
            Log.Add('#name');
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptCardSave(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card Save";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardSave(Host, TwoRows, AtLast, SecondStep, SecondRow);
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptCardVar(var Host: TestPage "LT XPT Card Var"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.NameF.SetValue('PAGE');
        Log.Add('#name');
        if SecondStep then begin
            Host.Lines.Name2F.SetValue('PAGE2');
            Log.Add('#name2');
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.NameF.SetValue('NEXT');
            Log.Add('#name');
        end;
    end;

    local procedure RunXptCardVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Card Var";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptCardVar(Host, TwoRows, AtLast, SecondStep, SecondRow);
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptDocumentPlain(var Host: TestPage "LT XPT Document Plain"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.CodeF.SetValue('XPT5');
        Log.Add('#key');
        if SecondStep then begin
            asserterror Host.Lines.NameF.SetValue('PAGE');
            XptErrorText := GetLastErrorText();
            exit;
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.CodeF.SetValue('XPT6');
            Log.Add('#key');
        end;
    end;

    local procedure RunXptDocumentPlain(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Document Plain";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptDocumentPlain(Host, TwoRows, AtLast, SecondStep, SecondRow);
        if SecondStep then
            exit;
        Host.Close();
        ObserveXpt(Observer);
    end;

    local procedure StepsXptDocumentVar(var Host: TestPage "LT XPT Document Var"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    begin
        if TwoRows then
            if AtLast then
                Host.Lines.Last()
            else
                Host.Lines.First();
        Log.Reset();
        Host.Lines.New();
        Log.Add('#new');
        Host.Lines.NameF.SetValue('PAGE');
        Log.Add('#name');
        if SecondStep then begin
            Host.Lines.Name2F.SetValue('PAGE2');
            Log.Add('#name2');
        end;
        if SecondRow then begin
            Host.Lines.New();
            Log.Add('#new');
            Host.Lines.NameF.SetValue('NEXT');
            Log.Add('#name');
        end;
    end;

    local procedure RunXptDocumentVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean; AtLast: Boolean; SecondStep: Boolean; SecondRow: Boolean)
    var
        Host: TestPage "LT XPT Document Var";
    begin
        StartXpt(TwoRows);
        Host.OpenEdit();
        if not TwoRows then begin
            Host.GoToKey('XPS');
            Host.Lines.NameF.AssertEquals('OUT');
        end;
        Host.GoToKey('XPT');
        StepsXptDocumentVar(Host, TwoRows, AtLast, SecondStep, SecondRow);
        Host.Close();
        ObserveXpt(Observer);
    end;

    [ModalPageHandler]
    procedure HandleXptCardPlain(var Host: TestPage "LT XPT Card Plain")
    var
        Loc: Record Location;
    begin
        StepsXptCardPlain(Host, Loc.Get('XPT1'), false, true, false);
    end;

    local procedure RunModalXptCardPlain(TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        StartXpt(TwoRows);
        Country.Get('XPT');
        asserterror Page.RunModal(Page::"LT XPT Card Plain", Country);
        XptModalErrorText := GetLastErrorText();
    end;

    [ModalPageHandler]
    procedure HandleXptCardDelayed(var Host: TestPage "LT XPT Card Delayed")
    var
        Loc: Record Location;
    begin
        StepsXptCardDelayed(Host, Loc.Get('XPT1'), false, true, false);
    end;

    local procedure RunModalXptCardDelayed(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        StartXpt(TwoRows);
        Country.Get('XPT');
        Page.RunModal(Page::"LT XPT Card Delayed", Country);
        ObserveXpt(Observer);
    end;

    [ModalPageHandler]
    procedure HandleXptCardVar(var Host: TestPage "LT XPT Card Var")
    var
        Loc: Record Location;
    begin
        StepsXptCardVar(Host, Loc.Get('XPT1'), false, true, false);
    end;

    local procedure RunModalXptCardVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        StartXpt(TwoRows);
        Country.Get('XPT');
        Page.RunModal(Page::"LT XPT Card Var", Country);
        ObserveXpt(Observer);
    end;

    [ModalPageHandler]
    procedure HandleXptDocumentVar(var Host: TestPage "LT XPT Document Var")
    var
        Loc: Record Location;
    begin
        StepsXptDocumentVar(Host, Loc.Get('XPT1'), false, true, false);
    end;

    local procedure RunModalXptDocumentVar(var Observer: Codeunit "Probe Observer"; TwoRows: Boolean)
    var
        Country: Record "Country/Region";
    begin
        StartXpt(TwoRows);
        Country.Get('XPT');
        Page.RunModal(Page::"LT XPT Document Var", Country);
        ObserveXpt(Observer);
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_0Rows_KeyOnly_xRecOutsideRow()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), no row in the part, only the key typed: in the insert triggers xRec is the row of the other country that the host showed before (XPA).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_0Rows_KeyAndName_NameRaises()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), no row in the part, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, false, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_First_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), New() on the first of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, true, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_First_KeyAndName_NameRaises()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), New() on the first of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, true, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_Last_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), New() on the last of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, true, true, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_Last_KeyAndName_NameRaises()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), New() on the last of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, true, true, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Plain_0Rows_TwoNewRows_xRecOutsideRowThenFirstNewRow()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), no row in the part, the key typed in two new rows after each other: in the insert triggers xRec is the row of the other country that the host showed before (XPA) for the first new row, and the first new row for the second.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardPlain(Observer, false, false, false, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', '#new');
        Observer.Expect('l12', '#key');
        Observer.Expect('l13', 'B.LO.BI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l14', 'D.LO.BI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l15', 'M.LO.BI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l16', 'B.LO.I r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l17', 'M.LO.I r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l18', 'B.LO.AI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l19', 'C.LO.AI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l20', 'M.LO.AI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l21', '#close');
        Observer.Expect('stored', 'XPT5|| XPT6||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_0Rows_KeyOnly_xRecOutsideRow()
    // CLAIM: Card host, a part with DelayedInsert = true, no row in the part, only the key typed: in the insert triggers xRec is the row of the other country that the host showed before (XPA).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_0Rows_KeyAndName_xRecOutsideRow()
    // CLAIM: Card host, a part with DelayedInsert = true, no row in the part, the key and Name typed: in the insert triggers xRec is the row of the other country that the host showed before (XPA).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', '#name');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|PAGE|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_First_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part with DelayedInsert = true, New() on the first of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, true, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_First_KeyAndName_xRecCursorRow()
    // CLAIM: Card host, a part with DelayedInsert = true, New() on the first of 2 rows, the key and Name typed: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, true, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', '#name');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_Last_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part with DelayedInsert = true, New() on the last of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, true, true, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_Last_KeyAndName_xRecCursorRow()
    // CLAIM: Card host, a part with DelayedInsert = true, New() on the last of 2 rows, the key and Name typed: in the insert triggers xRec is the row the part stood on before New() (XPT2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, true, true, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', '#name');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Delayed_0Rows_TwoNewRows_xRecOutsideRowThenFirstNewRow()
    // CLAIM: Card host, a part with DelayedInsert = true, no row in the part, the key typed in two new rows after each other: in the insert triggers xRec is the row of the other country that the host showed before (XPA) for the first new row, and the first new row for the second.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardDelayed(Observer, false, false, false, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', '#new');
        Observer.Expect('l12', '#key');
        Observer.Expect('l13', 'B.LO.BI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l14', 'D.LO.BI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l15', 'M.LO.BI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l16', 'B.LO.I r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l17', 'M.LO.I r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l18', 'B.LO.AI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l19', 'C.LO.AI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l20', 'M.LO.AI r=XPT6||Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l21', '#close');
        Observer.Expect('stored', 'XPT5|| XPT6||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_0Rows_KeyOnly_xRecOutsideRow()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), no row in the part, only the key typed: in the insert triggers xRec is the row of the other country that the host showed before (XPA).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, false, false, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', '#key');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT5|DEF|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_0Rows_KeyAndName_NameRaises()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), no row in the part, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, false, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_First_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), New() on the first of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, true, false, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', '#key');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|DEF|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|DEF|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_First_KeyAndName_NameRaises()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), New() on the first of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, true, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_Last_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), New() on the last of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, true, true, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', '#key');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|DEF|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|DEF|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_Last_KeyAndName_NameRaises()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), New() on the last of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, true, true, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_New_0Rows_TwoNewRows_xRecOutsideRowThenFirstNewRow()
    // CLAIM: Card host, a part whose OnNewRecord sets Name to DEF (no DelayedInsert), no row in the part, the key typed in two new rows after each other: in the insert triggers xRec is the row of the other country that the host showed before (XPA) for the first new row, and the first new row for the second.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardNew(Observer, false, false, false, true);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', '#key');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|DEF|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT5|DEF|');
        Observer.Expect('l13', '#new');
        Observer.Expect('l14', '#key');
        Observer.Expect('l15', 'B.LO.BI r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l16', 'D.LO.BI r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l17', 'M.LO.BI r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l18', 'B.LO.I r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l19', 'M.LO.I r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l20', 'B.LO.AI r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l21', 'C.LO.AI r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l22', 'M.LO.AI r=XPT6|DEF|Yes x=XPT5|DEF|Yes f=No rp=XPT5|DEF|Yes');
        Observer.Expect('l23', '#close');
        Observer.Expect('stored', 'XPT5|DEF| XPT6|DEF|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_0Rows_KeyOnly_xRecOutsideRow()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), no row in the part, only the key typed: in the insert triggers xRec is the row of the other country that the host showed before (XPA).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'PAGE.IR r=XPT5|| x=XPA|OUT|XPS');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT5|TRIG|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_0Rows_KeyAndName_NameRaises()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), no row in the part, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, false, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_First_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), New() on the first of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, true, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'PAGE.IR r=XPT5|| x=XPT1|ONE|XPT');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|TRIG|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|TRIG|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_First_KeyAndName_NameRaises()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), New() on the first of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, true, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_Last_KeyOnly_xRecCursorRow()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), New() on the last of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, true, true, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'PAGE.IR r=XPT5|| x=XPT2|TWO|XPT');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|TRIG|Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|TRIG|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_Last_KeyAndName_NameRaises()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), New() on the last of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, true, true, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Trig_0Rows_TwoNewRows_xRecOutsideRowThenFirstNewRow()
    // CLAIM: Card host, a part whose OnInsertRecord sets Name to TRIG and lets the page insert (no DelayedInsert), no row in the part, the key typed in two new rows after each other: in the insert triggers xRec is the row of the other country that the host showed before (XPA) for the first new row, and the first new row for the second.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardTrig(Observer, false, false, false, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'PAGE.IR r=XPT5|| x=XPA|OUT|XPS');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|TRIG|Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l12', '#new');
        Observer.Expect('l13', '#key');
        Observer.Expect('l14', 'PAGE.IR r=XPT6|| x=XPT5|TRIG|');
        Observer.Expect('l15', 'B.LO.BI r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l16', 'D.LO.BI r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l17', 'M.LO.BI r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l18', 'B.LO.I r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l19', 'M.LO.I r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l20', 'B.LO.AI r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l21', 'C.LO.AI r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l22', 'M.LO.AI r=XPT6|TRIG|Yes x=XPT5|TRIG|Yes f=No rp=XPT5|TRIG|Yes');
        Observer.Expect('l23', '#close');
        Observer.Expect('stored', 'XPT5|TRIG| XPT6|TRIG|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Update_0Rows_KeyAndName_xRecNewRowBeforeName()
    // CLAIM: Card host, a part with DelayedInsert = true whose Name control calls CurrPage.Update(true) in OnValidate, no row in the part, the key and Name typed: in the insert triggers xRec is the new row before Name was typed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardUpdate(Observer, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l11', '#name');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Update_First_KeyAndName_xRecNewRowBeforeName()
    // CLAIM: Card host, a part with DelayedInsert = true whose Name control calls CurrPage.Update(true) in OnValidate, New() on the first of 2 rows, the key and Name typed: in the insert triggers xRec is the new row before Name was typed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardUpdate(Observer, true, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l11', '#name');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Update_Last_KeyAndName_xRecNewRowBeforeName()
    // CLAIM: Card host, a part with DelayedInsert = true whose Name control calls CurrPage.Update(true) in OnValidate, New() on the last of 2 rows, the key and Name typed: in the insert triggers xRec is the new row before Name was typed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardUpdate(Observer, true, true, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l11', '#name');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Save_0Rows_KeyAndName_xRecNewRowBeforeName()
    // CLAIM: Card host, a part with DelayedInsert = true whose Name control calls CurrPage.SaveRecord() in OnValidate, no row in the part, the key and Name typed: in the insert triggers xRec is the new row before Name was typed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardSave(Observer, false, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l11', '#name');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Save_First_KeyAndName_xRecNewRowBeforeName()
    // CLAIM: Card host, a part with DelayedInsert = true whose Name control calls CurrPage.SaveRecord() in OnValidate, New() on the first of 2 rows, the key and Name typed: in the insert triggers xRec is the new row before Name was typed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardSave(Observer, true, false, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l11', '#name');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Save_Last_KeyAndName_xRecNewRowBeforeName()
    // CLAIM: Card host, a part with DelayedInsert = true whose Name control calls CurrPage.SaveRecord() in OnValidate, New() on the last of 2 rows, the key and Name typed: in the insert triggers xRec is the new row before Name was typed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardSave(Observer, true, true, true, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT5||Yes f=No rp=XPT5||Yes');
        Observer.Expect('l11', '#name');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_0Rows_NameOnly_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, false, false, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', '#close');
        Observer.Expect('stored', 'XPT1|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_0Rows_NameAndName2_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name and Name 2 typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, false, false, true, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', 'PAGE.IR r=|| x=||');
        Observer.Expect('l17', 'B.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l18', 'D.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l19', 'M.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l20', 'B.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l21', 'M.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l22', 'B.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l23', 'C.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l24', 'M.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l25', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l26', 'PAGE.NR r=|| x=||');
        Observer.Expect('l27', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l28', '#name2');
        Observer.Expect('l29', '#close');
        Observer.Expect('stored', 'XPT1|PAGE| XPT2||PAGE2');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_First_NameOnly_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the first of 2 rows, Name typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, true, false, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_First_NameAndName2_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the first of 2 rows, Name and Name 2 typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, true, false, true, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#name2');
        Observer.Expect('l14', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO|PAGE2 XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_Last_NameOnly_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the last of 2 rows, Name typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, true, true, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_Last_NameAndName2_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the last of 2 rows, Name and Name 2 typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, true, true, true, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#name2');
        Observer.Expect('l14', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO|PAGE2 XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Card_Var_0Rows_TwoNewRows_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name typed in two new rows after each other: in the insert triggers xRec is a blank record for both rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptCardVar(Observer, false, false, false, true);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l17', '#new');
        Observer.Expect('l18', 'PAGE.IR r=|NEXT| x=||');
        Observer.Expect('l19', 'B.LO.BI r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l20', 'D.LO.BI r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l21', 'M.LO.BI r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l22', 'B.LO.I r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l23', 'M.LO.I r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l24', 'B.LO.AI r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l25', 'C.LO.AI r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l26', 'M.LO.AI r=XPT2|NEXT|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l27', 'PAGE.NR r=|| x=XPT2|NEXT|');
        Observer.Expect('l28', 'PAGE.NR r=|| x=||');
        Observer.Expect('l29', 'PAGE.NR r=|| x=XPT2|NEXT|');
        Observer.Expect('l30', '#name');
        Observer.Expect('l31', '#close');
        Observer.Expect('stored', 'XPT1|PAGE| XPT2|NEXT|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Plain_0Rows_KeyOnly_xRecOutsideRow()
    // CLAIM: Document host, a part without triggers (no DelayedInsert), no row in the part, only the key typed: in the insert triggers xRec is the row of the other country that the host showed before (XPA).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentPlain(Observer, false, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPA|OUT|Yes f=No rp=XPA|OUT|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Plain_0Rows_KeyAndName_NameRaises()
    // CLAIM: Document host, a part without triggers (no DelayedInsert), no row in the part, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentPlain(Observer, false, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Plain_First_KeyOnly_xRecCursorRow()
    // CLAIM: Document host, a part without triggers (no DelayedInsert), New() on the first of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentPlain(Observer, true, false, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Plain_First_KeyAndName_NameRaises()
    // CLAIM: Document host, a part without triggers (no DelayedInsert), New() on the first of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentPlain(Observer, true, false, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Plain_Last_KeyOnly_xRecCursorRow()
    // CLAIM: Document host, a part without triggers (no DelayedInsert), New() on the last of 2 rows, only the key typed: in the insert triggers xRec is the row the part stood on before New() (XPT2).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentPlain(Observer, true, true, false, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', 'B.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l4', 'D.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l5', 'M.LO.BI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l6', 'B.LO.I r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l7', 'M.LO.I r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l8', 'B.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l9', 'C.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l10', 'M.LO.AI r=XPT5||Yes x=XPT2|TWO|Yes f=No rp=XPT2|TWO|Yes');
        Observer.Expect('l11', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5||');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Plain_Last_KeyAndName_NameRaises()
    // CLAIM: Document host, a part without triggers (no DelayedInsert), New() on the last of 2 rows, the key and Name typed: SetValue of Name after the key raises, because the new row is outside the link of the part.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentPlain(Observer, true, true, true, false);
        Observer.Observe('error', XptErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Var_0Rows_NameOnly_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentVar(Observer, false, false, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', '#close');
        Observer.Expect('stored', 'XPT1|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Var_0Rows_NameAndName2_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name and Name 2 typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentVar(Observer, false, false, true, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPA|OUT|XPS');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', 'PAGE.IR r=|| x=||');
        Observer.Expect('l17', 'B.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l18', 'D.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l19', 'M.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l20', 'B.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l21', 'M.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l22', 'B.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l23', 'C.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l24', 'M.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l25', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l26', 'PAGE.NR r=|| x=||');
        Observer.Expect('l27', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l28', '#name2');
        Observer.Expect('l29', '#close');
        Observer.Expect('stored', 'XPT1|PAGE| XPT2||PAGE2');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Var_First_NameOnly_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the first of 2 rows, Name typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentVar(Observer, true, false, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Var_First_NameAndName2_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the first of 2 rows, Name and Name 2 typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentVar(Observer, true, false, true, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#name2');
        Observer.Expect('l14', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO|PAGE2 XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Var_Last_NameOnly_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the last of 2 rows, Name typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentVar(Observer, true, true, false, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    procedure PartInsertXRec_Document_Var_Last_NameAndName2_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the last of 2 rows, Name and Name 2 typed: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunXptDocumentVar(Observer, true, true, true, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#name2');
        Observer.Expect('l14', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO|PAGE2 XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptCardPlain')]
    procedure PartInsertXRec_Card_Plain_0Rows_KeyAndName_RunModal_NameRaises()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), no row in the part, the key and Name typed, opened by Page.RunModal: SetValue of Name after the key raises, because the new row is outside the link of the part. Page.RunModal then raises that the new row does not exist.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptCardPlain(false);
        Observer.Observe('error', XptErrorText);
        Observer.Observe('RunModal error', XptModalErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('RunModal error', 'The Location does not exist. Identification fields and values: Code=''XPT5''');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptCardPlain')]
    procedure PartInsertXRec_Card_Plain_First_KeyAndName_RunModal_NameRaises()
    // CLAIM: Card host, a part without triggers (no DelayedInsert), New() on the first of 2 rows, the key and Name typed, opened by Page.RunModal: SetValue of Name after the key raises, because the new row is outside the link of the part. Page.RunModal then raises that the new row does not exist.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptCardPlain(true);
        Observer.Observe('error', XptErrorText);
        Observer.Observe('RunModal error', XptModalErrorText);
        Observer.Expect('error', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('RunModal error', 'The Location does not exist. Identification fields and values: Code=''XPT5''');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptCardDelayed')]
    procedure PartInsertXRec_Card_Delayed_0Rows_KeyAndName_RunModal_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true, no row in the part, the key and Name typed, opened by Page.RunModal: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptCardDelayed(Observer, false);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', '#name');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptCardDelayed')]
    procedure PartInsertXRec_Card_Delayed_First_KeyAndName_RunModal_xRecCursorRow()
    // CLAIM: Card host, a part with DelayedInsert = true, New() on the first of 2 rows, the key and Name typed, opened by Page.RunModal: in the insert triggers xRec is the row the part stood on before New() (XPT1).
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptCardDelayed(Observer, true);
        Observer.Expect('l1', '#new');
        Observer.Expect('l2', '#key');
        Observer.Expect('l3', '#name');
        Observer.Expect('l4', 'B.LO.BI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT5|PAGE|Yes x=XPT1|ONE|Yes f=No rp=XPT1|ONE|Yes');
        Observer.Expect('l12', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO| XPT5|PAGE|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptCardVar')]
    procedure PartInsertXRec_Card_Var_0Rows_NameAndName2_RunModal_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name and Name 2 typed, opened by Page.RunModal: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptCardVar(Observer, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=||');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', 'PAGE.IR r=|| x=||');
        Observer.Expect('l17', 'B.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l18', 'D.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l19', 'M.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l20', 'B.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l21', 'M.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l22', 'B.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l23', 'C.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l24', 'M.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l25', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l26', 'PAGE.NR r=|| x=||');
        Observer.Expect('l27', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l28', '#name2');
        Observer.Expect('l29', '#close');
        Observer.Expect('stored', 'XPT1|PAGE| XPT2||PAGE2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptCardVar')]
    procedure PartInsertXRec_Card_Var_First_NameAndName2_RunModal_xRecBlank()
    // CLAIM: Card host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the first of 2 rows, Name and Name 2 typed, opened by Page.RunModal: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptCardVar(Observer, true);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#name2');
        Observer.Expect('l14', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO|PAGE2 XPT3|PAGE|');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptDocumentVar')]
    procedure PartInsertXRec_Document_Var_0Rows_NameAndName2_RunModal_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), no row in the part, Name and Name 2 typed, opened by Page.RunModal: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptDocumentVar(Observer, false);
        Observer.Expect('l1', 'PAGE.NR r=|| x=||');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT1|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l13', 'PAGE.NR r=|| x=||');
        Observer.Expect('l14', 'PAGE.NR r=|| x=XPT1|PAGE|');
        Observer.Expect('l15', '#name');
        Observer.Expect('l16', 'PAGE.IR r=|| x=||');
        Observer.Expect('l17', 'B.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l18', 'D.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l19', 'M.LO.BI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l20', 'B.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l21', 'M.LO.I r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l22', 'B.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l23', 'C.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l24', 'M.LO.AI r=XPT2||No x=||Yes f=No rp=||Yes');
        Observer.Expect('l25', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l26', 'PAGE.NR r=|| x=||');
        Observer.Expect('l27', 'PAGE.NR r=|| x=XPT2||');
        Observer.Expect('l28', '#name2');
        Observer.Expect('l29', '#close');
        Observer.Expect('stored', 'XPT1|PAGE| XPT2||PAGE2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleXptDocumentVar')]
    procedure PartInsertXRec_Document_Var_First_NameAndName2_RunModal_xRecBlank()
    // CLAIM: Document host, a part with DelayedInsert = true whose controls are page variables and call CurrPage.Update(true) in OnValidate, whose OnInsertRecord sets the key and calls CurrPage.Update(false), New() on the first of 2 rows, Name and Name 2 typed, opened by Page.RunModal: in the insert triggers xRec is a blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunModalXptDocumentVar(Observer, true);
        Observer.Expect('l1', 'PAGE.NR r=|| x=XPT2|TWO|XPT');
        Observer.Expect('l2', '#new');
        Observer.Expect('l3', 'PAGE.IR r=|PAGE| x=||');
        Observer.Expect('l4', 'B.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l5', 'D.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l6', 'M.LO.BI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l7', 'B.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l8', 'M.LO.I r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l9', 'B.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l10', 'C.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l11', 'M.LO.AI r=XPT3|PAGE|Yes x=||Yes f=No rp=||Yes');
        Observer.Expect('l12', '#name');
        Observer.Expect('l13', '#name2');
        Observer.Expect('l14', '#close');
        Observer.Expect('stored', 'XPT1|ONE| XPT2|TWO|PAGE2 XPT3|PAGE|');
        Observer.Verify();
    end;
}
