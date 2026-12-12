// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 55400-55449 in XRecWholeObjects.al (log, helper, library, subscribers,
//   tables Row/One/Two/Many with 1, 2 and 12 table extensions, extensions of Customer and Sales Line); Base Application tables Customer, Contact Business Relation,
//   Vendor, Contact, Sales Header, Sales Line (rows XRM*, deleted at the start of each test).
// Probe (al-runner issues 6924, 9498, 9995; owner decision 2026-12-02: xRec as one topic). Written against BC 28.5, observed
//   in a standalone app on BC 27.5, 28.5 and 29.0: all 416 tests gave the same values on the three versions.
// Test names: <record kind>_<origin>_<operation>. Every read site logs "site r=<Rec> x=<xRec>" in firing order. Sites: T.* table
//   trigger, E.* table extension trigger (B before, A after), S.* trigger event subscriber, H.*.var / H.*.val a codeunit that gets
//   Rec and xRec by var / by value, X<n>.* extension n of a count table, P.X / P.XK a table procedure called after the operation.
//   Fields: Row K/FldA/FldB/FldC/E; Customer No./Name/Address/Address 2/Last Date Modified set (L1) or empty (L0)/E; Sales Line Document
//   Type/Document No./Line No./Type/No./Description/Quantity/E.
// Facts:
//   - Insert, Modify and Delete called from code: xRec is the record variable as passed to the call (in-memory values, not the
//     stored row), at every site of the operation. Changes the triggers make to Rec do not reach xRec.
//   - Rename: xRec is the record as passed with the OLD key. Validate: xRec is the record before the assignment; a second Validate
//     sees the first one's value.
//   - The same holds for every origin (Get, FindSet, Init, own Insert/Modify/Validate before, assignment, Copy, TransferFields,
//     R := Other, committed row, a row another variable modified after our Get, SetLoadFields), temporary records, Customer,
//     Vendor, Contact and Sales Line, and for callers test, library codeunit, Codeunit.Run and Base Application code.
//   - A Modify, Delete or Rename on a stale buffer in the same session raises no error.
//   - One xRec per operation: an assignment to xRec through a var parameter (helper, subscriber, extension procedure) is seen by
//     every later site of the same operation, with 1, 2 and 12 extensions.
//   - Insert(false), Delete(false): no table or extension trigger runs. Modify(false): only the trigger events run (RunTrigger No).
//   - After the operation, a table procedure reads an empty xRec, except after Rename (old key kept).
//   - OnBefore/OnAfterValidateEvent subscribers fire for every field whose name has two or more characters. For a field whose name has ONE
//     character (A, B, C) they never fire (pinned by Names_OneCharacterField_Validate), neither before nor after, bound or not, with or without an OnValidate trigger on the field;
//     the table's own OnValidate trigger still runs. The fields of the table here are named FldA, FldB, FldC so that the events fire.
//     (Names_OneCharacterField_Validate: table 55430 with fields A, AB and B; a standalone app with more names first showed it.)
//   - A table procedure that assigns xRec (the implicit one) while the table's own OnInsert, OnModify, OnDelete, OnRename or field
//     OnValidate trigger runs: every later site of the operation sees the assignment (extension triggers, trigger events, codeunits
//     that get xRec). After the operation the procedure reads an empty xRec again (after Rename the changed old-key image stays).
//   - Insert(true) of a Customer or Vendor calls Base Application code (the contact update) that inserts a Contact with Insert(true):
//     the Contact extension triggers see xRec = the contact as passed to Insert, while Rec has the Last Date Modified the Contact's own
//     trigger set (BaseApp_CustInsertTrue, BaseApp_VendInsertTrue and every Cust_*_InsertTrue). The Contact number comes from a number
//     series and is logged as CTn.
//   - Cust_LoadFields_DeleteTrue (SetLoadFields(Name), Get, Delete(true)) asserts only E.BD and E.D, the lines both app contexts log.
//     What follows E.D depends on the other Customer extensions of the app, so it is not pinned: in a standalone app with no other
//     Customer extension, Delete(true) raised 'JIT loading of field(s): ''Address'' failed for table: ''Customer'' ...' (code
//     JustInTimeFieldLoad) and E.AD did not run; in the corpus app (corpus PR CI on 27.5, 28.5 and 29.0) it raises no error and E.AD runs.
//     Read of the code (not measured as its own cell): "LT XRM Log".Add gets Rec and xRec as Variants, so the fields it reads load
//     into a copy, not into the trigger's Rec; E.AD then reads a field that is not loaded after the row is gone. In the corpus app,
//     table extension 81760 (XRecMsMultiCustObjects.al) reads "Invoice Disc. Code" on Rec itself in its OnBeforeDelete, which loads
//     the record's fields while the row still exists. The shape with no other extension is pinned on an own table by
//     Row_LoadFields_DeleteTrue (JIT error after E.D). The test ends in asserterror so that it passes in both contexts.
// Not measured: page triggers (own topic in testpage/ and pages/); extensions in several apps (corpus 1843 shows no layout effect;
//   trigger order across apps: al-runner issue 9785); Insert from Base Application code other than the contact update of a Customer or Vendor.
// BC versions: 27, 28, 29
codeunit 55449 "LT XRM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRM Log";
        Subs: Codeunit "LT XRM Subs";
        Bound: Boolean;

    local procedure Start()
    var
        Row: Record "LT XRM Row";
        One: Record "LT XRM One";
        Two: Record "LT XRM Two";
        Many: Record "LT XRM Many";
        Cust: Record Customer;
        Vend: Record Vendor;
        Cont: Record Contact;
        CBR: Record "Contact Business Relation";
        SH: Record "Sales Header";
        SL: Record "Sales Line";
    begin
        if not Bound then
            Bound := BindSubscription(Subs);
        Row.DeleteAll(false);
        One.DeleteAll(false);
        Two.DeleteAll(false);
        Many.DeleteAll(false);
        Cust.SetFilter("No.", 'XRM*');
        Cust.DeleteAll(false);
        Vend.SetFilter("No.", 'XRM*');
        Vend.DeleteAll(false);
        Cont.SetFilter("No.", 'XRM*');
        Cont.DeleteAll(false);
        Cont.Reset();
        Cont.SetFilter(Name, 'XRM*');
        Cont.DeleteAll(false);
        CBR.SetFilter("No.", 'XRM*');
        CBR.DeleteAll(false);
        SL.SetRange("Document Type", SL."Document Type"::Order);
        SL.SetFilter("Document No.", 'XRM*');
        SL.DeleteAll(false);
        SH.SetRange("Document Type", SH."Document Type"::Order);
        SH.SetFilter("No.", 'XRM*');
        SH.DeleteAll(false);
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XRM1';
        SH.Insert(false);
        Log.Reset();
        Log.Enable();
    end;

    local procedure Flush(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe(Format(i), Log.Line(i));
        Log.Reset();
        Log.Disable();
    end;

    local procedure Seed(var O: Record "LT XRM Row")
    begin
        O.Init();
        O.K := 'K1';
        O.FldA := 'OA';
        O.FldB := 1;
        O.FldC := 'OC';
        O.E := 'OE';
        O.Insert(false);
    end;

    local procedure SeedTemp(var R: Record "LT XRM Row" temporary)
    begin
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.E := 'OE';
        R.Insert(false);
    end;

    local procedure Seed(var O: Record Customer)
    begin
        O.Init();
        O."No." := 'XRM1';
        O.Name := 'OA';
        O.Address := 'OB';
        O."Address 2" := 'OC';
        O."LT XRM E" := 'OE';
        O.Insert(false);
    end;

    local procedure Seed(var O: Record Vendor)
    begin
        O.Init();
        O."No." := 'XRM1';
        O.Name := 'OA';
        O.Address := 'OB';
        O."Address 2" := 'OC';
        O.Insert(false);
    end;

    local procedure Seed(var O: Record Contact)
    begin
        O.Init();
        O."No." := 'XRM1';
        O.Name := 'OA';
        O.Address := 'OB';
        O."Address 2" := 'OC';
        O.Insert(false);
    end;

    local procedure SeedLine(var SL: Record "Sales Line")
    begin
        SL.Init();
        SL."Document Type" := SL."Document Type"::Order;
        SL."Document No." := 'XRM1';
        SL."Line No." := 10000;
        SL.Description := 'D1';
        SL."LT XRM E" := 'OE';
        SL.Insert(false);
    end;

    local procedure SeedOne(var R: Record "LT XRM One")
    begin
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.Insert(false);
    end;

    local procedure SeedTwo(var R: Record "LT XRM Two")
    begin
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.Insert(false);
    end;

    local procedure SeedMany(var R: Record "LT XRM Many")
    begin
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.Insert(false);
    end;

    [Test]
    procedure Row_Fresh_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/FA/0/NC/ x=K2/FA/0/NC/');
        Observer.Expect('2', 'T.I r=K2/FA/0/NC/ x=K2/FA/0/NC/');
        Observer.Expect('3', 'E.I r=K2/FA/0/NC/ x=K2/FA/0/NC/');
        Observer.Expect('4', 'E.AI r=K2/FA/0/NC/ x=K2/FA/0/NC/');
        Observer.Expect('5', 'P.X r=K2/FA/0/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/FA/0/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'E.BM r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'T.M r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('4', 'H.M.var r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('5', 'H.M.val r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('6', 'E.M r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('7', 'E.AM r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('8', 'S.AM Yes r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('9', 'P.X r=K1/FA/0/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'S.AM No r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'P.X r=K1/FA/0/NC/ x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'T.D r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'E.D r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('4', 'E.AD r=K1/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('5', 'P.X r=K1/FA/0/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/FA/0/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'E.BR r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'T.R r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('4', 'E.R r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('5', 'E.AR r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('6', 'S.AR Yes r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('7', 'P.X r=K9/FA/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('8', 'P.XK K1|FA|0|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('6', 'P.X r=K1/V1/0/NC/ x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('6', 'S.BV r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('7', 'T.VA r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('8', 'H.VA.var r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('9', 'H.VA.val r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('10', 'S.AV r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('11', 'P.X r=K1/V2/0/NC/ x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1/FA/0/NC/');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/FA/0/NC/V1 x=K1/FA/0/NC/');
        Observer.Expect('2', 'P.X r=K1/FA/0/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_FindSet_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetRange(K, 'K1');
        R.FindSet();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('2', 'T.I r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('3', 'E.I r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('4', 'E.AI r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('5', 'P.X r=K2/IA/1/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/IA/1/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'E.BM r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'T.M r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.M.var r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'H.M.val r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'E.M r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('7', 'E.AM r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('8', 'S.AM Yes r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('9', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'S.AM No r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.D r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'E.D r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'E.AD r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'E.BR r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'T.R r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'E.R r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'E.AR r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'S.AR Yes r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('7', 'P.X r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('8', 'P.XK K1|IA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/ x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/ x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/ x=K1/V1/1/NC/');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/ x=K1/V1/1/NC/');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/ x=K1/V1/1/NC/');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsert_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/IA/1/NC/V1 x=K1/IA/1/NC/');
        Observer.Expect('2', 'P.X r=K1/IA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('2', 'T.I r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('3', 'E.I r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('4', 'E.AI r=K2/IA/1/NC/ x=K2/IA/1/NC/');
        Observer.Expect('5', 'P.X r=K2/IA/1/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/IA/1/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'E.BM r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'T.M r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.M.var r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'H.M.val r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'E.M r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('7', 'E.AM r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('8', 'S.AM Yes r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('9', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'S.AM No r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.D r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'E.D r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'E.AD r=K1/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/IA/1/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'E.BR r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'T.R r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'E.R r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'E.AR r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'S.AR Yes r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('7', 'P.X r=K9/IA/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('8', 'P.XK K1|IA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/ x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/ x=K1/V1/1/NC/');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/ x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/ x=K1/IA/1/NC/');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/ x=K1/V1/1/NC/');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/ x=K1/V1/1/NC/');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/ x=K1/V1/1/NC/');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterInsertTrue_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.Init();
        R.K := 'K1';
        R.FldA := 'IA';
        R.FldB := 1;
        R.Insert(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/IA/1/NC/V1 x=K1/IA/1/NC/');
        Observer.Expect('2', 'P.X r=K1/IA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/MA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/MA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|MA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModify_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/MA/1/NC/V1 x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/MA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/MA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/MA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|MA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterModifyTrue_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(true);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/MA/1/NC/V1 x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/MA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/PA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/PA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|PA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/PA/1/NC/V1 x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/PA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/SA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/SA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|SA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterAssign_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/SA/1/NC/V1 x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/SA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Copy_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Copy(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_TransferFields_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R.Init();
        R.TransferFields(O2);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_RecAssign_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        O2.Get('K1');
        R := O2;
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Committed_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        Commit();
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Stale_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        O2.Get('K1');
        O2.FldA := 'ZA';
        O2.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('2', 'T.I r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('3', 'E.I r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('4', 'E.AI r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('5', 'P.X r=K2//0/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2//0/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'E.BM r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'T.M r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.M.var r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'H.M.val r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'E.M r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('7', 'E.AM r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('8', 'S.AM Yes r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('9', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'S.AM No r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.D r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'E.D r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'E.AD r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'E.BR r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'T.R r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'E.R r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'E.AR r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'S.AR Yes r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('7', 'P.X r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('8', 'P.XK K1||0|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'P.X r=K1/V1/0/NC/ x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'S.BV r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('7', 'T.VA r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('8', 'H.VA.var r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('9', 'H.VA.val r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('10', 'S.AV r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('11', 'P.X r=K1/V2/0/NC/ x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_InitAfterGet_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1//0/NC/V1 x=K1//0/NC/');
        Observer.Expect('2', 'P.X r=K1//0/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Names_OneCharacterField_Validate()
    var
        Observer: Codeunit "Probe Observer";
        NameSubs: Codeunit "LT XRM Name Subs";
        N: Record "LT XRM Names";
    begin
        Start();
        BindSubscription(NameSubs);
        N.DeleteAll(false);
        N.Init();
        N.K := 'K1';
        N.Insert(false);
        Log.Reset();
        N.Validate(A, 'X');
        N.Validate(AB, 'X');
        N.Validate(B, 'X');
        UnbindSubscription(NameSubs);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'N.VA');
        Observer.Expect('2', 'S.BVAB');
        Observer.Expect('3', 'N.VAB');
        Observer.Expect('4', 'S.AVAB');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Delete(true);
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'JIT loading of field(s): ''FldB'' failed for table: ''LT XRM Row'' identification values: ''K=''K1''''');
        Observer.Expect('err|code', 'JustInTimeFieldLoad');
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Rename('K9');
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'JIT loading of field(s): ''FldB'' failed for table: ''LT XRM Row'' identification values: ''K=''K1''''');
        Observer.Expect('err|code', 'JustInTimeFieldLoad');
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_LoadFields_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.SetLoadFields(FldA);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Modify(true);
        Observer.ObserveError('err');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('err|text', 'The LT XRM Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Modify(false);
        Observer.ObserveError('err');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('err|text', 'The LT XRM Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Delete(true);
        Observer.ObserveError('err');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('err|text', 'The LT XRM Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('5', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Delete(false);
        Observer.ObserveError('err');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('err|text', 'The LT XRM Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        asserterror R.Rename('K9');
        Observer.ObserveError('err');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('err|text', 'The LT XRM Row does not exist. Identification fields and values: K=''K1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllGet_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.DeleteAll(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Get_ValidateC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        R.Validate(FldC, 'V3');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BVC r=K1/OA/1/V3/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'S.AVC r=K1/OA/1/V3/OE x=K1/OA/1/OC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/V3/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Fresh_ValidateC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        Log.Reset();
        R.Validate(FldC, 'V3');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BVC r=K1/FA/0/V3/ x=K1/FA/0//');
        Observer.Expect('2', 'S.AVC r=K1/FA/0/V3/ x=K1/FA/0//');
        Observer.Expect('3', 'P.X r=K1/FA/0/V3/ x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_AfterValidate_ValidateC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        Log.Reset();
        R.Validate(FldC, 'V3');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BVC r=K1/PA/1/V3/OE x=K1/PA/1/OC/OE');
        Observer.Expect('2', 'S.AVC r=K1/PA/1/V3/OE x=K1/PA/1/OC/OE');
        Observer.Expect('3', 'P.X r=K1/PA/1/V3/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Get_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/OA/1/NC/OE x=K2/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterInsert_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/OA/1/NC/V1 x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/OA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/MA/1/NC/OE x=K2/MA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/MA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/MA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/MA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/MA/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|MA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/MA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterModify_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'MA';
        R.Modify(false);
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/MA/1/NC/V1 x=K1/MA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/MA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/PA/1/NC/OE x=K2/PA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/PA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/PA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/PA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/PA/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|PA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/PA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterValidate_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Validate(FldA, 'PA');
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/PA/1/NC/V1 x=K1/PA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/PA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('2', 'T.I r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('3', 'E.I r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('4', 'E.AI r=K2/SA/1/NC/OE x=K2/SA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K2/SA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2/SA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'E.M r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('7', 'E.AM r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.D r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'E.D r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'E.AD r=K1/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1/SA/1/NC/OE x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'E.BR r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'T.R r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'E.R r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'E.AR r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'S.AR Yes r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('7', 'P.X r=K9/SA/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('8', 'P.XK K1|SA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/NC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/NC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/NC/OE x=K1/SA/1/NC/OE');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/OE x=K1/V1/1/NC/OE');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_AfterAssign_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.FldA := 'SA';
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1/SA/1/NC/V1 x=K1/SA/1/NC/OE');
        Observer.Expect('2', 'P.X r=K1/SA/1/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('2', 'T.I r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('3', 'E.I r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('4', 'E.AI r=K2//0/NC/ x=K2//0/NC/');
        Observer.Expect('5', 'P.X r=K2//0/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.K := 'K2';
        R.Insert(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K2//0/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'E.BM r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'T.M r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.M.var r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'H.M.val r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'E.M r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('7', 'E.AM r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('8', 'S.AM Yes r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('9', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'S.AM No r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BD r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.D r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'E.D r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'E.AD r=K1//0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Delete(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K1//0/NC/ x=0//');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'E.BR r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'T.R r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'E.R r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'E.AR r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'S.AR Yes r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('7', 'P.X r=K9//0/NC/ x=K1//0/NC/');
        Observer.Expect('8', 'P.XK K1||0|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'P.X r=K1/V1/0/NC/ x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'S.BV r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('7', 'T.VA r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('8', 'H.VA.var r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('9', 'H.VA.val r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('10', 'S.AV r=K1/V2/0/NC/ x=K1/V1/0/NC/');
        Observer.Expect('11', 'P.X r=K1/V2/0/NC/ x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(FldA, 'V1');
        R.Validate(FldB, 7);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('2', 'T.VA r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('3', 'H.VA.var r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('4', 'H.VA.val r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('5', 'S.AV r=K1/V1/0/NC/ x=K1//0/NC/');
        Observer.Expect('6', 'S.BVB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('7', 'T.VB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('8', 'S.AVB r=K1/V1/7/NC/ x=K1/V1/0/NC/');
        Observer.Expect('9', 'P.X r=K1/V1/7/NC/ x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_InitAfterGet_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row" temporary;
    begin
        Start();
        SeedTemp(R);
        R.Get('K1');
        R.Init();
        R.FldC := 'NC';
        Log.Reset();
        R.Validate(E, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.VE r=K1//0/NC/V1 x=K1//0/NC/');
        Observer.Expect('2', 'P.X r=K1//0/NC/V1 x=0//');
        Observer.Expect('3', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/FA//NC/L0/ x=XRM2/FA//NC/L0/');
        Observer.Expect('2', 'S.BV r=XRM2/FA//NC/L0 x=XRM2/FA//NC/L0');
        Observer.Expect('3', 'S.AV r=XRM2/FA//NC/L0 x=XRM2/FA//NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/FA//NC/L0 x=CTN/FA//NC/L0');
        Observer.Expect('5', 'C.I r=CTN/FA//NC/L1 x=CTN/FA//NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/FA//NC/L1 x=CTN/FA//NC/L0');
        Observer.Expect('7', 'E.I r=XRM2/FA//NC/L1/ x=XRM2/FA//NC/L0/');
        Observer.Expect('8', 'E.AI r=XRM2/FA//NC/L1/ x=XRM2/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'E.BM r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('3', 'E.M r=XRM1/FA//NC/L1/ x=XRM1/FA//NC/L0/');
        Observer.Expect('4', 'E.AM r=XRM1/FA//NC/L1/ x=XRM1/FA//NC/L0/');
        Observer.Expect('5', 'S.AM Yes r=XRM1/FA//NC/L1/ x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'S.AM No r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'E.D r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('3', 'E.AD r=XRM1/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'E.BR r=XRM9/FA//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('3', 'E.R r=XRM9/FA//NC/L1/ x=XRM1/FA//NC/L0/');
        Observer.Expect('4', 'E.AR r=XRM9/FA//NC/L1/ x=XRM1/FA//NC/L0/');
        Observer.Expect('5', 'S.AR Yes r=XRM9/FA//NC/L1/ x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'S.AV r=XRM1/V1//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'S.AV r=XRM1/V1//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('3', 'S.BV r=XRM1/V2//NC/L0/ x=XRM1/V1//NC/L0/');
        Observer.Expect('4', 'S.AV r=XRM1/V2//NC/L0/ x=XRM1/V1//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Expect('2', 'S.AV r=XRM1/V1//NC/L0/ x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Fresh_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'FA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/FA//NC/L0/V1 x=XRM1/FA//NC/L0/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/OA/OB/NC/L0/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.BV r=XRM2/OA/OB/NC/L0 x=XRM2/OA/OB/NC/L0');
        Observer.Expect('3', 'S.AV r=XRM2/OA/OB/NC/L0 x=XRM2/OA/OB/NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/OA/OB/NC/L0 x=CTN/OA/OB/NC/L0');
        Observer.Expect('5', 'C.I r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('7', 'E.I r=XRM2/OA/OB/NC/L1/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Expect('8', 'E.AI r=XRM2/OA/OB/NC/L1/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BM r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.M r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AM r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AM Yes r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.D r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.AD r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BR r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.R r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AR r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AR Yes r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Get_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/OA/OB/NC/L0/V1 x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/IA/IB/NC/L1/ x=XRM2/IA/IB/NC/L1/');
        Observer.Expect('2', 'S.BV r=XRM2/IA/IB/NC/L1 x=XRM2/IA/IB/NC/L1');
        Observer.Expect('3', 'S.AV r=XRM2/IA/IB/NC/L1 x=XRM2/IA/IB/NC/L1');
        Observer.Expect('4', 'C.BI r=CTN/IA/IB/NC/L1 x=CTN/IA/IB/NC/L1');
        Observer.Expect('5', 'C.I r=CTN/IA/IB/NC/L1 x=CTN/IA/IB/NC/L1');
        Observer.Expect('6', 'C.AI r=CTN/IA/IB/NC/L1 x=CTN/IA/IB/NC/L1');
        Observer.Expect('7', 'E.I r=XRM2/IA/IB/NC/L1/ x=XRM2/IA/IB/NC/L1/');
        Observer.Expect('8', 'E.AI r=XRM2/IA/IB/NC/L1/ x=XRM2/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'E.BM r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('3', 'E.M r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('4', 'E.AM r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('5', 'S.AM Yes r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'S.AM No r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'E.D r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('3', 'E.AD r=XRM1/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'E.BR r=XRM9/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('3', 'E.R r=XRM9/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('4', 'E.AR r=XRM9/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('5', 'S.AR Yes r=XRM9/IA/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'S.AV r=XRM1/V1/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'S.AV r=XRM1/V1/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('3', 'S.BV r=XRM1/V2/IB/NC/L1/ x=XRM1/V1/IB/NC/L1/');
        Observer.Expect('4', 'S.AV r=XRM1/V2/IB/NC/L1/ x=XRM1/V1/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Expect('2', 'S.AV r=XRM1/V1/IB/NC/L1/ x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterInsertTrue_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'IA';
        R.Address := 'IB';
        R.Insert(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/IA/IB/NC/L1/V1 x=XRM1/IA/IB/NC/L1/');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/MA/OB/NC/L1/OE x=XRM2/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'S.BV r=XRM2/MA/OB/NC/L1 x=XRM2/MA/OB/NC/L1');
        Observer.Expect('3', 'S.AV r=XRM2/MA/OB/NC/L1 x=XRM2/MA/OB/NC/L1');
        Observer.Expect('4', 'C.BI r=CTN/MA/OB/NC/L1 x=CTN/MA/OB/NC/L1');
        Observer.Expect('5', 'C.I r=CTN/MA/OB/NC/L1 x=CTN/MA/OB/NC/L1');
        Observer.Expect('6', 'C.AI r=CTN/MA/OB/NC/L1 x=CTN/MA/OB/NC/L1');
        Observer.Expect('7', 'E.I r=XRM2/MA/OB/NC/L1/OE x=XRM2/MA/OB/NC/L1/OE');
        Observer.Expect('8', 'E.AI r=XRM2/MA/OB/NC/L1/OE x=XRM2/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'E.BM r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('3', 'E.M r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('4', 'E.AM r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('5', 'S.AM Yes r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'S.AM No r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'E.D r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('3', 'E.AD r=XRM1/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'E.BR r=XRM9/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('3', 'E.R r=XRM9/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('4', 'E.AR r=XRM9/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('5', 'S.AR Yes r=XRM9/MA/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L1/OE x=XRM1/V1/OB/NC/L1/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L1/OE x=XRM1/V1/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L1/OE x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterModifyTrue_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/MA/OB/NC/L1/V1 x=XRM1/MA/OB/NC/L1/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/PA/OB/NC/L0/OE x=XRM2/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.BV r=XRM2/PA/OB/NC/L0 x=XRM2/PA/OB/NC/L0');
        Observer.Expect('3', 'S.AV r=XRM2/PA/OB/NC/L0 x=XRM2/PA/OB/NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/PA/OB/NC/L0 x=CTN/PA/OB/NC/L0');
        Observer.Expect('5', 'C.I r=CTN/PA/OB/NC/L1 x=CTN/PA/OB/NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/PA/OB/NC/L1 x=CTN/PA/OB/NC/L0');
        Observer.Expect('7', 'E.I r=XRM2/PA/OB/NC/L1/OE x=XRM2/PA/OB/NC/L0/OE');
        Observer.Expect('8', 'E.AI r=XRM2/PA/OB/NC/L1/OE x=XRM2/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BM r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.M r=XRM1/PA/OB/NC/L1/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AM r=XRM1/PA/OB/NC/L1/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AM Yes r=XRM1/PA/OB/NC/L1/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AM No r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.D r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.AD r=XRM1/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BR r=XRM9/PA/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.R r=XRM9/PA/OB/NC/L1/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AR r=XRM9/PA/OB/NC/L1/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AR Yes r=XRM9/PA/OB/NC/L1/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterValidate_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Validate(Name, 'PA');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/PA/OB/NC/L0/V1 x=XRM1/PA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/SA/OB/NC/L0/OE x=XRM2/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.BV r=XRM2/SA/OB/NC/L0 x=XRM2/SA/OB/NC/L0');
        Observer.Expect('3', 'S.AV r=XRM2/SA/OB/NC/L0 x=XRM2/SA/OB/NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/SA/OB/NC/L0 x=CTN/SA/OB/NC/L0');
        Observer.Expect('5', 'C.I r=CTN/SA/OB/NC/L1 x=CTN/SA/OB/NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/SA/OB/NC/L1 x=CTN/SA/OB/NC/L0');
        Observer.Expect('7', 'E.I r=XRM2/SA/OB/NC/L1/OE x=XRM2/SA/OB/NC/L0/OE');
        Observer.Expect('8', 'E.AI r=XRM2/SA/OB/NC/L1/OE x=XRM2/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BM r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.M r=XRM1/SA/OB/NC/L1/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AM r=XRM1/SA/OB/NC/L1/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AM Yes r=XRM1/SA/OB/NC/L1/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AM No r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.D r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.AD r=XRM1/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BR r=XRM9/SA/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.R r=XRM9/SA/OB/NC/L1/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AR r=XRM9/SA/OB/NC/L1/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AR Yes r=XRM9/SA/OB/NC/L1/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_AfterAssign_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'SA';
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/SA/OB/NC/L0/V1 x=XRM1/SA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/OA/OB/NC/L0/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.BV r=XRM2/OA/OB/NC/L0 x=XRM2/OA/OB/NC/L0');
        Observer.Expect('3', 'S.AV r=XRM2/OA/OB/NC/L0 x=XRM2/OA/OB/NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/OA/OB/NC/L0 x=CTN/OA/OB/NC/L0');
        Observer.Expect('5', 'C.I r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('7', 'E.I r=XRM2/OA/OB/NC/L1/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Expect('8', 'E.AI r=XRM2/OA/OB/NC/L1/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BM r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.M r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AM r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AM Yes r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'E.BD r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.D r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.AD r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BR r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.R r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AR r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AR Yes r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Stale_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        O2.Get('XRM1');
        O2.Name := 'ZA';
        O2.Modify(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/OA/OB/NC/L0/V1 x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM2/OA/OB/NC/L0/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.BV r=XRM2/OA/OB/NC/L0 x=XRM2/OA/OB/NC/L0');
        Observer.Expect('3', 'S.AV r=XRM2/OA/OB/NC/L0 x=XRM2/OA/OB/NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/OA/OB/NC/L0 x=CTN/OA/OB/NC/L0');
        Observer.Expect('5', 'C.I r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('7', 'E.I r=XRM2/OA/OB/NC/L1/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Expect('8', 'E.AI r=XRM2/OA/OB/NC/L1/OE x=XRM2/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R."No." := 'XRM2';
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BM r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.M r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AM r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AM Yes r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Modify(false);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        // Error or no error after E.D depends on the other Customer extensions of the app (header); only E.BD and E.D are asserted.
        asserterror DeleteTrueThenStop(R);
        Observer.Observe('1', Log.Line(1));
        Observer.Observe('2', Log.Line(2));
        Log.Reset();
        Observer.Expect('1', 'E.BD r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.D r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    local procedure DeleteTrueThenStop(var R: Record Customer)
    begin
        R.Delete(true);
        Error('stop');
    end;

    [Test]
    procedure Cust_LoadFields_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Rename('XRM9');
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BR r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.R r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('4', 'E.AR r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('5', 'S.AR Yes r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_LoadFields_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.SetLoadFields(Name);
        R.Get('XRM1');
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/OA/OB/NC/L0/V1 x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.BV r=XRM1/OA/OB/NC/L0 x=XRM1/OA/OB/NC/L0');
        Observer.Expect('3', 'S.AV r=XRM1/OA/OB/NC/L0 x=XRM1/OA/OB/NC/L0');
        Observer.Expect('4', 'C.BI r=CTN/OA/OB/NC/L0 x=CTN/OA/OB/NC/L0');
        Observer.Expect('5', 'C.I r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('6', 'C.AI r=CTN/OA/OB/NC/L1 x=CTN/OA/OB/NC/L0');
        Observer.Expect('7', 'E.I r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('8', 'E.AI r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        asserterror R.Modify(true);
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'The Customer does not exist. Identification fields and values: No.=''XRM1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'S.BM Yes r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BM r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.M r=XRM1/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        asserterror R.Modify(false);
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'The Customer does not exist. Identification fields and values: No.=''XRM1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'S.BM No r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        asserterror R.Delete(true);
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'The Customer does not exist. Identification fields and values: No.=''XRM1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'E.BD r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.D r=XRM1/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        asserterror R.Delete(false);
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'The Customer does not exist. Identification fields and values: No.=''XRM1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        asserterror R.Rename('XRM9');
        Observer.ObserveError('err');
        Flush(Observer);
        Observer.Expect('err|text', 'The Customer does not exist. Identification fields and values: No.=''XRM1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'S.BR Yes r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'E.BR r=XRM9/OA/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'E.R r=XRM9/OA/OB/NC/L1/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/NC/L0/OE x=XRM1/V1/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_ValidateAThenB()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Address, 'V7');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/NC/L0/OE x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAllGet_ValidateExt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.DeleteAll(false);
        R."Address 2" := 'NC';
        Log.Reset();
        R.Validate("LT XRM E", 'V1');
        Flush(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('1', 'E.VE r=XRM1/OA/OB/NC/L0/V1 x=XRM1/OA/OB/NC/L0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Get_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Vendor;
        O: Record Vendor;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Get_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Vendor;
        O: Record Vendor;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/OC/L0 x=XRM1/V1/OB/OC/L0');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/OC/L0 x=XRM1/V1/OB/OC/L0');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_AfterModifyTrue_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Vendor;
        O: Record Vendor;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_AfterModifyTrue_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Vendor;
        O: Record Vendor;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/OC/L1 x=XRM1/V1/OB/OC/L1');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/OC/L1 x=XRM1/V1/OB/OC/L1');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Get_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Contact;
        O: Record Contact;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Get_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Contact;
        O: Record Contact;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L0 x=XRM1/OA/OB/OC/L0');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/OC/L0 x=XRM1/V1/OB/OC/L0');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/OC/L0 x=XRM1/V1/OB/OC/L0');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_AfterModifyTrue_ValidateA()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Contact;
        O: Record Contact;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        Log.Reset();
        R.Validate(Name, 'V1');
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_AfterModifyTrue_ValidateATwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Contact;
        O: Record Contact;
    begin
        Start();
        Seed(O);
        R.Get('XRM1');
        R.Name := 'MA';
        R.Modify(true);
        Log.Reset();
        R.Validate(Name, 'V1');
        R.Validate(Name, 'V2');
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Expect('2', 'S.AV r=XRM1/V1/OB/OC/L1 x=XRM1/MA/OB/OC/L1');
        Observer.Expect('3', 'S.BV r=XRM1/V2/OB/OC/L1 x=XRM1/V1/OB/OC/L1');
        Observer.Expect('4', 'S.AV r=XRM1/V2/OB/OC/L1 x=XRM1/V1/OB/OC/L1');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_HelperVarInModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetMutate('H.M.var');
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_SubscriberBeforeModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetMutate('S.BM');
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('4', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('5', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('6', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('7', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('8', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('9', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('10', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_HelperVarInValidate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        Log.SetMutate('H.VA.var');
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/OC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_SubscriberBeforeValidate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        Log.SetMutate('S.BV');
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BV r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('6', 'P.X r=K1/V1/1/OC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_SubscriberBeforeValidateTwice()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        Log.SetMutate('S.BV');
        R.Validate(FldA, 'V1');
        R.Validate(FldA, 'V2');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BV r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('3', 'H.VA.var r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('4', 'H.VA.val r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('5', 'S.AV r=K1/V1/1/OC/OE x=K1/OA/1/MUT/OE');
        Observer.Expect('6', 'S.BV r=K1/V2/1/OC/OE x=K1/V1/1/OC/OE');
        Observer.Expect('7', 'T.VA r=K1/V2/1/OC/OE x=K1/V1/1/MUT/OE');
        Observer.Expect('8', 'H.VA.var r=K1/V2/1/OC/OE x=K1/V1/1/MUT/OE');
        Observer.Expect('9', 'H.VA.val r=K1/V2/1/OC/OE x=K1/V1/1/MUT/OE');
        Observer.Expect('10', 'S.AV r=K1/V2/1/OC/OE x=K1/V1/1/MUT/OE');
        Observer.Expect('11', 'P.X r=K1/V2/1/OC/OE x=0//');
        Observer.Expect('12', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_DeleteAllEmpty_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        R.DeleteAll();
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        Log.Reset();
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BI r=K1/FA/0// x=K1/FA/0//');
        Observer.Expect('2', 'T.I r=K1/FA/0// x=K1/FA/0//');
        Observer.Expect('3', 'E.I r=K1/FA/0// x=K1/FA/0//');
        Observer.Expect('4', 'E.AI r=K1/FA/0// x=K1/FA/0//');
        Observer.Expect('5', 'P.X r=K1/FA/0// x=0//');
        Observer.Expect('6', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Test_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SL.Init();
        SL."Document Type" := SL."Document Type"::Order;
        SL."Document No." := 'XRM1';
        SL."Line No." := 10000;
        SL.Description := 'D1';
        Log.Reset();
        SL.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BI r=Order/XRM1/10000/ //D1/0/ x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('4', 'E.AI r=Order/XRM1/10000/ //D1/0/ x=Order/XRM1/10000/ //D1/0/');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Test_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SL.Init();
        SL."Document Type" := SL."Document Type"::Order;
        SL."Document No." := 'XRM1';
        SL."Line No." := 10000;
        SL.Description := 'D1';
        Log.Reset();
        SL.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Test_ValidatesThenInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SL.Init();
        SL.Validate("Document Type", SL."Document Type"::Order);
        SL.Validate("Document No.", 'XRM1');
        SL."Line No." := 10000;
        SL.Description := 'D1';
        Log.Reset();
        SL.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BI r=Order/XRM1/10000/ //D1/0/ x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('4', 'E.AI r=Order/XRM1/10000/ //D1/0/ x=Order/XRM1/10000/ //D1/0/');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Lib_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        Log.Reset();
        Lib.CreateSalesLine(SL);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BI r=Order/XRM1/20000/ //LIB/0/ x=Order/XRM1/20000/ //LIB/0/');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/20000/ //LIB/0/');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/20000/ //LIB/0/');
        Observer.Expect('4', 'E.AI r=Order/XRM1/20000/ //LIB/0/ x=Order/XRM1/20000/ //LIB/0/');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Run_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SL.Init();
        SL."Document Type" := SL."Document Type"::Order;
        SL."Document No." := 'XRM1';
        SL."Line No." := 10000;
        SL.Description := 'D1';
        Log.Reset();
        Codeunit.Run(Codeunit::"LT XRM SL Insert", SL);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BI r=Order/XRM1/10000/ //D1/0/ x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D1/0/');
        Observer.Expect('4', 'E.AI r=Order/XRM1/10000/ //D1/0/ x=Order/XRM1/10000/ //D1/0/');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Test_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedLine(SL);
        SL.Get(SL."Document Type"::Order, 'XRM1', 10000);
        SL.Description := 'D2';
        Log.Reset();
        SL.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BD r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('4', 'E.AD r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Test_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedLine(SL);
        SL.Get(SL."Document Type"::Order, 'XRM1', 10000);
        SL.Description := 'D2';
        Log.Reset();
        SL.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Lib_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedLine(SL);
        SL.Get(SL."Document Type"::Order, 'XRM1', 10000);
        SL.Description := 'D2';
        Log.Reset();
        Lib.DeleteSalesLine(SL);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BD r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('4', 'E.AD r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Run_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedLine(SL);
        SL.Get(SL."Document Type"::Order, 'XRM1', 10000);
        SL.Description := 'D2';
        Log.Reset();
        Codeunit.Run(Codeunit::"LT XRM SL Delete", SL);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BD r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('4', 'E.AD r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure SL_BaseApp_HeaderDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedLine(SL);
        SH.Get(SH."Document Type"::Order, 'XRM1');
        Log.Reset();
        SH.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BD r=Order/XRM1/10000/ //D1/0/OE x=Order/XRM1/10000/ //D1/0/OE');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D1/0/OE');
        Observer.Expect('3', 'E.P2 x=Order/XRM1/10000/ //D1/0/OE');
        Observer.Expect('4', 'E.AD r=Order/XRM1/10000/ //D1/0/OE x=Order/XRM1/10000/ //D1/0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure SL_Test_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        SL: Record "Sales Line";
        SH: Record "Sales Header";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedLine(SL);
        SL.Get(SL."Document Type"::Order, 'XRM1', 10000);
        SL.Description := 'D2';
        Log.Reset();
        SL.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'E.BM r=Order/XRM1/10000/ //D2/0/OE x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Expect('2', 'E.P1 No x=Order/XRM1/10000/ //D2/0/OE');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_TableProcInInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Init();
        R.K := 'K1';
        R.FldA := 'FA';
        R.K := 'K2';
        Log.Reset();
        Log.SetMutate('T.I.proc');
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'E.BI r=K2/FA/0// x=K2/FA/0//');
        Observer.Expect('2', 'T.I r=K2/FA/0// x=K2/FA/0//');
        Observer.Expect('3', 'P.AX r=K2/FA/0// x=K2/FA/0/PMUT/');
        Observer.Expect('4', 'E.I r=K2/FA/0// x=K2/FA/0/PMUT/');
        Observer.Expect('5', 'E.AI r=K2/FA/0// x=K2/FA/0/PMUT/');
        Observer.Expect('6', 'P.X r=K2/FA/0// x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_TableProcInModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetMutate('T.M.proc');
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BM Yes r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'E.BM r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'T.M r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('4', 'P.AX r=K1/OA/1/NC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('5', 'H.M.var r=K1/OA/1/NC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('6', 'H.M.val r=K1/OA/1/NC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('7', 'E.M r=K1/OA/1/NC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('8', 'E.AM r=K1/OA/1/NC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('9', 'S.AM Yes r=K1/OA/1/NC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('10', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('11', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_TableProcInDelete()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        Log.SetMutate('T.D.proc');
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'E.BD r=K1/OA/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'T.D r=K1/OA/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('3', 'P.AX r=K1/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('4', 'E.D r=K1/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('5', 'E.AD r=K1/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('6', 'P.X r=K1/OA/1/OC/OE x=0//');
        Observer.Expect('7', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_TableProcInRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        Log.SetMutate('T.R.proc');
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'E.BR r=K9/OA/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('3', 'T.R r=K9/OA/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('4', 'P.AX r=K9/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('5', 'E.R r=K9/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('6', 'E.AR r=K9/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('7', 'S.AR Yes r=K9/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('8', 'P.X r=K9/OA/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('9', 'P.XK K1|OA|1|PMUT');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_TableProcInValidate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        Log.Reset();
        Log.SetMutate('T.VA.proc');
        R.Validate(FldA, 'V1');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BV r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('2', 'T.VA r=K1/V1/1/OC/OE x=K1/OA/1/OC/OE');
        Observer.Expect('3', 'P.AX r=K1/V1/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('4', 'H.VA.var r=K1/V1/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('5', 'H.VA.val r=K1/V1/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('6', 'S.AV r=K1/V1/1/OC/OE x=K1/OA/1/PMUT/OE');
        Observer.Expect('7', 'P.X r=K1/V1/1/OC/OE x=0//');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Row_Mutate_TableProcInModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRM Row";
        O: Record "LT XRM Row";
        O2: Record "LT XRM Row";
    begin
        Start();
        Seed(O);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetMutate('T.M.proc');
        R.Modify(false);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('2', 'S.AM No r=K1/OA/1/NC/OE x=K1/OA/1/NC/OE');
        Observer.Expect('3', 'P.X r=K1/OA/1/NC/OE x=0//');
        Observer.Expect('4', 'P.XK ||0|');
        Observer.Verify();
    end;

    [Test]
    procedure BaseApp_CustInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'XRM Base';
        Log.Reset();
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'E.BI r=XRM1/XRM Base///L0/ x=XRM1/XRM Base///L0/');
        Observer.Expect('2', 'S.BV r=XRM1/XRM Base///L0 x=XRM1/XRM Base///L0');
        Observer.Expect('3', 'S.AV r=XRM1/XRM Base///L0 x=XRM1/XRM Base///L0');
        Observer.Expect('4', 'C.BI r=CTN/XRM Base///L0 x=CTN/XRM Base///L0');
        Observer.Expect('5', 'C.I r=CTN/XRM Base///L1 x=CTN/XRM Base///L0');
        Observer.Expect('6', 'C.AI r=CTN/XRM Base///L1 x=CTN/XRM Base///L0');
        Observer.Expect('7', 'E.I r=XRM1/XRM Base///L1/ x=XRM1/XRM Base///L0/');
        Observer.Expect('8', 'E.AI r=XRM1/XRM Base///L1/ x=XRM1/XRM Base///L0/');
        Observer.Verify();
    end;

    [Test]
    procedure BaseApp_CustInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'XRM Base';
        Log.Reset();
        R.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure BaseApp_CustModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Customer;
        O: Record Customer;
        O2: Record Customer;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'XRM Base';
        R.Insert(true);
        R.Name := 'XRM Base2';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BM Yes r=XRM1/XRM Base2///L1/ x=XRM1/XRM Base2///L1/');
        Observer.Expect('2', 'E.BM r=XRM1/XRM Base2///L1/ x=XRM1/XRM Base2///L1/');
        Observer.Expect('3', 'E.M r=XRM1/XRM Base2///L1/ x=XRM1/XRM Base2///L1/');
        Observer.Expect('4', 'E.AM r=XRM1/XRM Base2///L1/ x=XRM1/XRM Base2///L1/');
        Observer.Expect('5', 'S.AM Yes r=XRM1/XRM Base2///L1/ x=XRM1/XRM Base2///L1/');
        Observer.Verify();
    end;

    [Test]
    procedure BaseApp_VendInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Vendor;
        O: Record Vendor;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'XRM Base';
        Log.Reset();
        R.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BV r=XRM1/XRM Base///L0 x=XRM1/XRM Base///L0');
        Observer.Expect('2', 'S.AV r=XRM1/XRM Base///L0 x=XRM1/XRM Base///L0');
        Observer.Expect('3', 'C.BI r=CTN/XRM Base///L0 x=CTN/XRM Base///L0');
        Observer.Expect('4', 'C.I r=CTN/XRM Base///L1 x=CTN/XRM Base///L0');
        Observer.Expect('5', 'C.AI r=CTN/XRM Base///L1 x=CTN/XRM Base///L0');
        Observer.Verify();
    end;

    [Test]
    procedure BaseApp_VendModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record Vendor;
        O: Record Vendor;
    begin
        Start();
        R.Init();
        R."No." := 'XRM1';
        R.Name := 'XRM Base';
        R.Insert(true);
        R.Name := 'XRM Base2';
        Log.Reset();
        R.Modify(true);
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BM Yes r=XRM1/XRM Base2///L1 x=XRM1/XRM Base2///L1');
        Observer.Expect('2', 'S.AM Yes r=XRM1/XRM Base2///L1 x=XRM1/XRM Base2///L1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Fresh_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MOne.Init();
        MOne.K := 'K2';
        MOne.FldA := 'FA';
        Log.Reset();
        MOne.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('3', 'X1.P x=K2/FA');
        Observer.Expect('4', 'X1.AI r=K2/FA x=K2/FA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Fresh_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MOne.Init();
        MOne.K := 'K2';
        MOne.FldA := 'FA';
        Log.Reset();
        MOne.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Get_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedOne(MOne);
        MOne.Get('K1');
        MOne.FldA := 'NA';
        Log.Reset();
        MOne.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('3', 'X1.P x=K1/NA');
        Observer.Expect('4', 'X1.AD r=K1/NA x=K1/NA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Get_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedOne(MOne);
        MOne.Get('K1');
        MOne.FldA := 'NA';
        Log.Reset();
        MOne.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Lib_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        Log.Reset();
        Lib.CreateOne(MOne);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'X1.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('2', 'T.I r=K2/LIB x=K2/LIB');
        Observer.Expect('3', 'X1.P x=K2/LIB');
        Observer.Expect('4', 'X1.AI r=K2/LIB x=K2/LIB');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Lib_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedOne(MOne);
        MOne.Get('K1');
        MOne.FldA := 'NA';
        Log.Reset();
        Lib.DeleteOne(MOne);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('3', 'X1.P x=K1/NA');
        Observer.Expect('4', 'X1.AD r=K1/NA x=K1/NA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Mutate1_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MOne.Init();
        MOne.K := 'K2';
        MOne.FldA := 'FA';
        Log.Reset();
        Log.SetMutate('X1');
        MOne.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('3', 'X1.P x=K2/MUT1');
        Observer.Expect('4', 'X1.AI r=K2/FA x=K2/MUT1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext1_Mutate1_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MOne: Record "LT XRM One";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedOne(MOne);
        MOne.Get('K1');
        MOne.FldA := 'NA';
        Log.Reset();
        Log.SetMutate('X1');
        MOne.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('3', 'X1.P x=K1/MUT1');
        Observer.Expect('4', 'X1.AD r=K1/NA x=K1/MUT1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Fresh_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MTwo.Init();
        MTwo.K := 'K2';
        MTwo.FldA := 'FA';
        Log.Reset();
        MTwo.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'X2.BI r=K2/FA x=K2/FA');
        Observer.Expect('3', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('4', 'X1.P x=K2/FA');
        Observer.Expect('5', 'X2.P x=K2/FA');
        Observer.Expect('6', 'X1.AI r=K2/FA x=K2/FA');
        Observer.Expect('7', 'X2.AI r=K2/FA x=K2/FA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Fresh_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MTwo.Init();
        MTwo.K := 'K2';
        MTwo.FldA := 'FA';
        Log.Reset();
        MTwo.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Get_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedTwo(MTwo);
        MTwo.Get('K1');
        MTwo.FldA := 'NA';
        Log.Reset();
        MTwo.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'X2.BD r=K1/NA x=K1/NA');
        Observer.Expect('3', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('4', 'X1.P x=K1/NA');
        Observer.Expect('5', 'X2.P x=K1/NA');
        Observer.Expect('6', 'X1.AD r=K1/NA x=K1/NA');
        Observer.Expect('7', 'X2.AD r=K1/NA x=K1/NA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Get_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedTwo(MTwo);
        MTwo.Get('K1');
        MTwo.FldA := 'NA';
        Log.Reset();
        MTwo.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Lib_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        Log.Reset();
        Lib.CreateTwo(MTwo);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'X1.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('2', 'X2.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('3', 'T.I r=K2/LIB x=K2/LIB');
        Observer.Expect('4', 'X1.P x=K2/LIB');
        Observer.Expect('5', 'X2.P x=K2/LIB');
        Observer.Expect('6', 'X1.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('7', 'X2.AI r=K2/LIB x=K2/LIB');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Lib_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedTwo(MTwo);
        MTwo.Get('K1');
        MTwo.FldA := 'NA';
        Log.Reset();
        Lib.DeleteTwo(MTwo);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'X2.BD r=K1/NA x=K1/NA');
        Observer.Expect('3', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('4', 'X1.P x=K1/NA');
        Observer.Expect('5', 'X2.P x=K1/NA');
        Observer.Expect('6', 'X1.AD r=K1/NA x=K1/NA');
        Observer.Expect('7', 'X2.AD r=K1/NA x=K1/NA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Mutate1_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MTwo.Init();
        MTwo.K := 'K2';
        MTwo.FldA := 'FA';
        Log.Reset();
        Log.SetMutate('X1');
        MTwo.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'X2.BI r=K2/FA x=K2/FA');
        Observer.Expect('3', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('4', 'X1.P x=K2/MUT1');
        Observer.Expect('5', 'X2.P x=K2/MUT1');
        Observer.Expect('6', 'X1.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('7', 'X2.AI r=K2/FA x=K2/MUT1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext2_Mutate1_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MTwo: Record "LT XRM Two";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedTwo(MTwo);
        MTwo.Get('K1');
        MTwo.FldA := 'NA';
        Log.Reset();
        Log.SetMutate('X1');
        MTwo.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'X2.BD r=K1/NA x=K1/NA');
        Observer.Expect('3', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('4', 'X1.P x=K1/MUT1');
        Observer.Expect('5', 'X2.P x=K1/MUT1');
        Observer.Expect('6', 'X1.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('7', 'X2.AD r=K1/NA x=K1/MUT1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Fresh_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MMany.Init();
        MMany.K := 'K2';
        MMany.FldA := 'FA';
        Log.Reset();
        MMany.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'X2.BI r=K2/FA x=K2/FA');
        Observer.Expect('3', 'X3.BI r=K2/FA x=K2/FA');
        Observer.Expect('4', 'X4.BI r=K2/FA x=K2/FA');
        Observer.Expect('5', 'X5.BI r=K2/FA x=K2/FA');
        Observer.Expect('6', 'X6.BI r=K2/FA x=K2/FA');
        Observer.Expect('7', 'X7.BI r=K2/FA x=K2/FA');
        Observer.Expect('8', 'X8.BI r=K2/FA x=K2/FA');
        Observer.Expect('9', 'X9.BI r=K2/FA x=K2/FA');
        Observer.Expect('10', 'X10.BI r=K2/FA x=K2/FA');
        Observer.Expect('11', 'X11.BI r=K2/FA x=K2/FA');
        Observer.Expect('12', 'X12.BI r=K2/FA x=K2/FA');
        Observer.Expect('13', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('14', 'X1.P x=K2/FA');
        Observer.Expect('15', 'X2.P x=K2/FA');
        Observer.Expect('16', 'X3.P x=K2/FA');
        Observer.Expect('17', 'X4.P x=K2/FA');
        Observer.Expect('18', 'X5.P x=K2/FA');
        Observer.Expect('19', 'X6.P x=K2/FA');
        Observer.Expect('20', 'X7.P x=K2/FA');
        Observer.Expect('21', 'X8.P x=K2/FA');
        Observer.Expect('22', 'X9.P x=K2/FA');
        Observer.Expect('23', 'X10.P x=K2/FA');
        Observer.Expect('24', 'X11.P x=K2/FA');
        Observer.Expect('25', 'X12.P x=K2/FA');
        Observer.Expect('26', 'X1.AI r=K2/FA x=K2/FA');
        Observer.Expect('27', 'X2.AI r=K2/FA x=K2/FA');
        Observer.Expect('28', 'X3.AI r=K2/FA x=K2/FA');
        Observer.Expect('29', 'X4.AI r=K2/FA x=K2/FA');
        Observer.Expect('30', 'X5.AI r=K2/FA x=K2/FA');
        Observer.Expect('31', 'X6.AI r=K2/FA x=K2/FA');
        Observer.Expect('32', 'X7.AI r=K2/FA x=K2/FA');
        Observer.Expect('33', 'X8.AI r=K2/FA x=K2/FA');
        Observer.Expect('34', 'X9.AI r=K2/FA x=K2/FA');
        Observer.Expect('35', 'X10.AI r=K2/FA x=K2/FA');
        Observer.Expect('36', 'X11.AI r=K2/FA x=K2/FA');
        Observer.Expect('37', 'X12.AI r=K2/FA x=K2/FA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Fresh_InsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MMany.Init();
        MMany.K := 'K2';
        MMany.FldA := 'FA';
        Log.Reset();
        MMany.Insert(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Get_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedMany(MMany);
        MMany.Get('K1');
        MMany.FldA := 'NA';
        Log.Reset();
        MMany.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'X2.BD r=K1/NA x=K1/NA');
        Observer.Expect('3', 'X3.BD r=K1/NA x=K1/NA');
        Observer.Expect('4', 'X4.BD r=K1/NA x=K1/NA');
        Observer.Expect('5', 'X5.BD r=K1/NA x=K1/NA');
        Observer.Expect('6', 'X6.BD r=K1/NA x=K1/NA');
        Observer.Expect('7', 'X7.BD r=K1/NA x=K1/NA');
        Observer.Expect('8', 'X8.BD r=K1/NA x=K1/NA');
        Observer.Expect('9', 'X9.BD r=K1/NA x=K1/NA');
        Observer.Expect('10', 'X10.BD r=K1/NA x=K1/NA');
        Observer.Expect('11', 'X11.BD r=K1/NA x=K1/NA');
        Observer.Expect('12', 'X12.BD r=K1/NA x=K1/NA');
        Observer.Expect('13', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('14', 'X1.P x=K1/NA');
        Observer.Expect('15', 'X2.P x=K1/NA');
        Observer.Expect('16', 'X3.P x=K1/NA');
        Observer.Expect('17', 'X4.P x=K1/NA');
        Observer.Expect('18', 'X5.P x=K1/NA');
        Observer.Expect('19', 'X6.P x=K1/NA');
        Observer.Expect('20', 'X7.P x=K1/NA');
        Observer.Expect('21', 'X8.P x=K1/NA');
        Observer.Expect('22', 'X9.P x=K1/NA');
        Observer.Expect('23', 'X10.P x=K1/NA');
        Observer.Expect('24', 'X11.P x=K1/NA');
        Observer.Expect('25', 'X12.P x=K1/NA');
        Observer.Expect('26', 'X1.AD r=K1/NA x=K1/NA');
        Observer.Expect('27', 'X2.AD r=K1/NA x=K1/NA');
        Observer.Expect('28', 'X3.AD r=K1/NA x=K1/NA');
        Observer.Expect('29', 'X4.AD r=K1/NA x=K1/NA');
        Observer.Expect('30', 'X5.AD r=K1/NA x=K1/NA');
        Observer.Expect('31', 'X6.AD r=K1/NA x=K1/NA');
        Observer.Expect('32', 'X7.AD r=K1/NA x=K1/NA');
        Observer.Expect('33', 'X8.AD r=K1/NA x=K1/NA');
        Observer.Expect('34', 'X9.AD r=K1/NA x=K1/NA');
        Observer.Expect('35', 'X10.AD r=K1/NA x=K1/NA');
        Observer.Expect('36', 'X11.AD r=K1/NA x=K1/NA');
        Observer.Expect('37', 'X12.AD r=K1/NA x=K1/NA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Get_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedMany(MMany);
        MMany.Get('K1');
        MMany.FldA := 'NA';
        Log.Reset();
        MMany.Delete(false);
        Flush(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Lib_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        Log.Reset();
        Lib.CreateMany(MMany);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('2', 'X2.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('3', 'X3.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('4', 'X4.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('5', 'X5.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('6', 'X6.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('7', 'X7.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('8', 'X8.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('9', 'X9.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('10', 'X10.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('11', 'X11.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('12', 'X12.BI r=K2/LIB x=K2/LIB');
        Observer.Expect('13', 'T.I r=K2/LIB x=K2/LIB');
        Observer.Expect('14', 'X1.P x=K2/LIB');
        Observer.Expect('15', 'X2.P x=K2/LIB');
        Observer.Expect('16', 'X3.P x=K2/LIB');
        Observer.Expect('17', 'X4.P x=K2/LIB');
        Observer.Expect('18', 'X5.P x=K2/LIB');
        Observer.Expect('19', 'X6.P x=K2/LIB');
        Observer.Expect('20', 'X7.P x=K2/LIB');
        Observer.Expect('21', 'X8.P x=K2/LIB');
        Observer.Expect('22', 'X9.P x=K2/LIB');
        Observer.Expect('23', 'X10.P x=K2/LIB');
        Observer.Expect('24', 'X11.P x=K2/LIB');
        Observer.Expect('25', 'X12.P x=K2/LIB');
        Observer.Expect('26', 'X1.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('27', 'X2.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('28', 'X3.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('29', 'X4.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('30', 'X5.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('31', 'X6.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('32', 'X7.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('33', 'X8.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('34', 'X9.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('35', 'X10.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('36', 'X11.AI r=K2/LIB x=K2/LIB');
        Observer.Expect('37', 'X12.AI r=K2/LIB x=K2/LIB');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Lib_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedMany(MMany);
        MMany.Get('K1');
        MMany.FldA := 'NA';
        Log.Reset();
        Lib.DeleteMany(MMany);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'X2.BD r=K1/NA x=K1/NA');
        Observer.Expect('3', 'X3.BD r=K1/NA x=K1/NA');
        Observer.Expect('4', 'X4.BD r=K1/NA x=K1/NA');
        Observer.Expect('5', 'X5.BD r=K1/NA x=K1/NA');
        Observer.Expect('6', 'X6.BD r=K1/NA x=K1/NA');
        Observer.Expect('7', 'X7.BD r=K1/NA x=K1/NA');
        Observer.Expect('8', 'X8.BD r=K1/NA x=K1/NA');
        Observer.Expect('9', 'X9.BD r=K1/NA x=K1/NA');
        Observer.Expect('10', 'X10.BD r=K1/NA x=K1/NA');
        Observer.Expect('11', 'X11.BD r=K1/NA x=K1/NA');
        Observer.Expect('12', 'X12.BD r=K1/NA x=K1/NA');
        Observer.Expect('13', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('14', 'X1.P x=K1/NA');
        Observer.Expect('15', 'X2.P x=K1/NA');
        Observer.Expect('16', 'X3.P x=K1/NA');
        Observer.Expect('17', 'X4.P x=K1/NA');
        Observer.Expect('18', 'X5.P x=K1/NA');
        Observer.Expect('19', 'X6.P x=K1/NA');
        Observer.Expect('20', 'X7.P x=K1/NA');
        Observer.Expect('21', 'X8.P x=K1/NA');
        Observer.Expect('22', 'X9.P x=K1/NA');
        Observer.Expect('23', 'X10.P x=K1/NA');
        Observer.Expect('24', 'X11.P x=K1/NA');
        Observer.Expect('25', 'X12.P x=K1/NA');
        Observer.Expect('26', 'X1.AD r=K1/NA x=K1/NA');
        Observer.Expect('27', 'X2.AD r=K1/NA x=K1/NA');
        Observer.Expect('28', 'X3.AD r=K1/NA x=K1/NA');
        Observer.Expect('29', 'X4.AD r=K1/NA x=K1/NA');
        Observer.Expect('30', 'X5.AD r=K1/NA x=K1/NA');
        Observer.Expect('31', 'X6.AD r=K1/NA x=K1/NA');
        Observer.Expect('32', 'X7.AD r=K1/NA x=K1/NA');
        Observer.Expect('33', 'X8.AD r=K1/NA x=K1/NA');
        Observer.Expect('34', 'X9.AD r=K1/NA x=K1/NA');
        Observer.Expect('35', 'X10.AD r=K1/NA x=K1/NA');
        Observer.Expect('36', 'X11.AD r=K1/NA x=K1/NA');
        Observer.Expect('37', 'X12.AD r=K1/NA x=K1/NA');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Mutate1_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MMany.Init();
        MMany.K := 'K2';
        MMany.FldA := 'FA';
        Log.Reset();
        Log.SetMutate('X1');
        MMany.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'X2.BI r=K2/FA x=K2/FA');
        Observer.Expect('3', 'X3.BI r=K2/FA x=K2/FA');
        Observer.Expect('4', 'X4.BI r=K2/FA x=K2/FA');
        Observer.Expect('5', 'X5.BI r=K2/FA x=K2/FA');
        Observer.Expect('6', 'X6.BI r=K2/FA x=K2/FA');
        Observer.Expect('7', 'X7.BI r=K2/FA x=K2/FA');
        Observer.Expect('8', 'X8.BI r=K2/FA x=K2/FA');
        Observer.Expect('9', 'X9.BI r=K2/FA x=K2/FA');
        Observer.Expect('10', 'X10.BI r=K2/FA x=K2/FA');
        Observer.Expect('11', 'X11.BI r=K2/FA x=K2/FA');
        Observer.Expect('12', 'X12.BI r=K2/FA x=K2/FA');
        Observer.Expect('13', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('14', 'X1.P x=K2/MUT1');
        Observer.Expect('15', 'X2.P x=K2/MUT1');
        Observer.Expect('16', 'X3.P x=K2/MUT1');
        Observer.Expect('17', 'X4.P x=K2/MUT1');
        Observer.Expect('18', 'X5.P x=K2/MUT1');
        Observer.Expect('19', 'X6.P x=K2/MUT1');
        Observer.Expect('20', 'X7.P x=K2/MUT1');
        Observer.Expect('21', 'X8.P x=K2/MUT1');
        Observer.Expect('22', 'X9.P x=K2/MUT1');
        Observer.Expect('23', 'X10.P x=K2/MUT1');
        Observer.Expect('24', 'X11.P x=K2/MUT1');
        Observer.Expect('25', 'X12.P x=K2/MUT1');
        Observer.Expect('26', 'X1.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('27', 'X2.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('28', 'X3.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('29', 'X4.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('30', 'X5.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('31', 'X6.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('32', 'X7.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('33', 'X8.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('34', 'X9.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('35', 'X10.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('36', 'X11.AI r=K2/FA x=K2/MUT1');
        Observer.Expect('37', 'X12.AI r=K2/FA x=K2/MUT1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Mutate1_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        SeedMany(MMany);
        MMany.Get('K1');
        MMany.FldA := 'NA';
        Log.Reset();
        Log.SetMutate('X1');
        MMany.Delete(true);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BD r=K1/NA x=K1/NA');
        Observer.Expect('2', 'X2.BD r=K1/NA x=K1/NA');
        Observer.Expect('3', 'X3.BD r=K1/NA x=K1/NA');
        Observer.Expect('4', 'X4.BD r=K1/NA x=K1/NA');
        Observer.Expect('5', 'X5.BD r=K1/NA x=K1/NA');
        Observer.Expect('6', 'X6.BD r=K1/NA x=K1/NA');
        Observer.Expect('7', 'X7.BD r=K1/NA x=K1/NA');
        Observer.Expect('8', 'X8.BD r=K1/NA x=K1/NA');
        Observer.Expect('9', 'X9.BD r=K1/NA x=K1/NA');
        Observer.Expect('10', 'X10.BD r=K1/NA x=K1/NA');
        Observer.Expect('11', 'X11.BD r=K1/NA x=K1/NA');
        Observer.Expect('12', 'X12.BD r=K1/NA x=K1/NA');
        Observer.Expect('13', 'T.D r=K1/NA x=K1/NA');
        Observer.Expect('14', 'X1.P x=K1/MUT1');
        Observer.Expect('15', 'X2.P x=K1/MUT1');
        Observer.Expect('16', 'X3.P x=K1/MUT1');
        Observer.Expect('17', 'X4.P x=K1/MUT1');
        Observer.Expect('18', 'X5.P x=K1/MUT1');
        Observer.Expect('19', 'X6.P x=K1/MUT1');
        Observer.Expect('20', 'X7.P x=K1/MUT1');
        Observer.Expect('21', 'X8.P x=K1/MUT1');
        Observer.Expect('22', 'X9.P x=K1/MUT1');
        Observer.Expect('23', 'X10.P x=K1/MUT1');
        Observer.Expect('24', 'X11.P x=K1/MUT1');
        Observer.Expect('25', 'X12.P x=K1/MUT1');
        Observer.Expect('26', 'X1.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('27', 'X2.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('28', 'X3.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('29', 'X4.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('30', 'X5.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('31', 'X6.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('32', 'X7.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('33', 'X8.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('34', 'X9.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('35', 'X10.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('36', 'X11.AD r=K1/NA x=K1/MUT1');
        Observer.Expect('37', 'X12.AD r=K1/NA x=K1/MUT1');
        Observer.Verify();
    end;

    [Test]
    procedure Ext12_Mutate7_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        MMany: Record "LT XRM Many";
        Lib: Codeunit "LT XRM Lib";
    begin
        Start();
        MMany.Init();
        MMany.K := 'K2';
        MMany.FldA := 'FA';
        Log.Reset();
        Log.SetMutate('X7');
        MMany.Insert(true);
        Flush(Observer);
        Observer.Expect('lines', '37');
        Observer.Expect('1', 'X1.BI r=K2/FA x=K2/FA');
        Observer.Expect('2', 'X2.BI r=K2/FA x=K2/FA');
        Observer.Expect('3', 'X3.BI r=K2/FA x=K2/FA');
        Observer.Expect('4', 'X4.BI r=K2/FA x=K2/FA');
        Observer.Expect('5', 'X5.BI r=K2/FA x=K2/FA');
        Observer.Expect('6', 'X6.BI r=K2/FA x=K2/FA');
        Observer.Expect('7', 'X7.BI r=K2/FA x=K2/FA');
        Observer.Expect('8', 'X8.BI r=K2/FA x=K2/FA');
        Observer.Expect('9', 'X9.BI r=K2/FA x=K2/FA');
        Observer.Expect('10', 'X10.BI r=K2/FA x=K2/FA');
        Observer.Expect('11', 'X11.BI r=K2/FA x=K2/FA');
        Observer.Expect('12', 'X12.BI r=K2/FA x=K2/FA');
        Observer.Expect('13', 'T.I r=K2/FA x=K2/FA');
        Observer.Expect('14', 'X1.P x=K2/FA');
        Observer.Expect('15', 'X2.P x=K2/FA');
        Observer.Expect('16', 'X3.P x=K2/FA');
        Observer.Expect('17', 'X4.P x=K2/FA');
        Observer.Expect('18', 'X5.P x=K2/FA');
        Observer.Expect('19', 'X6.P x=K2/FA');
        Observer.Expect('20', 'X7.P x=K2/MUT7');
        Observer.Expect('21', 'X8.P x=K2/MUT7');
        Observer.Expect('22', 'X9.P x=K2/MUT7');
        Observer.Expect('23', 'X10.P x=K2/MUT7');
        Observer.Expect('24', 'X11.P x=K2/MUT7');
        Observer.Expect('25', 'X12.P x=K2/MUT7');
        Observer.Expect('26', 'X1.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('27', 'X2.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('28', 'X3.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('29', 'X4.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('30', 'X5.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('31', 'X6.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('32', 'X7.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('33', 'X8.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('34', 'X9.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('35', 'X10.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('36', 'X11.AI r=K2/FA x=K2/MUT7');
        Observer.Expect('37', 'X12.AI r=K2/FA x=K2/MUT7');
        Observer.Verify();
    end;
}
