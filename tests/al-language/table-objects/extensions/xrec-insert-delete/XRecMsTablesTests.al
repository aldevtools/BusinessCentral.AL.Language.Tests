// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tables "XA XSM Many8" (54100), "XA XSM Many10" (54101), "XA XSM Own" (54102), "XA XSM Parent"
//   (54103), the log "XA XSM Log" (54104) and "XA XSM Events" (54105); table extensions in XApp B (54120-54132), XApp C (54140-54150) and
//   XApp D (54160-54170); the main app's extensions and codeunits in XRecMsTablesObjects.al (54201-54203, 54210-54222); Base Application
//   tables Sales Header, Sales Line, Item, Location, Purchase Header, Vendor and Sales Invoice Header (rows with codes XSM.. only, written inside
//   the tests and deleted with DeleteAll(false) at the start of each test)
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of table extensions of Microsoft tables that
//   partner apps extend (Sales Header, Sales Line, Item, Location, Purchase Header, Vendor, Sales Invoice Header), with extensions in XApp B
//   (all six triggers), XApp C (OnAfterInsert and OnAfterDelete), XApp D (OnBeforeInsert) and this app (all six); what xRec holds after the
//   Microsoft table's own OnInsert and OnDelete ran; a table whose own trigger runs one record method on Rec (Validate, TestField, GetFilter,
//   LockTable, CalcFields, a Get of another row, Modify, SetRange, a table procedure that reads xRec); a table with eight and a table with ten
//   extensions; Insert(true) and Delete(true) from the test method, from the OnRun of a codeunit started by Codeunit.Run, from the OnInsert
//   and OnDelete of another table, from an event subscriber, after TransferFields (Sales Invoice Header from a Sales Header) and with a single
//   value SetRange on the record; a Location extension whose OnAfterInsert and OnAfterDelete pass Rec to a codeunit procedure that reads the
//   xRec of its table extension procedure, and one that calls Validate on an extension field whose OnValidate does that.
//   Each log line reads: trigger tag, r= (Rec: key, the field the caller validated, whether a field the table sets itself is still empty),
//   x= (the same for xRec, read in a local procedure), f= (Format(xRec) = Format(Rec)), rp= (xRec read in a table extension procedure).
// Facts: see the assertions; BC 27.5, 28.5 and 29.0.
// Not measured: Modify, Rename and ModifyAll of these tables (other probes); extensions of Microsoft apps on these tables (no such extension in
//   the corpus app set); RecordRef, pages and reports as caller; TryFunction callers (the test session runs with DisableWriteInsideTryFunctions);
//   Insert and Delete with other open modes of the extensions' triggers than the ones above; the order of apps beyond what the log shows;
//   Insert(false), Insert() and Delete(false) (they run no trigger); the Microsoft codeunit chains of posting (the posting codeunits are not run).
// BC versions: 27, 28, 29

codeunit 54200 "LT XSM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XSM Log";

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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Log.SetMode('');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('validate');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('validate');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('testfield');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('testfield');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('getfilter');
        R.SetRange("Entry No.", 1, 5);
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('getfilter');
        R.SetRange("Entry No.", 1, 5);
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('locktable');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('locktable');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('calcfields');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('calcfields');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('setrange');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('setrange');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('ownproc');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('ownproc');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Own_Getother_Insert()
    var
        R: Record "XA XSM Own";
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(900, 'SEED');
        Log.Reset();
        Log.SetMode('getother');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('getother');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('modify');
        R.Init();
        R."Entry No." := 1;
        R.Name := 'CALLER';
        R.Aux := 'AUX0';
        asserterror R.Insert(true);
        Observer.ObserveError('insert');
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('modify');
        R.Get(1);
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Location_Insert_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('inslo');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Location_Delete_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('inslo');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        Log.Reset();
        Log.SetMode('dello');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesHeader_Insert_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('inssh');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure SalesHeader_Delete_FromCodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('inssh');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        Log.Reset();
        Log.SetMode('delsh');
        Codeunit.Run(Codeunit::"LT XSM Poster");
        ObserveLog(Observer);
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [Test]
    procedure Location_Chain_OnAfterInsert_CodeunitProc()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('chain1');
        Loc.Init();
        Loc.Code := 'XSM1';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Location_Chain_OnAfterInsert_Validate()
    var
        Loc: Record Location;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('chain2');
        Loc.Init();
        Loc.Code := 'XSM1';
        Loc.Validate(Loc.Name, 'CALLER');
        Loc.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('chain1');
        Loc.Get('XSM1');
        Loc.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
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
        Log.SetMode('chain2');
        Loc.Get('XSM1');
        Loc.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;
}
