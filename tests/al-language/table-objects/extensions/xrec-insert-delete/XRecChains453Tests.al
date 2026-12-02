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
}
