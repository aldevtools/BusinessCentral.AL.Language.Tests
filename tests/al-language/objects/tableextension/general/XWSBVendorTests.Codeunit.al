// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A (XwsXaObjects.al): the log "XWS Log" (54000), the codeunits and table extensions
//   54001-54012 and the subscribers "XWS Subs" (54011); Base Application tables Vendor, Country/Region (XW1, XW2), Post Code (XWS-PC) and VAT Registration Log (rows with numbers XWS.. only,
//   deleted with DeleteAll(false) at the start of each test)
// Probe (al-runner issue 6924; neighbors of corpus PRs 1837 and 1843): what xRec holds at the read sites of two call chains of a
//   partner test suite, measured over the shapes those PRs left open. Written against BC 29.0, 28.5 and 27.5 in a standalone app
//   with the same objects; all three gave the same values.
//   Chain B on Vendor: Validate of a field whose OnValidate calls the table procedure VATRegistrationValidation, which raises
//   OnBeforeVATRegistrationValidation (var Vendor, var IsHandled, CurrFieldNo). The XApp A subscriber logs S, calls the extension procedure ValidateRegNoXws() on its var
//   parameter, which passes (Rec, xRec) to a codeunit: B1 (var, var) reads (C); B2 public (var, var) -> local (by value) reads
//   (C2); B3 public (var, var) -> local (var); B4 public (by value) -> local (var). B1n: as B1, but the subscriber leaves IsHandled
//   false (vatlog = VAT Registration Log rows of the record after the test). Entry field: Ctry (Country/Region Code, field 35)
//   or Vat (VAT Registration No.). Caller: Get (a seeded row: Name OLDN, VAT OLDVAT, country XW1, Address OLDA, City OLDC; Get,
//   then the Validate), LibCu (a codeunit in XApp A: Init, No. XWS1, Insert(true), Validate Address, Address 2, the entry field,
//   City, County, Post Code XWS-PC (a post code row of country XW2), Modify(true)), Local (the same sequence in the test codeunit).
//   Fields: No.|Name|VAT Registration No.|Country/Region Code|Address|Address 2|City|County|Post Code; same = equal country codes.
// Facts:
//   - The event fires once per test, at the entry field; Validates of the other fields and the Post Code Validate (which sets the
//     country by assignment) do not raise it.
//   - At every hand-on (one or two codeunit levels, var or by value) xRec is the record before the Validate of the entry field;
//     Rec has the new value. For Country/Region Code Rec's City is already cleared by the field's trigger while xRec keeps OLDC.
//   - In the library sequence xRec holds the values of the Validates before (Address, Address 2) and the values Insert(true)
//     left.
//   - IsHandled false: the same values, and no VAT Registration Log row.
//   - CurrFieldNo in the event is 0 (the Validate comes from code).
// Not measured: Library - Sales / Library - Purchase themselves; a Validate from a page; a VAT number with a registered format.
// BC versions: 27, 28, 29

codeunit 54023 "XWS B Vendor Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XWS Log";
        Lib: Codeunit "XWS Lib";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure Start()
    var
        R: Record Vendor;
        Ctry: Record "Country/Region";
        PostCode: Record "Post Code";
        VatLog: Record "VAT Registration Log";
    begin
        Log.Reset();
        R.SetFilter("No.", 'XWS*');
        R.DeleteAll(false);
        VatLog.SetRange("Account Type", VatLog."Account Type"::Vendor);
        VatLog.SetFilter("Account No.", 'XWS*');
        VatLog.DeleteAll(false);
        if not Ctry.Get('XW1') then begin
            Ctry.Init();
            Ctry.Code := 'XW1';
            Ctry.Insert(false);
        end;
        if not Ctry.Get('XW2') then begin
            Ctry.Init();
            Ctry.Code := 'XW2';
            Ctry.Insert(false);
        end;
        PostCode.SetRange(Code, 'XWS-PC');
        PostCode.DeleteAll(false);
        PostCode.Init();
        PostCode.Code := 'XWS-PC';
        PostCode.City := 'NEWC';
        PostCode."Search City" := 'NEWC';
        PostCode."Country/Region Code" := 'XW2';
        PostCode.County := 'NEWCO';
        PostCode.Insert(false);
    end;

    local procedure Seed(var R: Record Vendor)
    begin
        R.Init();
        R."No." := 'XWS1';
        R.Name := 'OLDN';
        R."VAT Registration No." := 'OLDVAT';
        R."Country/Region Code" := 'XW1';
        R.Address := 'OLDA';
        R.City := 'OLDC';
        R.Insert(false);
        Clear(R);
        R.Get('XWS1');
    end;

    local procedure VatLogCount(): Integer
    var
        VatLog: Record "VAT Registration Log";
    begin
        VatLog.SetRange("Account Type", VatLog."Account Type"::Vendor);
        VatLog.SetRange("Account No.", 'XWS1');
        exit(VatLog.Count());
    end;

    // The library address sequence in the test codeunit itself.
    local procedure LocalAddress(var R: Record Vendor; EntryField: Integer)
    begin
        R.Init();
        R."No." := 'XWS1';
        R.Insert(true);
        R.Validate(Address, 'NEWA');
        R.Validate("Address 2", 'NEWA2');
        if EntryField = R.FieldNo("Country/Region Code") then
            R.Validate("Country/Region Code", 'XW2')
        else
            R.Validate("VAT Registration No.", 'NEWVAT');
        R.Validate(City, 'NEWC');
        R.Validate(County, 'NEWCO');
        R.Validate("Post Code", 'XWS-PC');
        R.Modify(true);
    end;

    [Test]
    procedure Ctry_Get_B1()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b1');
        R.Validate("Country/Region Code", 'XW2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=No r=XWS1|OLDN|OLDVAT|XW2|OLDA|||| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|OLDVAT|XW2|OLDA||||');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Get_B2()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b2');
        R.Validate("Country/Region Code", 'XW2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|OLDN|OLDVAT|XW2|OLDA|||| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|OLDVAT|XW2|OLDA||||');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Get_B3()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b3');
        R.Validate("Country/Region Code", 'XW2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|OLDN|OLDVAT|XW2|OLDA|||| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|OLDVAT|XW2|OLDA||||');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Get_B4()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b4');
        R.Validate("Country/Region Code", 'XW2');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|OLDN|OLDVAT|XW2|OLDA|||| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|OLDVAT|XW2|OLDA||||');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Get_B1n()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b1n');
        R.Validate("Country/Region Code", 'XW2');
        Observer.Observe('vatlog', Format(VatLogCount()));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('vatlog', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=No r=XWS1|OLDN|OLDVAT|XW2|OLDA|||| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|OLDVAT|XW2|OLDA||||');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_LibCu_B1()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b1');
        Lib.VendorAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_LibCu_B2()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b2');
        Lib.VendorAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_LibCu_B3()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b3');
        Lib.VendorAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_LibCu_B4()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b4');
        Lib.VendorAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Local_B1()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b1');
        LocalAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Local_B2()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b2');
        LocalAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Local_B3()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b3');
        LocalAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Ctry_Local_B4()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b4');
        LocalAddress(R, R.FieldNo("Country/Region Code"));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=No r=XWS1|||XW2|NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1|||XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Get_B1()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b1');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=Yes r=XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC|| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC||');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Get_B2()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b2');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC|| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC||');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Get_B3()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b3');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC|| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC||');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Get_B4()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b4');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC|| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC||');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Get_B1n()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Seed(R);
        Log.SetMode('b1n');
        R.Validate("VAT Registration No.", 'NEWVAT');
        Observer.Observe('vatlog', Format(VatLogCount()));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('vatlog', '0');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=Yes r=XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC|| x=XWS1|OLDN|OLDVAT|XW1|OLDA||OLDC||');
        Observer.Expect('final', 'XWS1|OLDN|NEWVAT|XW1|OLDA||OLDC||');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_LibCu_B1()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b1');
        Lib.VendorAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_LibCu_B2()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b2');
        Lib.VendorAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_LibCu_B3()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b3');
        Lib.VendorAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_LibCu_B4()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b4');
        Lib.VendorAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Local_B1()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b1');
        LocalAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Local_B2()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b2');
        LocalAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Local_B3()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b3');
        LocalAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;

    [Test]
    procedure Vat_Local_B4()
    var
        R: Record Vendor;
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Log.SetMode('b4');
        LocalAddress(R, R.FieldNo("VAT Registration No."));
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.Ve(R));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S cur=0');
        Observer.Expect('l2', 'C2 same=Yes r=XWS1||NEWVAT||NEWA|NEWA2||| x=XWS1||||NEWA|NEWA2|||');
        Observer.Expect('final', 'XWS1||NEWVAT|XW2|NEWA|NEWA2|NEWC|NEWCO|XWS-PC');
        Observer.Verify();
    end;
}
