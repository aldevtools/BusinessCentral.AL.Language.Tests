// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XRecChains453Objects.al: the log "LT WXD Log" (54350), the codeunits "LT WXD Reg" (54351),
//   "LT WXD Subscribers" (54355) and "LT WXD Helper" (54356), the table extensions "LT WXD Cust Ext" (54352), "LT WXD Vend Ext" (54353)
//   and "LT WXD Cont Ext" (54354); Base Application tables Customer, Vendor and Contact (rows with numbers XWD.. only, deleted with
//   DeleteAll(false) at the start of each test) and Country/Region (codes XWD1 to XWD3, inserted when missing)
// Probe (al-runner issue 6924): what xRec holds at the end of the chain base event subscriber -> extension procedure -> codeunit, for
//   the three tables that raise OnBeforeVATRegistrationValidation and both fields whose OnValidate raises it. XRecChainsTests.al pins
//   Customer with "VAT Registration No.".
//   Chain: Validate("VAT Registration No.") or Validate("Country/Region Code") on a Customer, Vendor or Contact calls the table's
//   VATRegistrationValidation when the value changed, which raises OnBeforeVATRegistrationValidation (Vendor's event also passes
//   CurrFieldNo). The subscriber (in this app) takes the event's var record and calls the extension procedure
//   ValidateRegistrationNoWxd() without parameters; that procedure calls a codeunit procedure with (Rec, xRec), both var, which compares
//   the VAT numbers first and the country codes second, then reads the other fields. Everything is in one app.
//   Record states before the Validate: fresh Get, not in the database, Insert(true), Modify(true), a field assigned after Get, a second
//   Validate. Neighbors: the subscriber leaves IsHandled false, so the base validation goes on (NotHandled); a Validate with the value
//   the field already has (SameValue_NoEvent); the subscriber calls the procedure on a copy of its parameter (SubscriberCopy); the
//   Validate of Country/Region Code runs inside the OnValidate trigger of an extension field (ThroughExtField: the test validates
//   "LT WXD Postal Country", whose trigger validates Country/Region Code with it); a codeunit helper with a var parameter does the
//   Validate (ThroughHelper).
//   Log lines: S fno= (Vendor subscriber, its CurrFieldNo), C vat=<VAT numbers equal> cty=<country codes equal> r=<Rec> x=<xRec>.
//   Record fields: No.|Name|VAT Registration No.|Country/Region Code|whether Last Date Modified is empty|LT WXD Postal Country. Each
//   test asserts the number of log lines, so it fails when its chain did not run.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values in a standalone app with the same objects; the corpus app gave the same values):
//   - In the codeunit, xRec is the record as it was before the Validate: the old VAT number or the old country code, every other field
//     as in Rec. This holds for Customer, Vendor and Contact, for both fields, and after Get, Insert(true), Modify(true), an assignment
//     after Get, and for a record that is not in the database. After a second Validate xRec holds the value of the first.
//   - IsHandled left false gives the same values (the base validation runs after the subscriber and raises no error here).
//   - A Validate with the value the field already has raises no event (VAT Registration No. is compared after UpperCase).
//   - On a copy of the subscriber's parameter, xRec is empty (every field blank).
//   - Through the extension field's trigger, xRec is the record before the OUTER Validate: its LT WXD Postal Country is still blank,
//     while Rec has it set. A helper with a var parameter gives the same values as a Validate in the test.
//   - Vendor's subscriber gets CurrFieldNo 0 for a Validate called from code.
// Not measured: the subscriber, the extension or the codeunit in different apps (XRecChainsTests.al has the extension and the codeunit in
//   XApp A); by-value parameters in the codeunit; Validate from a page (CurrFieldNo not 0); the base validation with a VAT Registration
//   No. Format row or a duplicate VAT number (it shows a message); other base events of these tables; Validate inside a TryFunction or
//   Codeunit.Run; the Enterprise No. field and other fields of country versions (the corpus runs on W1).
// BC versions: 27, 28, 29

codeunit 54360 "LT WXD Chain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT WXD Log";
        Helper: Codeunit "LT WXD Helper";

    local procedure Start()
    var
        Cust: Record Customer;
        Vend: Record Vendor;
        Cont: Record Contact;
        Country: Record "Country/Region";
        i: Integer;
    begin
        Log.Reset();
        Cust.SetFilter("No.", 'XWD*');
        Cust.DeleteAll(false);
        Vend.SetFilter("No.", 'XWD*');
        Vend.DeleteAll(false);
        Cont.SetFilter("No.", 'XWD*');
        Cont.DeleteAll(false);
        // Insert(true) of a Customer or Vendor creates a contact with the same VAT number, and a passing test keeps it.
        // A later test with IsHandled false would then get the base duplicate-VAT message.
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

    local procedure Fill(var R: Record Customer; NewName: Text[50])
    begin
        R.Init();
        R."No." := 'XWD1';
        R.Name := NewName;
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XWD1';
    end;

    local procedure Seed(var R: Record Customer)
    begin
        Fill(R, 'OLDN');
        R.Insert(false);
        Clear(R);
        R.Get('XWD1');
    end;

    local procedure Fill(var R: Record Vendor; NewName: Text[50])
    begin
        R.Init();
        R."No." := 'XWD1';
        R.Name := NewName;
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XWD1';
    end;

    local procedure Seed(var R: Record Vendor)
    begin
        Fill(R, 'OLDN');
        R.Insert(false);
        Clear(R);
        R.Get('XWD1');
    end;

    local procedure Fill(var R: Record Contact; NewName: Text[50])
    begin
        R.Init();
        R."No." := 'XWD1';
        R.Name := NewName;
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XWD1';
    end;

    local procedure Seed(var R: Record Contact)
    begin
        Fill(R, 'OLDN');
        R.Insert(false);
        Clear(R);
        R.Get('XWD1');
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
    procedure Cust_Vat_NotHandled()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('f');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|OLDN|NEWVAT|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Vat_SameValue_NoEvent()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'oldvat');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_AfterGet()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_NotInDatabase()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INITN');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|INITN|OLDVAT|XWD2|Yes| x=XWD1|INITN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_AfterInsertTrue()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INSN');
        R.Insert(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|INSN|OLDVAT|XWD2|No| x=XWD1|INSN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_AfterModifyTrue()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|MODN|OLDVAT|XWD2|No| x=XWD1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_AfterAssignment()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'ASGN';
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|ASGN|OLDVAT|XWD2|Yes| x=XWD1|ASGN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_Twice()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD3|Yes| x=XWD1|OLDN|OLDVAT|XWD2|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_NotHandled()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('f');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_SameValue_NoEvent()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD1');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_SubscriberCopy()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('copy');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=||||Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_ThroughExtField()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("LT WXD Postal Country", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes|XWD2 x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Cty_ThroughHelper()
    var
        R: Record Customer;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        Helper.SetCountry(R, 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_AfterGet()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|OLDN|NEWVAT|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_NotInDatabase()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INITN');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|INITN|NEWVAT|XWD1|Yes| x=XWD1|INITN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_AfterInsertTrue()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INSN');
        R.Insert(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|INSN|NEWVAT|XWD1|No| x=XWD1|INSN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_AfterModifyTrue()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|MODN|NEWVAT|XWD1|No| x=XWD1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_AfterAssignment()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'ASGN';
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|ASGN|NEWVAT|XWD1|Yes| x=XWD1|ASGN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_Twice()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'V1');
        R.Validate("VAT Registration No.", 'V2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|OLDN|V1|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=No cty=Yes r=XWD1|OLDN|V2|XWD1|Yes| x=XWD1|OLDN|V1|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_NotHandled()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('f');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|OLDN|NEWVAT|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Vat_SameValue_NoEvent()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'oldvat');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_AfterGet()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_NotInDatabase()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INITN');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|INITN|OLDVAT|XWD2|Yes| x=XWD1|INITN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_AfterInsertTrue()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INSN');
        R.Insert(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|INSN|OLDVAT|XWD2|No| x=XWD1|INSN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_AfterModifyTrue()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|MODN|OLDVAT|XWD2|No| x=XWD1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_AfterAssignment()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'ASGN';
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|ASGN|OLDVAT|XWD2|Yes| x=XWD1|ASGN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_Twice()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Expect('l3', 'S fno=0');
        Observer.Expect('l4', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD3|Yes| x=XWD1|OLDN|OLDVAT|XWD2|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_NotHandled()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('f');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_SameValue_NoEvent()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD1');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_SubscriberCopy()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('copy');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=No cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=||||Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_ThroughExtField()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("LT WXD Postal Country", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes|XWD2 x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Vend_Cty_ThroughHelper()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        Helper.SetCountry(R, 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S fno=0');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_AfterGet()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|OLDN|NEWVAT|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_NotInDatabase()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INITN');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|INITN|NEWVAT|XWD1|Yes| x=XWD1|INITN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_AfterInsertTrue()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INSN');
        R.Insert(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|INSN|NEWVAT|XWD1|No| x=XWD1|INSN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_AfterModifyTrue()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|MODN|NEWVAT|XWD1|No| x=XWD1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_AfterAssignment()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'ASGN';
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|ASGN|NEWVAT|XWD1|Yes| x=XWD1|ASGN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_Twice()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'V1');
        R.Validate("VAT Registration No.", 'V2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|OLDN|V1|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=No cty=Yes r=XWD1|OLDN|V2|XWD1|Yes| x=XWD1|OLDN|V1|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_NotHandled()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('f');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=Yes r=XWD1|OLDN|NEWVAT|XWD1|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Vat_SameValue_NoEvent()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'oldvat');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_AfterGet()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_NotInDatabase()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INITN');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|INITN|OLDVAT|XWD2|Yes| x=XWD1|INITN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_AfterInsertTrue()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Fill(R, 'INSN');
        R.Insert(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|INSN|OLDVAT|XWD2|No| x=XWD1|INSN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_AfterModifyTrue()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|MODN|OLDVAT|XWD2|No| x=XWD1|MODN|OLDVAT|XWD1|No|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_AfterAssignment()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        R.Name := 'ASGN';
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|ASGN|OLDVAT|XWD2|Yes| x=XWD1|ASGN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_Twice()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Expect('l2', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD3|Yes| x=XWD1|OLDN|OLDVAT|XWD2|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_NotHandled()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('f');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_SameValue_NoEvent()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD1');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_SubscriberCopy()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('copy');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=No cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=||||Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_ThroughExtField()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        R.Validate("LT WXD Postal Country", 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes|XWD2 x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    [Test]
    procedure Cont_Cty_ThroughHelper()
    var
        R: Record Contact;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('h');
        Helper.SetCountry(R, 'XWD2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C vat=Yes cty=No r=XWD1|OLDN|OLDVAT|XWD2|Yes| x=XWD1|OLDN|OLDVAT|XWD1|Yes|');
        Observer.Verify();
    end;

    // ---- Flow cells (formerly codeunit "LT WXD Flow Tests"; merged so that "LT WXD Log" has one test codeunit as owner) ----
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
    local procedure StartFlow()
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

    local procedure FillFlow(var R: Record Customer; No: Code[20]; NewName: Text[50])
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
        FillFlow(R, 'XWC1', 'CMTN');
        R."VAT Registration No." := 'CVAT';
        R.Insert(false);
        Commit();
        Clear(R);
        R.Get('XWC1');
    end;

    local procedure FillFlow(var R: Record Vendor; No: Code[20]; NewName: Text[50])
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
        FillFlow(R, 'XWC1', 'CMTN');
        R."VAT Registration No." := 'CVAT';
        R.Insert(false);
        Commit();
        Clear(R);
        R.Get('XWC1');
    end;

    local procedure FillFlow(var R: Record Contact; No: Code[20]; NewName: Text[50])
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
        FillFlow(R, 'XWC1', 'CMTN');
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

    local procedure ObserveLogFlow(var Observer: Codeunit "Probe Observer")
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
        StartFlow();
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
        StartFlow();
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
        StartFlow();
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
        StartFlow();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        R.Get('XWC1');
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Modify(true);
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
        Observer.Expect('err|text', 'WXD flow error');
        Observer.Expect('err|code', 'Dialog');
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryVat(R, 'NEWVAT')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Modify(true);
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("Country/Region Code", 'XWD2');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
        Observer.Expect('err|text', 'WXD flow error');
        Observer.Expect('err|code', 'Dialog');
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryCty(R, 'XWD2')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Modify(true);
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
        Observer.Expect('err|text', 'WXD flow error');
        Observer.Expect('err|code', 'Dialog');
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryVat(R, 'NEWVAT')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Modify(true);
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("Country/Region Code", 'XWD2');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
        Observer.Expect('err|text', 'WXD flow error');
        Observer.Expect('err|code', 'Dialog');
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryCty(R, 'XWD2')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Modify(true);
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
        Observer.Expect('err|text', 'WXD flow error');
        Observer.Expect('err|code', 'Dialog');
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryVat(R, 'NEWVAT')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWV2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        FillFlow(R, 'XWE1', 'INSN');
        R.Insert(true);
        R.Name := 'MODN';
        R.Modify(true);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Modify(true);
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        asserterror R.Validate("Country/Region Code", 'XWD2');
        Observer.ObserveError('err');
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
        Observer.Expect('err|text', 'WXD flow error');
        Observer.Expect('err|code', 'Dialog');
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
        StartFlow();
        Committed(R);
        Log.SetMode('e');
        Observer.Observe('try', Format(TryCty(R, 'XWD2')));
        Observer.Observe('after', R."VAT Registration No." + '|' + R."Country/Region Code");
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD3');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate("Country/Region Code", 'XWD2');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
        StartFlow();
        Committed(R);
        Log.SetMode('h');
        R.Validate("Country/Region Code", 'XWD2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLogFlow(Observer);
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
