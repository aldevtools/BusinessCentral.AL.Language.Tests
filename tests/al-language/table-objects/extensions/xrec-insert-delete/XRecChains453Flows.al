// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XRecChains453Objects.al (the log, the codeunits "LT WXD Reg" and "LT WXD Subscribers", the table
//   extensions on Customer, Vendor and Contact; subscriber mode 'e' runs the chain and then raises an error); Base Application tables
//   Customer, Vendor, Contact (rows XWC1 committed by the test, rows XWE1 deleted at the start of each test) and Country/Region (XWD1-3)
// Probe (al-runner issue 6924), second part of XRecChains453Tests.al: the call flows of a library path before the chain
//   (Validate -> OnBeforeVATRegistrationValidation subscriber -> extension procedure -> codeunit with Rec and xRec). Log lines are the
//   same as in XRecChains453Tests.al: S fno= (Vendor's CurrFieldNo), C vat=<equal> cty=<equal> r=<Rec> x=<xRec>, fields
//   No.|Name|VAT Registration No.|Country/Region Code|Last Date Modified empty|LT WXD Postal Country (logged, blank in every cell).
//   Cells, for Customer, Vendor and Contact, each for "VAT Registration No." (Vat) and "Country/Region Code" (Cty):
//   - A0_Seed_*: insert the row XWC1 and Commit(); EarlierTestGet: Get of that row in a later test (the row was committed by an
//     earlier test, not written by this transaction), then Validate. Needs the tests to run in declaration order.
//   - CommittedGet: the row is committed in the same test (Insert, Commit), then Clear, Get, Validate.
//   - InsertModifyValidate: Insert(true), Modify(true) with a changed name, Validate; ...Twice: a second Validate with another value.
//   - GetValidateModify: Get, Validate, Modify(true), Validate with another value.
//   - ValidateSameNewTwice: Validate with a new value twice in a row (the second one has the value the field already has).
//   - Twice_VatThenCty, Twice_CtyThenVat: two different fields in a row.
//   - AsserterrorThenValidate, TryFunctionThenValidate: the subscriber runs the chain and then raises an error; the caller catches it
//     (asserterror, or a [TryFunction] around the Validate); then the same record variable is validated with another value.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values in a standalone app with the same objects):
//   - xRec in the codeunit is the record as it was before the Validate that raised the event; only the changed field differs from Rec.
//     This holds for a committed row read by Get (in the same or an earlier test), after Insert(true) and Modify(true), and after Modify(true)
//     between two Validate calls (then the Last Date Modified of Rec and xRec is no longer empty).
//   - A second Validate of the same field: xRec holds the first new value. A Validate with the value the field already has raises no event.
//   - Two different fields in a row: xRec of the second call holds the first change.
//   - After a caught error: the record variable is back at the state before the failed Validate (the new value is gone), and the next
//     Validate sees that state in xRec. This holds for asserterror and for a TryFunction.
// Not measured: Validate from a page; rows of the demo data; a subscriber or codeunit in another app (see XRecChains453Tests.al).
// BC versions: 27, 28, 29

codeunit 54361 "LT WXD Flow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT WXD Log";

    local procedure Start()
    var
        Cust: Record Customer;
        Vend: Record Vendor;
        Cont: Record Contact;
        Country: Record "Country/Region";
        i: Integer;
    begin
        Log.Reset();
        Cust.SetFilter("No.", 'XWE*');
        Cust.DeleteAll(false);
        Vend.SetFilter("No.", 'XWE*');
        Vend.DeleteAll(false);
        Cont.SetFilter("No.", 'XWE*');
        Cont.DeleteAll(false);
        // Insert(true) of a Customer or Vendor creates a contact with the same VAT number, and a passing test keeps it.
        Cont.Reset();
        Cont.SetFilter("VAT Registration No.", 'OLDVAT|NEWVAT');
        Cont.DeleteAll(false);
        for i := 1 to 3 do
            if not Country.Get('XWD' + Format(i)) then begin
                Country.Init();
                Country.Code := CopyStr('XWD' + Format(i), 1, 10);
                Country.Insert(false);
            end;
    end;

    local procedure Fill(var R: Record Customer; No: Code[20]; NewName: Text[50])
    begin
        R.Init();
        R."No." := No;
        R.Name := NewName;
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XWD1';
    end;

    local procedure Committed(var R: Record Customer)
    begin
        R.SetFilter("No.", 'XWC1');
        R.DeleteAll(false);
        R.Reset();
        Clear(R);
        Fill(R, 'XWC1', 'CMTN');
        R."VAT Registration No." := 'CVAT';
        R.Insert(false);
        Commit();
        Clear(R);
        R.Get('XWC1');
    end;

    local procedure Fill(var R: Record Vendor; No: Code[20]; NewName: Text[50])
    begin
        R.Init();
        R."No." := No;
        R.Name := NewName;
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XWD1';
    end;

    local procedure Committed(var R: Record Vendor)
    begin
        R.SetFilter("No.", 'XWC1');
        R.DeleteAll(false);
        R.Reset();
        Clear(R);
        Fill(R, 'XWC1', 'CMTN');
        R."VAT Registration No." := 'CVAT';
        R.Insert(false);
        Commit();
        Clear(R);
        R.Get('XWC1');
    end;

    local procedure Fill(var R: Record Contact; No: Code[20]; NewName: Text[50])
    begin
        R.Init();
        R."No." := No;
        R.Name := NewName;
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XWD1';
    end;

    local procedure Committed(var R: Record Contact)
    begin
        R.SetFilter("No.", 'XWC1');
        R.DeleteAll(false);
        R.Reset();
        Clear(R);
        Fill(R, 'XWC1', 'CMTN');
        R."VAT Registration No." := 'CVAT';
        R.Insert(false);
        Commit();
        Clear(R);
        R.Get('XWC1');
    end;

    [TryFunction]
    local procedure TryVat(var R: Record Customer; NewValue: Text)
    begin
        R.Validate("VAT Registration No.", NewValue);
    end;

    [TryFunction]
    local procedure TryCty(var R: Record Customer; NewValue: Text)
    begin
        R.Validate("Country/Region Code", NewValue);
    end;

    [TryFunction]
    local procedure TryVat(var R: Record Vendor; NewValue: Text)
    begin
        R.Validate("VAT Registration No.", NewValue);
    end;

    [TryFunction]
    local procedure TryCty(var R: Record Vendor; NewValue: Text)
    begin
        R.Validate("Country/Region Code", NewValue);
    end;

    [TryFunction]
    local procedure TryVat(var R: Record Contact; NewValue: Text)
    begin
        R.Validate("VAT Registration No.", NewValue);
    end;

    [TryFunction]
    local procedure TryCty(var R: Record Contact; NewValue: Text)
    begin
        R.Validate("Country/Region Code", NewValue);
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
    procedure A0_Seed_Cust()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Observer.Observe('seeded', Format(R.Get('XWC1')));
        Observer.Expect('seeded', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure A0_Seed_Vend()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Observer.Observe('seeded', Format(R.Get('XWC1')));
        Observer.Expect('seeded', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure A0_Seed_Cont()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Observer.Observe('seeded', Format(R.Get('XWC1')));
        Observer.Expect('seeded', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_EarlierTestGet()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_EarlierTestGet()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_EarlierTestGet()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_EarlierTestGet()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_EarlierTestGet()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_EarlierTestGet()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_InsertModifyValidate()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWE1|MODN|NEWVAT|XWD1|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_InsertModifyValidateTwice()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWE1|MODN|NEWVAT|XWD1|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWE1|MODN|NEWV2|XWD1|No| x=XWE1|MODN|NEWVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_CommittedGet()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_GetValidateModify()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Modify(true);
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|No| x=XWC1|CMTN|NEWVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_ValidateSameNewTwice()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_AsserterrorThenValidate()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('err', 'WXD flow error [Dialog]');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_TryFunctionThenValidate()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryVat(R, 'NEWVAT')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('try', 'No');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_InsertModifyValidate()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD2|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_InsertModifyValidateTwice()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD2|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD3|No| x=XWE1|MODN|OLDVAT|XWD2|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_CommittedGet()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_GetValidateModify()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Modify(true);
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|No| x=XWC1|CMTN|CVAT|XWD2|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_ValidateSameNewTwice()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_AsserterrorThenValidate()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("Country/Region Code", 'XWD2');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('err', 'WXD flow error [Dialog]');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_TryFunctionThenValidate()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryCty(R, 'XWD2')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('try', 'No');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Twice_VatThenCty()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|NEWVAT|XWD2|Yes| x=XWC1|CMTN|NEWVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Twice_CtyThenVat()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD2|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_InsertModifyValidate()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWE1|MODN|NEWVAT|XWD1|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_InsertModifyValidateTwice()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWE1|MODN|NEWVAT|XWD1|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=No cty=Yes r=XWE1|MODN|NEWV2|XWD1|No| x=XWE1|MODN|NEWVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_CommittedGet()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_GetValidateModify()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Modify(true);
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|No| x=XWC1|CMTN|NEWVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_ValidateSameNewTwice()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_AsserterrorThenValidate()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('err', 'WXD flow error [Dialog]');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_TryFunctionThenValidate()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryVat(R, 'NEWVAT')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('try', 'No');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_InsertModifyValidate()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD2|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_InsertModifyValidateTwice()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD2|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD3|No| x=XWE1|MODN|OLDVAT|XWD2|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_CommittedGet()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_GetValidateModify()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Modify(true);
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|No| x=XWC1|CMTN|CVAT|XWD2|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_ValidateSameNewTwice()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_AsserterrorThenValidate()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("Country/Region Code", 'XWD2');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('err', 'WXD flow error [Dialog]');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_TryFunctionThenValidate()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryCty(R, 'XWD2')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('try', 'No');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Twice_VatThenCty()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=Yes cty=No r=XWC1|CMTN|NEWVAT|XWD2|Yes| x=XWC1|CMTN|NEWVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Twice_CtyThenVat()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD2|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_InsertModifyValidate()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWE1|MODN|NEWVAT|XWD1|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_InsertModifyValidateTwice()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWE1|MODN|NEWVAT|XWD1|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWE1|MODN|NEWV2|XWD1|No| x=XWE1|MODN|NEWVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_CommittedGet()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_GetValidateModify()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Modify(true);
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|No| x=XWC1|CMTN|NEWVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_ValidateSameNewTwice()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_AsserterrorThenValidate()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('err', 'WXD flow error [Dialog]');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_TryFunctionThenValidate()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryVat(R, 'NEWVAT')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('try', 'No');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWV2|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_InsertModifyValidate()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD2|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_InsertModifyValidateTwice()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD2|No| x=XWE1|MODN|OLDVAT|XWD1|No|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWE1|MODN|OLDVAT|XWD3|No| x=XWE1|MODN|OLDVAT|XWD2|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_CommittedGet()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_GetValidateModify()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Modify(true);
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|No| x=XWC1|CMTN|CVAT|XWD2|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_ValidateSameNewTwice()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_AsserterrorThenValidate()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("Country/Region Code", 'XWD2');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('err', 'WXD flow error [Dialog]');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_TryFunctionThenValidate()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryCty(R, 'XWD2')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('try', 'No');
        Observer.Expect('after', 'CVAT|XWD1');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD3|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Twice_VatThenCty()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD1|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWC1|CMTN|NEWVAT|XWD2|Yes| x=XWC1|CMTN|NEWVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Twice_CtyThenVat()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWC1|CMTN|CVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWC1|CMTN|NEWVAT|XWD2|Yes| x=XWC1|CMTN|CVAT|XWD2|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Z9_Cleanup()
    var
        Cust: Record Customer;
        Vend: Record Vendor;
        Cont: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cust.SetFilter("No.", 'XWC*|XWE*');
        Cust.DeleteAll(false);
        Vend.SetFilter("No.", 'XWC*|XWE*');
        Vend.DeleteAll(false);
        Cont.SetFilter("No.", 'XWC*|XWE*');
        Cont.DeleteAll(false);
        Commit();
        Observer.Observe('cleaned', 'yes');
        Observer.Expect('cleaned', 'yes');
        Observer.Verify();
    end;
}
