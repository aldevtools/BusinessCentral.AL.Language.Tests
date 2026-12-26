// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the objects of XRecOwnValidateObjects.al (88794-88801, 88803-88844, 88851-88869,
//   88872-88873) and of XApp A's XovXaObjects.al (88845-88850: "XA XOV Log" and tables D0, DX, DS, DR, whose rows the tests
//   delete); the table extensions of Sales Header and Purchase Header of XRecMsTablesObjects.al and of XApps B, C and D (corpus PR
//   1829), of Job in this app; Base Application tables Sales Header, Purchase Header, Job, G/L Budget Entry, G/L Budget Name, Bank
//   Acc. Reconciliation and Bank Acc. Reconciliation Line (rows with codes XOV.. or LTXOV only, written inside the tests and
//   deleted with DeleteAll(false) at the start and the end of each test; archives of Sales Header and Purchase Header with No.
//   XOV.. too; Job_Insert and Job_Insert_Temporary take one number each of the Job number series). Every test calls Initialize()
//   first, which deletes the rows of every table of this app and of XApp A that the codeunit uses.
// Writes to Microsoft tables: the thing under test is the Microsoft tables' own OnInsert and OnDelete, which only a write runs (as in
//   XRecMsTablesTests.al).
// Probe (al-runner issue 10402): what xRec holds in the OnValidate of a field that the table's own OnInsert or OnDelete validates
//   during Insert(true), Delete(true) and DeleteAll(true), after the trigger changed Rec: on Microsoft tables (read in
//   OnAfterValidateEvent subscribers) and on tables of this app (read in the OnValidate and in a table procedure the trigger calls
//   first), with none, one, two, four and five table extensions that add a field only and with one that declares OnBeforeInsert and
//   OnBeforeDelete; the same code in an extension's OnBeforeInsert and OnBeforeDelete of a table without own triggers (ER); on
//   DeleteAll a Validate with and without a procedure first in the own OnDelete (TP), in one to five extensions' delete triggers (EO,
//   ES, E3-E5: the first, a middle, the last) and beside an own OnDelete (EW); on DeleteAll an own OnDelete with three, five and six
//   field-only extensions (T3, T5, T6), one that changes Rec's view before the Validate (TV, TV1: SetRange to 1, SetFilter 1..9, a
//   Validate before and after SetRange) and XApp A's tables (D0 none, DX one of this app, DS one of XApp A, DR this app's extension
//   validating in OnBeforeDelete); on DeleteAll the caller's filter on another field than the one the own OnDelete filters: the first
//   field of a two-field key (TK) and a field outside the key (TV under SetRange(Mode)), and no caller's filter (TV); on DeleteAll an
//   OnBeforeDeleteEvent subscriber of the row's table that assigns a field of Rec, validates it or only reads Rec before the own
//   OnDelete (SB cells: T0 and S0 with no extension, T1 and S1 with one field-only extension, all with a procedure before the
//   Validate; TV and TV1 validating directly; Sales Header); temporary records; LockTable on G/L Budget Entry's Rec in an OnInsert
//   subscriber; the caller's filters: none, SetRange to a value and 1..2, SetFilter XOV5* and 1|2. A log line: the reader's tag, r=
//   (Rec in the OnValidate), x= (xRec there or in the procedure; on this app's tables Note/Aux, S0 and S1 Note/Aux/Sub, on Microsoft
//   tables the key, a field the caller set without Modify and whether the own trigger's field is still empty), xf=
//   (xRec.GetFilters()), rf= (Rec.GetFilters()). ES, EO, EW and E3-E5 log a tag line with Rec's Note/Aux as each delete trigger that
//   validates enters (E1.BD, E1.OD, E1.AD, E2.BD, ...; EW's own OnDelete OWN.OD); the SB subscriber logs S (SH.S) with Rec as it gets
//   it, Sub's OnValidate SV, Sales Header's OnAfterValidateEvent of Your Reference SH.YR and its OnAfterDeleteEvent SH.AD.
// Facts:
//   - On Insert(true) and Delete(true), the OnValidate of a field the table's own OnInsert or OnDelete validates, after the trigger
//     changed Rec, gets in xRec the record as the caller passed it, not Rec before the Validate: on this app's tables CALL/1 and
//     CALL/3 against TRIG in Rec; on Sales Header and Purchase Header the caller's Your Reference and an empty Order Date on Insert,
//     the caller's Applies-to ID on Delete; on Job an empty No. (OnInsert takes it from the number series before the Validate:
//     x=|LTXOVJOB); on G/L Budget Entry and Bank Acc. Reconciliation Line the caller's fields. A table procedure the trigger calls
//     on Rec before the Validate gets the same xRec (P.I, P.D). The same on a temporary Sales Header (Insert, Delete) and Job
//     (Insert), on G/L Budget Entry when a subscriber of OnInsertOnAfterUpdateDimSets runs LockTable on Rec before the Validate, and
//     in an extension's OnBeforeInsert and OnBeforeDelete that run the same code (ER). (By Microsoft's source, Sales Header and
//     Purchase Header validate on Insert in UpdateLocationCode and ValidateEmptySellToCustomerAndLocation, called by OnInsert.)
//   - On this app's tables it is the same with none, one, two, four and five table extensions that add a field only and with an
//     extension that declares OnBeforeInsert and OnBeforeDelete (its own xRec is the same); on Sales Header and Purchase Header with
//     the extensions of corpus PR 1829; on G/L Budget Entry and Job with an extension whose OnBeforeInsert writes its own field in
//     Rec (the write does not reach xRec).
//   - xRec's filters in that OnValidate are the caller's as GetFilters shows them (empty without; on Insert and Delete no trigger here
//     sets any).
//   - On DeleteAll(true) each row's OnValidate, in the table's own trigger and its app's extensions' (any delete trigger or position,
//     a procedure first or not, one to five extensions: ER, TP, EO, ES, EW, E3-E5), gets the row as read (ROW1/2, ROW2/4; Sales and
//     Purchase Header: the stored Applies-to ID), with the caller's filters (extensions: 1..2, 1|2); temporary (T0, T1D): xf= empty.
//     The same in the own OnDelete with three, five and six field-only extensions (T3, T5, T6), and on XApp A's tables with none, one
//     extension of this app or of XApp A, and in this app's extension's OnBeforeDelete (D0, DX, DS, DR).
//   - xRec's filters there are Rec's at the Validate: after SetRange("Entry No.", 1) or SetFilter 1..9 in the own OnDelete xf= shows
//     them (rf= too), while x= stays the row as read, also for a second Validate after the first changed Aux (TV, TV1). A SetRange in
//     the own OnDelete narrows the rows DeleteAll(true) goes on to delete (row 2 stays), and the caller's record keeps its filters.
//   - Rec in that OnDelete carries the caller's filters, so xf= and rf= show the caller's filter beside the trigger's: under a filter
//     on the first field of a two-field key while the trigger writes the second (TK: "Doc No.: 1, Line No.: 1" and ".. 1..9"), under
//     a filter on a field outside the key (TV: "Entry No.: 1, Mode: RANGE"); with no caller's filter the trigger's alone. x= is the
//     row as read in each, and the rows run and left are as in TV.
//   - The tag lines: in ES, EO and E3-E5 each Validate runs in the trigger the Mode names (E1.OD, E1.AD, E1.BD for the procedure, the
//     middle or last extension's BD), entered with the row as read in Rec (r=ROW1/2). In EW the own OnDelete runs after the
//     extension's OnBeforeDelete (OWN.OD r=TRIG/9) and before the extension's OnDelete (E1.OD r=OWN/2).
//   - A subscriber of the row's OnBeforeDeleteEvent on DeleteAll(true) gets Rec as read, with the caller's filters (S r=ROW1/2
//     rf=Entry No.: 1..2). What it writes to Rec stays in Rec for the own OnDelete (S0, S1: P.D r=SUBS, V r=TRIG/9/SUBS; Sales
//     Header: SH.AD r=XOV51|SUBS), but xRec there stays the row as read, with the caller's filters, in the procedure (P.D) and the
//     OnValidate of the own OnDelete's Validate (x=ROW1/2, x=ROW1/2/ on S0 and S1; Sales Header x=XOV51|XOVA1| with an empty Your
//     Reference), whether the subscriber assigned, validated or only read, with no extension and with one field-only extension
//     (T0/T1, S0/S1, TV/TV1); on Sales Header too. In the OnValidate that the subscriber's own Validate runs, xRec is that row as
//     read too (V r=ROW1/5 x=ROW1/2; SV r=ROW1/2/SUBS x=ROW1/2/; SH.YR r=XOV51|SUBS x=XOV51|XOVA1|), with the caller's filters.
// Not measured: on this app's tables a DeleteAll row's Validate in a trigger of seven or more extensions or of an extension of
//   another app on a table of this app; Delete and DeleteAll on Job, G/L Budget Entry and Bank Acc. Reconciliation Line (their
//   OnDelete runs no Validate, by Microsoft's source), DeleteAll on a temporary Sales Header; Sales Header and Purchase Header with
//   field-only extensions alone (the corpus app already extends them, corpus PR 1829; al-runner issue 10402 has a standalone repro,
//   and T1 against T1D shows the one extension's triggers do not change the result); a Validate after other record methods on Rec
//   than LockTable and FieldNo in G/L Budget Entry's OnInsert; Rename and Modify; a subscriber's write before the own trigger on
//   Insert(true) and Delete(true) of this app's tables, on a temporary record, on Purchase Header, from subscribers of other events
//   than OnBeforeDeleteEvent, and on a table with two or more extensions.
// BC versions: 27, 28, 29

codeunit 88802 "LT XOV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XOV Log";

    local procedure Initialize()
    var
        T0: Record "LT XOV T0";
        T1: Record "LT XOV T1";
        T2: Record "LT XOV T2";
        T4: Record "LT XOV T4";
        T5: Record "LT XOV T5";
        T1D: Record "LT XOV T1D";
        T3: Record "LT XOV T3";
        T6: Record "LT XOV T6";
        ER: Record "LT XOV ER";
        TP: Record "LT XOV TP";
        ES: Record "LT XOV ES";
        EO: Record "LT XOV EO";
        EW: Record "LT XOV EW";
        E3: Record "LT XOV E3";
        E4: Record "LT XOV E4";
        E5: Record "LT XOV E5";
        TV: Record "LT XOV TV";
        TV1: Record "LT XOV TV1";
        TK: Record "LT XOV TK";
        D0: Record "XA XOV D0";
        DX: Record "XA XOV DX";
        DS: Record "XA XOV DS";
        DR: Record "XA XOV DR";
        S0: Record "LT XOV S0";
        S1: Record "LT XOV S1";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        // The subscriber switch is SingleInstance: a cell that raised before switching it off must not leave it on.
        Subs.SetAct('');
        T0.DeleteAll(false);
        T1.DeleteAll(false);
        T2.DeleteAll(false);
        T4.DeleteAll(false);
        T5.DeleteAll(false);
        T1D.DeleteAll(false);
        T3.DeleteAll(false);
        T6.DeleteAll(false);
        ER.DeleteAll(false);
        TP.DeleteAll(false);
        ES.DeleteAll(false);
        EO.DeleteAll(false);
        EW.DeleteAll(false);
        E3.DeleteAll(false);
        E4.DeleteAll(false);
        E5.DeleteAll(false);
        TV.DeleteAll(false);
        TV1.DeleteAll(false);
        TK.DeleteAll(false);
        D0.DeleteAll(false);
        DX.DeleteAll(false);
        DS.DeleteAll(false);
        DR.DeleteAll(false);
        S0.DeleteAll(false);
        S1.DeleteAll(false);
        CleanMicrosoftRows();
        Log.Reset();
    end;

    local procedure CleanMicrosoftRows()
    var
        SH: Record "Sales Header";
        SHA: Record "Sales Header Archive";
        PH: Record "Purchase Header";
        PHA: Record "Purchase Header Archive";
        Jb: Record Job;
        GLBE: Record "G/L Budget Entry";
        GLBN: Record "G/L Budget Name";
        BARL: Record "Bank Acc. Reconciliation Line";
        BAR: Record "Bank Acc. Reconciliation";
    begin
        SH.SetFilter("No.", 'XOV*');
        SH.DeleteAll(false);
        SHA.SetFilter("No.", 'XOV*');
        SHA.DeleteAll(false);
        PH.SetFilter("No.", 'XOV*');
        PH.DeleteAll(false);
        PHA.SetFilter("No.", 'XOV*');
        PHA.DeleteAll(false);
        Jb.SetRange(Description, 'LTXOVJOB');
        Jb.DeleteAll(false);
        GLBE.SetRange("Budget Name", 'LTXOV');
        GLBE.DeleteAll(false);
        GLBN.SetRange(Name, 'LTXOV');
        GLBN.DeleteAll(false);
        BARL.SetRange("Bank Account No.", 'LTXOV');
        BARL.DeleteAll(false);
        BAR.SetRange("Bank Account No.", 'LTXOV');
        BAR.DeleteAll(false);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure NewSalesOrder(No: Code[20]; AppliesToId: Code[50])
    var
        SH: Record "Sales Header";
    begin
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := No;
        SH.Insert(true);
        SH."Applies-to ID" := AppliesToId;
        SH.Modify(false);
    end;

    local procedure NewPurchaseOrder(No: Code[20]; AppliesToId: Code[50])
    var
        PH: Record "Purchase Header";
    begin
        PH.Init();
        PH."Document Type" := PH."Document Type"::Order;
        PH."No." := No;
        PH.Insert(true);
        PH."Applies-to ID" := AppliesToId;
        PH.Modify(false);
    end;

    [Test]
    procedure SalesHeader_Insert()
    var
        SH: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XOV1';
        SH."Your Reference" := 'CALLER';
        SH.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'SH.LOC r=XOV1|No x=XOV1|CALLER|Yes xf=');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_SetRange()
    var
        SH: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SH.Init();
        SH.SetRange("Document Type", SH."Document Type"::Order);
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XOV1';
        SH."Your Reference" := 'CALLER';
        SH.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'SH.LOC r=XOV1|No x=XOV1|CALLER|Yes xf=Document Type: Order');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Insert_Temporary()
    var
        SH: Record "Sales Header" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XOV1';
        SH."Your Reference" := 'CALLER';
        SH.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'SH.LOC r=XOV1|No x=XOV1|CALLER|Yes xf=');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete()
    var
        SH: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        NewSalesOrder('XOV2', 'XOVAPPLY');
        Log.Reset();
        SH.Get(SH."Document Type"::Order, 'XOV2');
        SH."Your Reference" := 'CALLD';
        SH.Delete(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'SH.INC r=XOV2| x=XOV2|XOVAPPLY|CALLD xf=');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_SetRange()
    var
        SH: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        NewSalesOrder('XOV2', 'XOVAPPLY');
        Log.Reset();
        SH.SetRange("Document Type", SH."Document Type"::Order);
        SH.Get(SH."Document Type"::Order, 'XOV2');
        SH."Your Reference" := 'CALLD';
        SH.Delete(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'SH.INC r=XOV2| x=XOV2|XOVAPPLY|CALLD xf=Document Type: Order');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_Delete_Temporary()
    var
        SH: Record "Sales Header" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XOV2';
        SH.Insert(true);
        SH."Applies-to ID" := 'XOVAPPLY';
        SH.Modify(false);
        Log.Reset();
        SH.Get(SH."Document Type"::Order, 'XOV2');
        SH."Your Reference" := 'CALLD';
        SH.Delete(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'SH.INC r=XOV2| x=XOV2|XOVAPPLY|CALLD xf=');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_DeleteAll()
    var
        SH: Record "Sales Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        NewSalesOrder('XOV51', 'XOVA1');
        NewSalesOrder('XOV52', 'XOVA2');
        Log.Reset();
        SH.SetFilter("No.", 'XOV5*');
        SH."Your Reference" := 'CALLD';
        SH.DeleteAll(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SH.INC r=XOV51| x=XOV51|XOVA1| xf=No.: XOV5*');
        Observer.Expect('l2', 'SH.INC r=XOV52| x=XOV52|XOVA2| xf=No.: XOV5*');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Insert()
    var
        PH: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        PH.Init();
        PH."Document Type" := PH."Document Type"::Order;
        PH."No." := 'XOV1';
        PH."Your Reference" := 'CALLER';
        PH.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'PH.SELL r=XOV1|No x=XOV1|CALLER|Yes xf=');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_Delete()
    var
        PH: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        NewPurchaseOrder('XOV2', 'XOVAPPLY');
        Log.Reset();
        PH.Get(PH."Document Type"::Order, 'XOV2');
        PH."Your Reference" := 'CALLD';
        PH.Delete(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'PH.INC r=XOV2| x=XOV2|XOVAPPLY|CALLD xf=');
        Observer.Verify();
    end;

    [Test]
    procedure PurchaseHeader_DeleteAll()
    var
        PH: Record "Purchase Header";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        NewPurchaseOrder('XOV51', 'XOVA1');
        NewPurchaseOrder('XOV52', 'XOVA2');
        Log.Reset();
        PH.SetFilter("No.", 'XOV5*');
        PH."Your Reference" := 'CALLD';
        PH.DeleteAll(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'PH.INC r=XOV51| x=XOV51|XOVA1| xf=No.: XOV5*');
        Observer.Expect('l2', 'PH.INC r=XOV52| x=XOV52|XOVA2| xf=No.: XOV5*');
        Observer.Verify();
    end;

    [Test]
    procedure Job_Insert()
    var
        Jb: Record Job;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Jb.Init();
        Jb.Description := 'LTXOVJOB';
        Jb.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'JOB.WPM r=Yes|Yes|BEFORE x=|LTXOVJOB|Yes|Yes| xf=');
        Observer.Verify();
    end;

    [Test]
    procedure GLBudgetEntry_Insert()
    var
        GLBN: Record "G/L Budget Name";
        GLBE: Record "G/L Budget Entry";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        GLBN.Init();
        GLBN.Name := 'LTXOV';
        GLBN.Insert(false);
        GLBE.Init();
        GLBE."Budget Name" := 'LTXOV';
        GLBE."G/L Account No." := 'XOVACC';
        GLBE.Date := WorkDate();
        GLBE.Description := 'CALLER';
        GLBE.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'GLBE.DIM r=No|No|BEFORE x=Yes|CALLER|Yes|Yes| xf=');
        Observer.Verify();
    end;

    [Test]
    procedure BankAccReconLine_Insert()
    var
        BAR: Record "Bank Acc. Reconciliation";
        BARL: Record "Bank Acc. Reconciliation Line";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        BAR.Init();
        BAR."Statement Type" := BAR."Statement Type"::"Bank Reconciliation";
        BAR."Bank Account No." := 'LTXOV';
        BAR."Statement No." := 'XOV1';
        BAR.Insert(false);
        BARL.Init();
        BARL."Statement Type" := BARL."Statement Type"::"Bank Reconciliation";
        BARL."Bank Account No." := 'LTXOV';
        BARL."Statement No." := 'XOV1';
        BARL."Statement Line No." := 10000;
        BARL."Statement Amount" := 100;
        BARL."Applied Entries" := 5;
        BARL.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'BARL.AA r=0 x=10000|100.00|5 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T0_Insert()
    var
        R: Record "LT XOV T0";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T0_Delete()
    var
        R: Record "LT XOV T0";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Insert()
    var
        R: Record "LT XOV T1";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T1_Delete()
    var
        R: Record "LT XOV T1";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Insert()
    var
        R: Record "LT XOV T2";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T2_Delete()
    var
        R: Record "LT XOV T2";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Insert()
    var
        R: Record "LT XOV T4";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T4_Delete()
    var
        R: Record "LT XOV T4";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Insert()
    var
        R: Record "LT XOV T5";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T5_Delete()
    var
        R: Record "LT XOV T5";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T1D_Insert()
    var
        R: Record "LT XOV T1D";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'E.BI x=CALL/1');
        Observer.Expect('l2', 'P.I x=CALL/1');
        Observer.Expect('l3', 'V r=TRIG/7 x=CALL/1 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T1D_Delete()
    var
        R: Record "LT XOV T1D";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'E.BD x=CALL/3');
        Observer.Expect('l2', 'P.D x=CALL/3');
        Observer.Expect('l3', 'V r=TRIG/9 x=CALL/3 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T0_Insert_SetRange()
    var
        R: Record "LT XOV T0";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R.SetRange("Entry No.", 1);
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=Entry No.: 1');
        Observer.Verify();
    end;

    [Test]
    procedure T0_Delete_SetRange()
    var
        R: Record "LT XOV T0";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1);
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=Entry No.: 1');
        Observer.Verify();
    end;

    [Test]
    procedure T0_DeleteAll_Range()
    var
        R: Record "LT XOV T0";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T1D_Insert_SetRange()
    var
        R: Record "LT XOV T1D";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R.SetRange("Entry No.", 1);
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'E.BI x=CALL/1');
        Observer.Expect('l2', 'P.I x=CALL/1');
        Observer.Expect('l3', 'V r=TRIG/7 x=CALL/1 xf=Entry No.: 1');
        Observer.Verify();
    end;

    [Test]
    procedure T1D_Delete_SetRange()
    var
        R: Record "LT XOV T1D";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1);
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'E.BD x=CALL/3');
        Observer.Expect('l2', 'P.D x=CALL/3');
        Observer.Expect('l3', 'V r=TRIG/9 x=CALL/3 xf=Entry No.: 1');
        Observer.Verify();
    end;

    [Test]
    procedure T1D_DeleteAll_Range()
    var
        R: Record "LT XOV T1D";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'E.BD x=ROW1/2');
        Observer.Expect('l2', 'P.D x=ROW1/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l4', 'E.BD x=ROW2/4');
        Observer.Expect('l5', 'P.D x=ROW2/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T1_DeleteAll_NoFilter()
    var
        R: Record "LT XOV T1";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T4_DeleteAll_FilterAlternatives()
    var
        R: Record "LT XOV T4";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetFilter("Entry No.", '1|2');
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1|2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1|2');
        Observer.Verify();
    end;

    [Test]
    procedure T2_DeleteAll_SetRangeOneValue()
    var
        R: Record "LT XOV T2";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1);
        R.Note := 'CALL';
        R.DeleteAll(true);
        R.Reset();
        ObserveLog(Observer);
        Observer.Observe('left', Format(R.Count()));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Job_Insert_Temporary()
    var
        Jb: Record Job temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Jb.Init();
        Jb.Description := 'LTXOVJOB';
        Jb.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'JOB.WPM r=Yes|Yes|BEFORE x=|LTXOVJOB|Yes|Yes| xf=');
        Observer.Verify();
    end;

    [Test]
    procedure GLBudgetEntry_Insert_SubscriberLocksRec()
    var
        GLBN: Record "G/L Budget Name";
        GLBE: Record "G/L Budget Entry";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        GLBN.Init();
        GLBN.Name := 'LTXOV';
        GLBN.Insert(false);
        GLBE.Init();
        GLBE."Budget Name" := 'LTXOV';
        GLBE."G/L Account No." := 'XOVACC';
        GLBE.Date := WorkDate();
        GLBE.Description := 'LOCKER';
        GLBE.Insert(true);
        ObserveLog(Observer);
        CleanMicrosoftRows();
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'GLBE.DIM r=No|No|BEFORE x=Yes|LOCKER|Yes|Yes| xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T0_DeleteAll_Range_Temporary()
    var
        R: Record "LT XOV T0" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure T1D_DeleteAll_Range_Temporary()
    var
        R: Record "LT XOV T1D" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'E.BD x=ROW1/2');
        Observer.Expect('l2', 'P.D x=ROW1/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=');
        Observer.Expect('l4', 'E.BD x=ROW2/4');
        Observer.Expect('l5', 'P.D x=ROW2/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=');
        Observer.Verify();
    end;

    [Test]
    procedure ER_Insert_SetRange()
    var
        R: Record "LT XOV ER";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R.Init();
        R.SetRange("Entry No.", 1);
        R."Entry No." := 1;
        R.Note := 'CALL';
        R.Aux := 1;
        R.Insert(true);
        ObserveLog(Observer);
        R.Reset();
        R.DeleteAll(false);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.I x=CALL/1');
        Observer.Expect('l2', 'V r=TRIG/7 x=CALL/1 xf=Entry No.: 1');
        Observer.Verify();
    end;

    [Test]
    procedure ER_Delete_SetRange()
    var
        R: Record "LT XOV ER";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW';
        R.Aux := 2;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1);
        R.Get(1);
        R.Note := 'CALL';
        R.Aux := 3;
        R.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'P.D x=CALL/3');
        Observer.Expect('l2', 'V r=TRIG/9 x=CALL/3 xf=Entry No.: 1');
        Observer.Verify();
    end;

    [Test]
    procedure ER_DeleteAll_Range()
    var
        R: Record "LT XOV ER";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TP_DeleteAll_Range_Proc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TPDeleteAllRange('PROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TP_DeleteAll_Range_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TPDeleteAllRange('DIRECT');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure ES_DeleteAll_Range_ExtOnDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ESDeleteAllRange('EXTONDEL');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.OD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.OD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure ES_DeleteAll_Range_ExtOnAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ESDeleteAllRange('EXTAFTER');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.AD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.AD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure ES_DeleteAll_Range_ExtProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ESDeleteAllRange('EXTPROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure ES_DeleteAll_Range_SecondExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ESDeleteAllRange('SECOND');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E2.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E2.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure EO_DeleteAll_Range_ExtOnDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EODeleteAllRange('EXTONDEL');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.OD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.OD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure EO_DeleteAll_Range_ExtOnAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EODeleteAllRange('EXTAFTER');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.AD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.AD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure EO_DeleteAll_Range_ExtProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EODeleteAllRange('EXTPROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure EW_DeleteAll_Range_ExtOnBeforeDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EWDeleteAllRange('EXTBEFORE');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'OWN.OD r=TRIG/9');
        Observer.Expect('l4', 'E1.BD r=ROW2/4');
        Observer.Expect('l5', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Expect('l6', 'OWN.OD r=TRIG/9');
        Observer.Verify();
    end;

    [Test]
    procedure EW_DeleteAll_Range_ExtOnDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        EWDeleteAllRange('EXTONDEL');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'OWN.OD r=ROW1/2');
        Observer.Expect('l2', 'E1.OD r=OWN/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l4', 'OWN.OD r=ROW2/4');
        Observer.Expect('l5', 'E1.OD r=OWN/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E3_DeleteAll_Range_FirstExt()
    var
        R: Record "LT XOV E3";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E4_DeleteAll_Range_FirstExt()
    var
        R: Record "LT XOV E4";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E5_DeleteAll_Range_FirstExt()
    var
        R: Record "LT XOV E5";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure ER_DeleteAll_FilterAlternatives()
    var
        R: Record "LT XOV ER";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetFilter("Entry No.", '1|2');
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1|2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1|2');
        Observer.Verify();
    end;

    [Test]
    procedure E3_DeleteAll_Range_ExtOnDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E3DeleteAllRange('EXTONDEL');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.OD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.OD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E3_DeleteAll_Range_ExtOnAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E3DeleteAllRange('EXTAFTER');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.AD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.AD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E3_DeleteAll_Range_ExtProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E3DeleteAllRange('EXTPROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E3_DeleteAll_Range_MiddleExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E3DeleteAllRange('MIDDLE');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E2.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E2.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E3_DeleteAll_Range_LastExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E3DeleteAllRange('LAST');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E3.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E3.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E4_DeleteAll_Range_ExtOnDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E4DeleteAllRange('EXTONDEL');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.OD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.OD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E4_DeleteAll_Range_ExtOnAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E4DeleteAllRange('EXTAFTER');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.AD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.AD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E4_DeleteAll_Range_ExtProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E4DeleteAllRange('EXTPROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E4_DeleteAll_Range_MiddleExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E4DeleteAllRange('MIDDLE');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E2.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E2.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E4_DeleteAll_Range_LastExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E4DeleteAllRange('LAST');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E4.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E4.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E5_DeleteAll_Range_ExtOnDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E5DeleteAllRange('EXTONDEL');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.OD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.OD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E5_DeleteAll_Range_ExtOnAfterDelete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E5DeleteAllRange('EXTAFTER');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.AD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.AD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E5_DeleteAll_Range_ExtProc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E5DeleteAllRange('EXTPROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E1.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E1.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E5_DeleteAll_Range_MiddleExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E5DeleteAllRange('MIDDLE');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E3.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E3.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure E5_DeleteAll_Range_LastExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        E5DeleteAllRange('LAST');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'E5.BD r=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'E5.BD r=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // T1 under SetRange 1..2: with one extension that adds a field only, a row's copy in the table's own OnDelete holds the
    // caller's filters (T1_DeleteAll_NoFilter sets none).
    [Test]
    procedure T1_DeleteAll_Range()
    var
        R: Record "LT XOV T1";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // TV (no table extension) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // The same with SetFilter("Entry No.", '1..9') on Rec before the Validate (every row stays in the view).
    [Test]
    procedure TV_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // The same with a Validate before that SetRange and one after it.
    [Test]
    procedure TV_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // TV1 (one table extension that adds a field only) under SetRange 1..2: the own OnDelete runs SetRange("Entry No.", 1) on Rec before its Validate.
    [Test]
    procedure TV1_DeleteAll_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV1DeleteAllRange('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // The same with SetFilter("Entry No.", '1..9') on Rec before the Validate (every row stays in the view).
    [Test]
    procedure TV1_DeleteAll_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV1DeleteAllRange('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // The same with a Validate before that SetRange and one after it.
    [Test]
    procedure TV1_DeleteAll_ValidateSetRangeValidate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TV1DeleteAllRange('TWICE', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/8 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // T0's code with three table extensions that add a field only, under SetRange 1..2.
    [Test]
    procedure T3_DeleteAll_Range()
    var
        R: Record "LT XOV T3";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // The same with five.
    [Test]
    procedure T5_DeleteAll_Range()
    var
        R: Record "LT XOV T5";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // The same with six.
    [Test]
    procedure T6_DeleteAll_Range()
    var
        R: Record "LT XOV T6";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // T0's code on a table of XApp A without table extension, under SetRange 1..2.
    [Test]
    procedure D0_DeleteAll_Range()
    var
        R: Record "XA XOV D0";
        XaLog: Codeunit "XA XOV Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        XaLog.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveXaLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // The same with one table extension of this app that adds a field only.
    [Test]
    procedure DX_DeleteAll_Range()
    var
        R: Record "XA XOV DX";
        XaLog: Codeunit "XA XOV Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        XaLog.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveXaLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // The same with one table extension of XApp A that adds a field only.
    [Test]
    procedure DS_DeleteAll_Range()
    var
        R: Record "XA XOV DS";
        XaLog: Codeunit "XA XOV Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        XaLog.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveXaLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // ER's code on a table of XApp A: this app's table extension validates in its OnBeforeDelete.
    [Test]
    procedure DR_DeleteAll_Range()
    var
        R: Record "XA XOV DR";
        XaLog: Codeunit "XA XOV Log";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        XaLog.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveXaLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'P.D x=ROW1/2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW2/4');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT XOV TP" with Mode, deleted by DeleteAll(true) under SetRange 1..2.
    local procedure TPDeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV TP";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    // The same rows of "LT XOV ES".
    local procedure ESDeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV ES";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    // The same rows of "LT XOV EO".
    local procedure EODeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV EO";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    // The same rows of "LT XOV EW".
    local procedure EWDeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV EW";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    // The same rows of "LT XOV E3".
    local procedure E3DeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV E3";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    // The same rows of "LT XOV E4".
    local procedure E4DeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV E4";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    // The same rows of "LT XOV E5".
    local procedure E5DeleteAllRange(Mode: Code[10])
    var
        R: Record "LT XOV E5";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
    end;

    local procedure ObserveXaLog(var Observer: Codeunit "Probe Observer")
    var
        XaLog: Codeunit "XA XOV Log";
        i: Integer;
    begin
        Observer.Observe('lines', Format(XaLog.Count()));
        for i := 1 to XaLog.Count() do
            Observer.Observe('l' + Format(i), XaLog.Line(i));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT XOV TV" with Mode, deleted by DeleteAll(true) under SetRange 1..2; then
    // the log, the caller's filters after the DeleteAll (cf) and the rows left in the table (left).
    local procedure TVDeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV TV";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // The same rows of "LT XOV TV1".
    local procedure TV1DeleteAllRange(Mode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV TV1";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := Mode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // Rec in a DeleteAll row's OnDelete carries the caller's filters, so xf= and rf= show the caller's filter beside the trigger's:
    // under a filter on the first field of a two-field key while the trigger writes the second (TK), under a filter on a field
    // outside the key (TV under SetRange(Mode)); with no caller's filter the trigger's alone. x= is the row as read in each, and the
    // rows run and left are as in TV_DeleteAll_SetRangeInTrigger and TV_DeleteAll_SetFilterInTrigger.
    // TK under the caller's SetRange("Doc No.", 1): the own OnDelete runs SetRange("Line No.", <this row>) before its Validate.
    [Test]
    procedure TK_DeleteAll_OtherKeyField_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TKDeleteAll('RANGE', Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Doc No.: 1, Line No.: 1 rf=Doc No.: 1, Line No.: 1');
        Observer.Expect('cf', 'Doc No.: 1');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // The same with SetFilter("Line No.", '1..9') (every row stays in the view).
    [Test]
    procedure TK_DeleteAll_OtherKeyField_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TKDeleteAll('FILTER', Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Doc No.: 1, Line No.: 1..9 rf=Doc No.: 1, Line No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Doc No.: 1, Line No.: 1..9 rf=Doc No.: 1, Line No.: 1..9');
        Observer.Expect('cf', 'Doc No.: 1');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV under the caller's SetRange(Mode, 'RANGE') (a field outside the key): the own OnDelete runs SetRange("Entry No.", 1).
    [Test]
    procedure TV_DeleteAll_CallerOffKey_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllCaller('RANGE', true, Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1, Mode: RANGE rf=Entry No.: 1, Mode: RANGE');
        Observer.Expect('cf', 'Mode: RANGE');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // The same with SetFilter("Entry No.", '1..9') under the caller's SetRange(Mode, 'FILTER').
    [Test]
    procedure TV_DeleteAll_CallerOffKey_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllCaller('FILTER', true, Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9, Mode: FILTER rf=Entry No.: 1..9, Mode: FILTER');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9, Mode: FILTER rf=Entry No.: 1..9, Mode: FILTER');
        Observer.Expect('cf', 'Mode: FILTER');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // TV with no caller's filter: the own OnDelete runs SetRange("Entry No.", 1).
    [Test]
    procedure TV_DeleteAll_NoCallerFilter_SetRangeInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllCaller('RANGE', false, Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1 rf=Entry No.: 1');
        Observer.Expect('cf', '');
        Observer.Expect('left', '1');
        Observer.Verify();
    end;

    // The same with SetFilter("Entry No.", '1..9').
    [Test]
    procedure TV_DeleteAll_NoCallerFilter_SetFilterInTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TVDeleteAllCaller('FILTER', false, Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..9 rf=Entry No.: 1..9');
        Observer.Expect('cf', '');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    // Rows (1, 1) (ROW1, Aux 2) and (1, 2) (ROW2, Aux 4) of "LT XOV TK" with RowMode, deleted by DeleteAll(true) under
    // SetRange("Doc No.", 1); then the log, the caller's filters and the rows left.
    local procedure TKDeleteAll(RowMode: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV TK";
    begin
        R."Doc No." := 1;
        R."Line No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := RowMode;
        R.Insert(false);
        R."Line No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Doc No.", 1);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT XOV TV" with RowMode, deleted by DeleteAll(true) under SetRange(Mode, RowMode)
    // (CallerFilter) or with no filter; then the log, the caller's filters and the rows left.
    local procedure TVDeleteAllCaller(RowMode: Code[10]; CallerFilter: Boolean; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV TV";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Mode := RowMode;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        if CallerFilter then
            R.SetRange(Mode, RowMode);
        R.Note := 'CALL';
        R.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        R.Reset();
        Observer.Observe('left', Format(R.Count()));
    end;

    // SB cells: an OnBeforeDeleteEvent subscriber of the row's table ("LT XOV Del Subs") acts on Rec before the own OnDelete of
    // each DeleteAll(true) row: it assigns Aux := 5 (Assigns), validates Aux to 5 (Validates; its OnValidate logs V r=../5) or only
    // reads Rec (Reads). T0 (no extension) and T1 (one field-only extension) call ReadX (P.D) before their Validate; TV and TV1
    // (Mode empty) validate directly; S0 and S1 run T0's code, and the subscriber writes Sub, which the own trigger leaves, so r=
    // shows the write in Rec (SV: Sub's OnValidate). Sales Header: the subscriber assigns or validates Your Reference := SUBS;
    // SH.INC as in SalesHeader_DeleteAll, SH.YR is Your Reference's OnAfterValidateEvent, SH.AD Rec in OnAfterDeleteEvent.
    [Test]
    procedure T0_DeleteAll_Range_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBT0DeleteAllRange('ASSIGN', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D x=ROW1/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D x=ROW2/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T0_DeleteAll_Range_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBT0DeleteAllRange('VALIDATE', Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=ROW1/5 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW1/2');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l5', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l6', 'V r=ROW2/5 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Expect('l7', 'P.D x=ROW2/4');
        Observer.Expect('l8', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T0_DeleteAll_Range_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBT0DeleteAllRange('READ', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D x=ROW1/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D x=ROW2/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T1_DeleteAll_Range_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBT1DeleteAllRange('ASSIGN', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D x=ROW1/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D x=ROW2/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T1_DeleteAll_Range_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBT1DeleteAllRange('VALIDATE', Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=ROW1/5 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D x=ROW1/2');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l5', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l6', 'V r=ROW2/5 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Expect('l7', 'P.D x=ROW2/4');
        Observer.Expect('l8', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure T1_DeleteAll_Range_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBT1DeleteAllRange('READ', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D x=ROW1/2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D x=ROW2/4');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TV_DeleteAll_Range_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBTVDeleteAllRange('ASSIGN', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l3', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TV_DeleteAll_Range_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBTVDeleteAllRange('VALIDATE', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=ROW1/5 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l5', 'V r=ROW2/5 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TV_DeleteAll_Range_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBTVDeleteAllRange('READ', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l3', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TV1_DeleteAll_Range_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBTV1DeleteAllRange('ASSIGN', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l3', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TV1_DeleteAll_Range_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBTV1DeleteAllRange('VALIDATE', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=ROW1/5 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l3', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l5', 'V r=ROW2/5 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l6', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure TV1_DeleteAll_Range_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBTV1DeleteAllRange('READ', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S r=ROW1/2 rf=Entry No.: 1..2');
        Observer.Expect('l2', 'V r=TRIG/9 x=ROW1/2 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Expect('l3', 'S r=ROW2/4 rf=Entry No.: 1..2');
        Observer.Expect('l4', 'V r=TRIG/9 x=ROW2/4 xf=Entry No.: 1..2 rf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_DeleteAll_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBSalesHeaderDeleteAll('ASSIGN', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SH.S r=XOV51| rf=No.: XOV5*');
        Observer.Expect('l2', 'SH.INC r=XOV51| x=XOV51|XOVA1| xf=No.: XOV5*');
        Observer.Expect('l3', 'SH.AD r=XOV51|SUBS');
        Observer.Expect('l4', 'SH.S r=XOV52| rf=No.: XOV5*');
        Observer.Expect('l5', 'SH.INC r=XOV52| x=XOV52|XOVA2| xf=No.: XOV5*');
        Observer.Expect('l6', 'SH.AD r=XOV52|SUBS');
        Observer.Verify();
    end;

    [Test]
    procedure SalesHeader_DeleteAll_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBSalesHeaderDeleteAll('VALIDATE', Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'SH.S r=XOV51| rf=No.: XOV5*');
        Observer.Expect('l2', 'SH.YR r=XOV51|SUBS x=XOV51|XOVA1| xf=No.: XOV5*');
        Observer.Expect('l3', 'SH.INC r=XOV51| x=XOV51|XOVA1| xf=No.: XOV5*');
        Observer.Expect('l4', 'SH.AD r=XOV51|SUBS');
        Observer.Expect('l5', 'SH.S r=XOV52| rf=No.: XOV5*');
        Observer.Expect('l6', 'SH.YR r=XOV52|SUBS x=XOV52|XOVA2| xf=No.: XOV5*');
        Observer.Expect('l7', 'SH.INC r=XOV52| x=XOV52|XOVA2| xf=No.: XOV5*');
        Observer.Expect('l8', 'SH.AD r=XOV52|SUBS');
        Observer.Verify();
    end;

    // The control of the two cells above: the subscriber reads Rec and writes nothing.
    [Test]
    procedure SalesHeader_DeleteAll_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBSalesHeaderDeleteAll('READ', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SH.S r=XOV51| rf=No.: XOV5*');
        Observer.Expect('l2', 'SH.INC r=XOV51| x=XOV51|XOVA1| xf=No.: XOV5*');
        Observer.Expect('l3', 'SH.AD r=XOV51|');
        Observer.Expect('l4', 'SH.S r=XOV52| rf=No.: XOV5*');
        Observer.Expect('l5', 'SH.INC r=XOV52| x=XOV52|XOVA2| xf=No.: XOV5*');
        Observer.Expect('l6', 'SH.AD r=XOV52|');
        Observer.Verify();
    end;

    [Test]
    procedure S0_DeleteAll_Range_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBS0DeleteAllRange('ASSIGN', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2/ rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D r=SUBS x=ROW1/2/');
        Observer.Expect('l3', 'V r=TRIG/9/SUBS x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4/ rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D r=SUBS x=ROW2/4/');
        Observer.Expect('l6', 'V r=TRIG/9/SUBS x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure S0_DeleteAll_Range_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBS0DeleteAllRange('VALIDATE', Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S r=ROW1/2/ rf=Entry No.: 1..2');
        Observer.Expect('l2', 'SV r=ROW1/2/SUBS x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D r=SUBS x=ROW1/2/');
        Observer.Expect('l4', 'V r=TRIG/9/SUBS x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l5', 'S r=ROW2/4/ rf=Entry No.: 1..2');
        Observer.Expect('l6', 'SV r=ROW2/4/SUBS x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Expect('l7', 'P.D r=SUBS x=ROW2/4/');
        Observer.Expect('l8', 'V r=TRIG/9/SUBS x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure S0_DeleteAll_Range_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBS0DeleteAllRange('READ', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2/ rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D r= x=ROW1/2/');
        Observer.Expect('l3', 'V r=TRIG/9/ x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4/ rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D r= x=ROW2/4/');
        Observer.Expect('l6', 'V r=TRIG/9/ x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure S1_DeleteAll_Range_SubscriberAssigns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBS1DeleteAllRange('ASSIGN', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2/ rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D r=SUBS x=ROW1/2/');
        Observer.Expect('l3', 'V r=TRIG/9/SUBS x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4/ rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D r=SUBS x=ROW2/4/');
        Observer.Expect('l6', 'V r=TRIG/9/SUBS x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure S1_DeleteAll_Range_SubscriberValidates()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBS1DeleteAllRange('VALIDATE', Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S r=ROW1/2/ rf=Entry No.: 1..2');
        Observer.Expect('l2', 'SV r=ROW1/2/SUBS x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l3', 'P.D r=SUBS x=ROW1/2/');
        Observer.Expect('l4', 'V r=TRIG/9/SUBS x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l5', 'S r=ROW2/4/ rf=Entry No.: 1..2');
        Observer.Expect('l6', 'SV r=ROW2/4/SUBS x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Expect('l7', 'P.D r=SUBS x=ROW2/4/');
        Observer.Expect('l8', 'V r=TRIG/9/SUBS x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    [Test]
    procedure S1_DeleteAll_Range_SubscriberReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        SBS1DeleteAllRange('READ', Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S r=ROW1/2/ rf=Entry No.: 1..2');
        Observer.Expect('l2', 'P.D r= x=ROW1/2/');
        Observer.Expect('l3', 'V r=TRIG/9/ x=ROW1/2/ xf=Entry No.: 1..2');
        Observer.Expect('l4', 'S r=ROW2/4/ rf=Entry No.: 1..2');
        Observer.Expect('l5', 'P.D r= x=ROW2/4/');
        Observer.Expect('l6', 'V r=TRIG/9/ x=ROW2/4/ xf=Entry No.: 1..2');
        Observer.Verify();
    end;

    // Rows 1 (ROW1, Aux 2) and 2 (ROW2, Aux 4) of "LT XOV T0", deleted by DeleteAll(true) under SetRange 1..2 while the subscriber acts by Act;
    // then the log.
    local procedure SBT0DeleteAllRange(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV T0";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        Subs.SetAct(Act);
        R.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
    end;

    // The same rows of "LT XOV T1".
    local procedure SBT1DeleteAllRange(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV T1";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        Subs.SetAct(Act);
        R.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
    end;

    // The same rows of "LT XOV TV".
    local procedure SBTVDeleteAllRange(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV TV";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        Subs.SetAct(Act);
        R.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
    end;

    // The same rows of "LT XOV TV1".
    local procedure SBTV1DeleteAllRange(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV TV1";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        Subs.SetAct(Act);
        R.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
    end;

    // The same rows of "LT XOV S0" (Sub empty).
    local procedure SBS0DeleteAllRange(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV S0";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        Subs.SetAct(Act);
        R.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
    end;

    // The same rows of "LT XOV S1" (Sub empty).
    local procedure SBS1DeleteAllRange(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT XOV S1";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        R."Entry No." := 1;
        R.Note := 'ROW1';
        R.Aux := 2;
        R.Insert(false);
        R."Entry No." := 2;
        R.Note := 'ROW2';
        R.Aux := 4;
        R.Insert(false);
        Log.Reset();
        R.SetRange("Entry No.", 1, 2);
        R.Note := 'CALL';
        Subs.SetAct(Act);
        R.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
    end;

    // Sales orders XOV51 (Applies-to ID XOVA1) and XOV52 (XOVA2), deleted by DeleteAll(true) under SetFilter XOV5* while the
    // subscriber acts by Act; then the log.
    local procedure SBSalesHeaderDeleteAll(Act: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        SH: Record "Sales Header";
        Subs: Codeunit "LT XOV Del Subs";
    begin
        NewSalesOrder('XOV51', 'XOVA1');
        NewSalesOrder('XOV52', 'XOVA2');
        Log.Reset();
        SH.SetFilter("No.", 'XOV5*');
        SH."Your Reference" := 'CALLD';
        Subs.SetAct(Act);
        SH.DeleteAll(true);
        Subs.SetAct('');
        ObserveLog(Observer);
        CleanMicrosoftRows();
    end;
}
