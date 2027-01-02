// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A (WxcXaObjects.al): the log "XA WXC Log" (54300), the codeunits "XA WXC SL Reader"
//   (54301) and "XA WXC Cust Reg" (54303), the table extensions "XA WXC SL Ext" on Sales Line (54302) and "XA WXC Cust Ext" on
//   Customer (54304); the subscriber "LT WXC Cust Subscriber" (54310, XRecChainsObjects.al); Base Application tables Sales Header,
//   Sales Line and Customer (rows with numbers XWC.. only, written inside the tests and deleted with DeleteAll(false) at their start)
// Probe (al-runner issue 6924): what xRec holds at the end of two call chains found in a partner test suite.
//   Chain A: Insert(true), Modify(true) or Delete(true) of a Sales Line. The OnInsert, OnModify or OnDelete trigger of a table extension
//   in XApp A calls HandleSalesLineWxc(xRec, Quantity <> 0), a procedure of the same extension with the parameter var xSalesLine, and
//   then a second extension procedure SecondSalesLineWxc(xRec). In mode cu HandleSalesLineWxc passes xSalesLine by value to a codeunit
//   procedure that reads its fields, Type first; in mode var it reads the var parameter itself; in mode cuchg the codeunit changes its
//   copy and HandleSalesLineWxc reads the var parameter after the call; in mode varchg HandleSalesLineWxc assigns two fields of the var
//   parameter before it calls the codeunit. In the last two modes the trigger reads xRec and Rec again at the end.
//   Chain B: Validate("VAT Registration No.") on a Customer raises OnBeforeVATRegistrationValidation (Customer table, from its procedure
//   VATRegistrationValidation). The subscriber takes var Customer and calls the extension procedure ValidateRegistrationNoWxc() without
//   parameters, which calls a codeunit procedure with (Rec, xRec), both var; the codeunit compares the VAT numbers first, then reads
//   the other fields. Record states before the Validate: fresh Get, Modify(true), Modify(false), Insert(true), Insert(false), not in
//   the database, a field assigned after Get, a second Validate. Neighbors: the extension procedure first reads Rec and xRec itself
//   (mode bx); the subscriber calls the procedure on a copy of its parameter (bcopy); the test calls the procedure directly after Get
//   and after a Validate.
//   Log lines: I/M/D r= (Rec in the trigger), C x= (codeunit), P x= (var parameter), Q x= (second procedure), T2 (trigger at the end),
//   C2 (the codeunit's copy after its change). Sales Line fields: Type|Document No./Line No.|No.|Quantity|Description 2. Customer
//   fields: No.|Name|VAT Registration No.|whether Last Date Modified is empty. Each test asserts the number of log lines, so it fails
//   when its chain did not run.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values in a standalone app with all objects in one app; the corpus app set gave the
//   same values; the extension and its codeunits are in XApp A, the subscriber and the tests in this app):
//   - Chain A: in OnInsert xRec is the record as the caller passed it to Insert(true); in OnModify it is the record as passed to
//     Modify(true) (the new values, not the stored row), also after a Validate on the caller's record; in OnDelete it is the row as
//     Get read it. The codeunit, the var parameter and the second procedure read the same values. Quantity 0 gives Flag = No.
//   - A change of the by-value copy in the codeunit stays in the copy: the var parameter, the second procedure and xRec in the trigger
//     keep the old values. An assignment to the var parameter changes xRec itself: the codeunit, the second procedure and the trigger
//     read the assigned values; Rec does not change.
//   - Chain B: in the codeunit xRec is the record before the Validate (the old VAT number, every other field as in Rec), whatever the
//     record state before (Get, Modify(true) or (false), Insert(true) or (false), not inserted, a field assigned after Get); after a
//     second Validate it holds the value of the first. The extension procedure reads the same xRec itself.
//   - xRec is empty (every field blank) in the extension procedure when the subscriber calls it on a copy of its parameter, and when
//     the test calls it directly, after Get and after a Validate.
// Not measured: the OnBefore and OnAfter insert, modify and delete triggers of the extension, and Rename; the extension and the codeunit
//   in different apps (both are in XApp A); a subscriber in XApp A; other Customer fields whose OnValidate raises the event (Country/
//   Region Code); the base VAT validation with IsHandled false; Sales Lines of type Item (reservation code runs); TryFunction and
//   Codeunit.Run callers; a by-value parameter in the extension procedure of chain A.
// BC versions: 27, 28, 29

codeunit 54320 "LT WXC Chain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA WXC Log";

    local procedure StartA()
    var
        SH: Record "Sales Header";
        SL: Record "Sales Line";
    begin
        Log.Reset();
        SL.SetFilter("Document No.", 'XWC*');
        SL.DeleteAll(false);
        SH.SetFilter("No.", 'XWC*');
        SH.DeleteAll(false);
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XWC100';
        SH.Insert(false);
    end;

    local procedure NewLine(var SL: Record "Sales Line"; Qty: Decimal; Desc: Text[50])
    begin
        SL.Init();
        SL."Document Type" := SL."Document Type"::Order;
        SL."Document No." := 'XWC100';
        SL."Line No." := 10000;
        SL.Type := SL.Type::"G/L Account";
        SL."No." := 'XWCGL';
        SL.Quantity := Qty;
        SL."Description 2" := Desc;
    end;

    local procedure SeedLine(var SL: Record "Sales Line")
    begin
        NewLine(SL, 5, 'OLD');
        SL.Insert(false);
        Clear(SL);
        SL.Get(SL."Document Type"::Order, 'XWC100', 10000);
    end;

    local procedure StartB()
    var
        C: Record Customer;
    begin
        Log.Reset();
        C.SetFilter("No.", 'XWC*');
        C.DeleteAll(false);
    end;

    local procedure SeedCust(var C: Record Customer)
    begin
        C.Init();
        C."No." := 'XWC1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWC1');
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
    procedure A_Insert_Codeunit()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        Log.SetMode('cu');
        SL.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Insert_Codeunit_QtyZero()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 0, 'CALLER');
        Log.SetMode('cu');
        SL.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWC100/10000|XWCGL|0|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|0|CALLER flag=No');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|0|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_Codeunit()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL."Description 2" := 'NEW';
        SL.Quantity := 7;
        Log.SetMode('cu');
        SL.Modify(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_AfterValidate_Codeunit()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Validate("Description 2", 'NEW');
        SL.Quantity := 7;
        Log.SetMode('cu');
        SL.Modify(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Delete_Codeunit()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        Log.SetMode('cu');
        SL.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_Insert_VarOnly()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        Log.SetMode('var');
        SL.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Expect('l2', 'P x=G/L Account|XWC100/10000|XWCGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_VarOnly()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL."Description 2" := 'NEW';
        SL.Quantity := 7;
        Log.SetMode('var');
        SL.Modify(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l2', 'P x=G/L Account|XWC100/10000|XWCGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Delete_VarOnly()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        Log.SetMode('var');
        SL.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Expect('l2', 'P x=G/L Account|XWC100/10000|XWCGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_Insert_CodeunitChangesCopy()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        Log.SetMode('cuchg');
        SL.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'I r=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'C2 x=G/L Account|XWC100/10000|XWCGL|99|CU');
        Observer.Expect('l4', 'P x=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Expect('l5', 'Q x=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Expect('l6', 'T2 x=G/L Account|XWC100/10000|XWCGL|5|CALLER r=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_CodeunitChangesCopy()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL."Description 2" := 'NEW';
        SL.Quantity := 7;
        Log.SetMode('cuchg');
        SL.Modify(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'M r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'C2 x=G/L Account|XWC100/10000|XWCGL|99|CU');
        Observer.Expect('l4', 'P x=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l5', 'Q x=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l6', 'T2 x=G/L Account|XWC100/10000|XWCGL|7|NEW r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Delete_CodeunitChangesCopy()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        Log.SetMode('cuchg');
        SL.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D r=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'C2 x=G/L Account|XWC100/10000|XWCGL|99|CU');
        Observer.Expect('l4', 'P x=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Expect('l5', 'Q x=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Expect('l6', 'T2 x=G/L Account|XWC100/10000|XWCGL|5|OLD r=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_Insert_VarChangesXRec()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        Log.SetMode('varchg');
        SL.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWC100/10000|XWCGL|98|P r=G/L Account|XWC100/10000|XWCGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_VarChangesXRec()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL."Description 2" := 'NEW';
        SL.Quantity := 7;
        Log.SetMode('varchg');
        SL.Modify(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWC100/10000|XWCGL|98|P r=G/L Account|XWC100/10000|XWCGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Delete_VarChangesXRec()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        Log.SetMode('varchg');
        SL.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D r=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWC100/10000|XWCGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWC100/10000|XWCGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWC100/10000|XWCGL|98|P r=G/L Account|XWC100/10000|XWCGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_AfterGet()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|OLDN|NEWVAT|Yes x=XWC1|OLDN|OLDVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_AfterModifyTrue()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        C.Name := 'MODN';
        C.Modify(true);
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|MODN|NEWVAT|No x=XWC1|MODN|OLDVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_AfterModifyFalse()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        C.Name := 'MODN';
        C.Modify(false);
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|MODN|NEWVAT|Yes x=XWC1|MODN|OLDVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_AfterInsertTrue()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        C.Init();
        C."No." := 'XWC1';
        C.Name := 'INSN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(true);
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|INSN|NEWVAT|No x=XWC1|INSN|OLDVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_AfterInsertFalse()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        C.Init();
        C."No." := 'XWC1';
        C.Name := 'INSN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|INSN|NEWVAT|Yes x=XWC1|INSN|OLDVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_NotInDatabase()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        C.Init();
        C."No." := 'XWC1';
        C.Name := 'INITN';
        C."VAT Registration No." := 'OLDVAT';
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|INITN|NEWVAT|Yes x=XWC1|INITN|OLDVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_AfterAssignment()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        C.Name := 'ASGN';
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|ASGN|NEWVAT|Yes x=XWC1|ASGN|OLDVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_Twice()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        Log.SetMode('b');
        C.Validate("VAT Registration No.", 'V1');
        C.Validate("VAT Registration No.", 'V2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C same=No r=XWC1|OLDN|V1|Yes x=XWC1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'C same=No r=XWC1|OLDN|V2|Yes x=XWC1|OLDN|V1|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_ProcReadsXRec()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        Log.SetMode('bx');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'E r=XWC1|OLDN|NEWVAT|Yes x=XWC1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'C same=No r=XWC1|OLDN|NEWVAT|Yes x=XWC1|OLDN|OLDVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Validate_SubscriberCopy()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        Log.SetMode('bcopy');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|OLDN|NEWVAT|Yes x=|||Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Direct_AfterGet()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        C.Name := 'ASGN';
        C.ValidateRegistrationNoWxc();
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|ASGN|OLDVAT|Yes x=|||Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Direct_AfterValidate()
    var
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        StartB();
        SeedCust(C);
        Log.SetMode('h');
        C.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        C.ValidateRegistrationNoWxc();
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWC1|OLDN|NEWVAT|Yes x=|||Yes');
        Observer.Verify();
    end;
}
