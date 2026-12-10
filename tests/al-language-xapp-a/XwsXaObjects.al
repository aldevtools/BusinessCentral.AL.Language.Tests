// Fixtures for the xRec call-site probe of al-runner issue 6924 (test codeunits "XWS A SL Tests" 54020 to "XWS C Tests" 54025
// in the main app, tests/al-language/table-objects/extensions/xrec-insert-delete/XRecSites*Tests.al). All in this one app
// (layout A of corpus PR 1843): table extensions of Sales Line, Purchase Line, Customer, Vendor and Contact, the codeunits their
// procedures call, the event subscribers, and a codeunit that runs the statement sequence of a test-library helper.
// Chain A: the OnInsert and OnDelete triggers of the Sales Line and Purchase Line extensions hand xRec to an extension procedure
// (by var, by value, or the procedure reads its own xRec), which hands it on to a codeunit: one level, or a public procedure
// that calls a local one (var then by value, by value then var). Chain B: the subscribers of OnBeforeVATRegistrationValidation
// of Customer, Vendor and Contact call an extension procedure without parameters, which passes (Rec, xRec) to a codeunit, one or
// two levels deep. The assignment cases: subscribers of OnBeforeUpdateUnitPrice / OnBeforeUpdateDirectUnitCost copy the by-value
// xRec into a global record, or read it directly.
// Everything does nothing while the log's mode is empty (every other corpus test). The chain B subscribers act only on
// records whose number starts with XWS.
// singleinstance-shared-on-purpose: "XWS Log" is shared by the six XWS test codeunits; every test starts with Log.Reset(), so no test reads state another test left.
codeunit 54000 "XWS Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        CurMode: Text;

    procedure Reset()
    begin
        Clear(Lines);
        CurMode := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        CurMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurMode);
    end;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;

    procedure SL(var R: Record "Sales Line"): Text
    begin
        exit(Format(R.Type) + '|' + Format(R."Document Type") + ' ' + R."Document No." + '/' + Format(R."Line No.") + '|' + R."No." + '|' + Format(R.Quantity) + '|' + R."Description 2");
    end;

    procedure PL(var R: Record "Purchase Line"): Text
    begin
        exit(Format(R.Type) + '|' + Format(R."Document Type") + ' ' + R."Document No." + '/' + Format(R."Line No.") + '|' + R."No." + '|' + Format(R.Quantity) + '|' + R."Description 2");
    end;

    procedure Cu(var R: Record Customer): Text
    begin
        exit(R."No." + '|' + R.Name + '|' + R."VAT Registration No." + '|' + R."Country/Region Code" + '|' + R.Address + '|' + R."Address 2" + '|' + R.City + '|' + R.County + '|' + R."Post Code");
    end;

    procedure Ve(var R: Record Vendor): Text
    begin
        exit(R."No." + '|' + R.Name + '|' + R."VAT Registration No." + '|' + R."Country/Region Code" + '|' + R.Address + '|' + R."Address 2" + '|' + R.City + '|' + R.County + '|' + R."Post Code");
    end;

    procedure Co(var R: Record Contact): Text
    begin
        exit(R."No." + '|' + R.Name + '|' + R."VAT Registration No." + '|' + R."Country/Region Code" + '|' + R.Address + '|' + R."Address 2" + '|' + R.City + '|' + R.County + '|' + R."Post Code");
    end;

    procedure ActiveB(No: Code[20]): Boolean
    begin
        exit((CopyStr(CurMode, 1, 1) = 'b') and (CopyStr(No, 1, 3) = 'XWS'));
    end;
}

// Chain A readers: the extension procedure hands xRec on to a public procedure; h2/h3 go one level deeper into a local procedure.
codeunit 54001 "XWS SL Reader"
{
    var
        Log: Codeunit "XWS Log";

    procedure ReadVal(xSalesLine: Record "Sales Line"; Flag: Boolean)
    begin
        Log.Add('C x=' + Log.SL(xSalesLine) + ' f=' + Format(Flag));
    end;

    procedure PubVar(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    begin
        DoReadVal(xSalesLine, Flag);
    end;

    procedure PubVal(xSalesLine: Record "Sales Line"; Flag: Boolean)
    begin
        DoReadVar(xSalesLine, Flag);
    end;

    local procedure DoReadVal(xSalesLine: Record "Sales Line"; Flag: Boolean)
    begin
        Log.Add('C2 x=' + Log.SL(xSalesLine) + ' f=' + Format(Flag));
    end;

    local procedure DoReadVar(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    begin
        Log.Add('C2 x=' + Log.SL(xSalesLine) + ' f=' + Format(Flag));
    end;
}

codeunit 54002 "XWS PL Reader"
{
    var
        Log: Codeunit "XWS Log";

    procedure ReadVal(xPurchLine: Record "Purchase Line"; Flag: Boolean)
    begin
        Log.Add('C x=' + Log.PL(xPurchLine) + ' f=' + Format(Flag));
    end;

    procedure PubVar(var xPurchLine: Record "Purchase Line"; Flag: Boolean)
    begin
        DoReadVal(xPurchLine, Flag);
    end;

    procedure PubVal(xPurchLine: Record "Purchase Line"; Flag: Boolean)
    begin
        DoReadVar(xPurchLine, Flag);
    end;

    local procedure DoReadVal(xPurchLine: Record "Purchase Line"; Flag: Boolean)
    begin
        Log.Add('C2 x=' + Log.PL(xPurchLine) + ' f=' + Format(Flag));
    end;

    local procedure DoReadVar(var xPurchLine: Record "Purchase Line"; Flag: Boolean)
    begin
        Log.Add('C2 x=' + Log.PL(xPurchLine) + ' f=' + Format(Flag));
    end;
}

tableextension 54003 "XWS SL Ext" extends "Sales Line"
{
    trigger OnInsert()
    begin
        ChainXws('I');
    end;

    trigger OnDelete()
    begin
        ChainXws('D');
    end;

    local procedure ChainXws(Kind: Text)
    var
        Log: Codeunit "XWS Log";
    begin
        if CopyStr(Log.Mode(), 1, 1) <> 'h' then
            exit;
        Log.Add(Kind + ' r=' + Log.SL(Rec));
        case Log.Mode() of
            'h1', 'h2', 'h3':
                HandleSLXws(xRec, Quantity <> 0);
            'h4':
                HandleSLValXws(xRec, Quantity <> 0);
            'h5':
                HandleSLOwnXws(Quantity <> 0);
        end;
        Log.Add('T x=' + Log.SL(xRec) + ' r=' + Log.SL(Rec));
    end;

    procedure HandleSLXws(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XWS Log";
        Reader: Codeunit "XWS SL Reader";
    begin
        case Log.Mode() of
            'h1':
                Reader.ReadVal(xSalesLine, Flag);
            'h2':
                Reader.PubVar(xSalesLine, Flag);
            'h3':
                Reader.PubVal(xSalesLine, Flag);
        end;
        Log.Add('P x=' + Log.SL(xSalesLine));
    end;

    procedure HandleSLValXws(xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XWS Log";
        Reader: Codeunit "XWS SL Reader";
    begin
        Reader.ReadVal(xSalesLine, Flag);
        Log.Add('P x=' + Log.SL(xSalesLine));
    end;

    procedure HandleSLOwnXws(Flag: Boolean)
    var
        Log: Codeunit "XWS Log";
        Reader: Codeunit "XWS SL Reader";
    begin
        Reader.ReadVal(xRec, Flag);
        Log.Add('P x=' + Log.SL(xRec));
    end;
}

tableextension 54004 "XWS PL Ext" extends "Purchase Line"
{
    trigger OnInsert()
    begin
        ChainXws('I');
    end;

    trigger OnDelete()
    begin
        ChainXws('D');
    end;

    local procedure ChainXws(Kind: Text)
    var
        Log: Codeunit "XWS Log";
    begin
        if CopyStr(Log.Mode(), 1, 1) <> 'h' then
            exit;
        Log.Add(Kind + ' r=' + Log.PL(Rec));
        case Log.Mode() of
            'h1', 'h2', 'h3':
                HandlePLXws(xRec, Quantity <> 0);
            'h4':
                HandlePLValXws(xRec, Quantity <> 0);
            'h5':
                HandlePLOwnXws(Quantity <> 0);
        end;
        Log.Add('T x=' + Log.PL(xRec) + ' r=' + Log.PL(Rec));
    end;

    procedure HandlePLXws(var xPurchLine: Record "Purchase Line"; Flag: Boolean)
    var
        Log: Codeunit "XWS Log";
        Reader: Codeunit "XWS PL Reader";
    begin
        case Log.Mode() of
            'h1':
                Reader.ReadVal(xPurchLine, Flag);
            'h2':
                Reader.PubVar(xPurchLine, Flag);
            'h3':
                Reader.PubVal(xPurchLine, Flag);
        end;
        Log.Add('P x=' + Log.PL(xPurchLine));
    end;

    procedure HandlePLValXws(xPurchLine: Record "Purchase Line"; Flag: Boolean)
    var
        Log: Codeunit "XWS Log";
        Reader: Codeunit "XWS PL Reader";
    begin
        Reader.ReadVal(xPurchLine, Flag);
        Log.Add('P x=' + Log.PL(xPurchLine));
    end;

    procedure HandlePLOwnXws(Flag: Boolean)
    var
        Log: Codeunit "XWS Log";
        Reader: Codeunit "XWS PL Reader";
    begin
        Reader.ReadVal(xRec, Flag);
        Log.Add('P x=' + Log.PL(xRec));
    end;
}

// Chain B: codeunits of the extension procedure. b1: (var, var) reads; b2: public (var, var) -> local (by value);
// b3: public (var, var) -> local (var); b4: public (by value) -> local (var).
codeunit 54005 "XWS Cust Reg"
{
    var
        Log: Codeunit "XWS Log";

    procedure ValidateRegistrationNo(var Customer: Record Customer; var xCustomer: Record Customer)
    begin
        Log.Add('C same=' + Format(Customer."Country/Region Code" = xCustomer."Country/Region Code") + ' r=' + Log.Cu(Customer) + ' x=' + Log.Cu(xCustomer));
    end;

    procedure PubVarToVal(var Customer: Record Customer; var xCustomer: Record Customer)
    begin
        DoVal(Customer, xCustomer);
    end;

    procedure PubVarToVar(var Customer: Record Customer; var xCustomer: Record Customer)
    begin
        DoVar(Customer, xCustomer);
    end;

    procedure PubValToVar(Customer: Record Customer; xCustomer: Record Customer)
    begin
        DoVar(Customer, xCustomer);
    end;

    local procedure DoVal(Customer: Record Customer; xCustomer: Record Customer)
    begin
        Log.Add('C2 same=' + Format(Customer."Country/Region Code" = xCustomer."Country/Region Code") + ' r=' + Log.Cu(Customer) + ' x=' + Log.Cu(xCustomer));
    end;

    local procedure DoVar(var Customer: Record Customer; var xCustomer: Record Customer)
    begin
        Log.Add('C2 same=' + Format(Customer."Country/Region Code" = xCustomer."Country/Region Code") + ' r=' + Log.Cu(Customer) + ' x=' + Log.Cu(xCustomer));
    end;
}

codeunit 54006 "XWS Vend Reg"
{
    var
        Log: Codeunit "XWS Log";

    procedure ValidateRegistrationNo(var Vendor: Record Vendor; var xVendor: Record Vendor)
    begin
        Log.Add('C same=' + Format(Vendor."Country/Region Code" = xVendor."Country/Region Code") + ' r=' + Log.Ve(Vendor) + ' x=' + Log.Ve(xVendor));
    end;

    procedure PubVarToVal(var Vendor: Record Vendor; var xVendor: Record Vendor)
    begin
        DoVal(Vendor, xVendor);
    end;

    procedure PubVarToVar(var Vendor: Record Vendor; var xVendor: Record Vendor)
    begin
        DoVar(Vendor, xVendor);
    end;

    procedure PubValToVar(Vendor: Record Vendor; xVendor: Record Vendor)
    begin
        DoVar(Vendor, xVendor);
    end;

    local procedure DoVal(Vendor: Record Vendor; xVendor: Record Vendor)
    begin
        Log.Add('C2 same=' + Format(Vendor."Country/Region Code" = xVendor."Country/Region Code") + ' r=' + Log.Ve(Vendor) + ' x=' + Log.Ve(xVendor));
    end;

    local procedure DoVar(var Vendor: Record Vendor; var xVendor: Record Vendor)
    begin
        Log.Add('C2 same=' + Format(Vendor."Country/Region Code" = xVendor."Country/Region Code") + ' r=' + Log.Ve(Vendor) + ' x=' + Log.Ve(xVendor));
    end;
}

codeunit 54007 "XWS Cont Reg"
{
    var
        Log: Codeunit "XWS Log";

    procedure ValidateRegistrationNo(var Contact: Record Contact; var xContact: Record Contact)
    begin
        Log.Add('C same=' + Format(Contact."Country/Region Code" = xContact."Country/Region Code") + ' r=' + Log.Co(Contact) + ' x=' + Log.Co(xContact));
    end;

    procedure PubVarToVal(var Contact: Record Contact; var xContact: Record Contact)
    begin
        DoVal(Contact, xContact);
    end;

    procedure PubVarToVar(var Contact: Record Contact; var xContact: Record Contact)
    begin
        DoVar(Contact, xContact);
    end;

    procedure PubValToVar(Contact: Record Contact; xContact: Record Contact)
    begin
        DoVar(Contact, xContact);
    end;

    local procedure DoVal(Contact: Record Contact; xContact: Record Contact)
    begin
        Log.Add('C2 same=' + Format(Contact."Country/Region Code" = xContact."Country/Region Code") + ' r=' + Log.Co(Contact) + ' x=' + Log.Co(xContact));
    end;

    local procedure DoVar(var Contact: Record Contact; var xContact: Record Contact)
    begin
        Log.Add('C2 same=' + Format(Contact."Country/Region Code" = xContact."Country/Region Code") + ' r=' + Log.Co(Contact) + ' x=' + Log.Co(xContact));
    end;
}

tableextension 54008 "XWS Cust Ext" extends Customer
{
    procedure ValidateRegNoXws()
    var
        Log: Codeunit "XWS Log";
        Reg: Codeunit "XWS Cust Reg";
    begin
        case Log.Mode() of
            'b1', 'b1n':
                Reg.ValidateRegistrationNo(Rec, xRec);
            'b2':
                Reg.PubVarToVal(Rec, xRec);
            'b3':
                Reg.PubVarToVar(Rec, xRec);
            'b4':
                Reg.PubValToVar(Rec, xRec);
        end;
    end;
}

tableextension 54009 "XWS Vend Ext" extends Vendor
{
    procedure ValidateRegNoXws()
    var
        Log: Codeunit "XWS Log";
        Reg: Codeunit "XWS Vend Reg";
    begin
        case Log.Mode() of
            'b1', 'b1n':
                Reg.ValidateRegistrationNo(Rec, xRec);
            'b2':
                Reg.PubVarToVal(Rec, xRec);
            'b3':
                Reg.PubVarToVar(Rec, xRec);
            'b4':
                Reg.PubValToVar(Rec, xRec);
        end;
    end;
}

tableextension 54010 "XWS Cont Ext" extends Contact
{
    procedure ValidateRegNoXws()
    var
        Log: Codeunit "XWS Log";
        Reg: Codeunit "XWS Cont Reg";
    begin
        case Log.Mode() of
            'b1', 'b1n':
                Reg.ValidateRegistrationNo(Rec, xRec);
            'b2':
                Reg.PubVarToVal(Rec, xRec);
            'b3':
                Reg.PubVarToVar(Rec, xRec);
            'b4':
                Reg.PubValToVar(Rec, xRec);
        end;
    end;
}

// The subscribers of chain B (in the corpus: the test app) and of the assignment cases (matrix C).
codeunit 54011 "XWS Subs"
{
    var
        Log: Codeunit "XWS Log";
        SavedSL: Record "Sales Line";
        SavedPL: Record "Purchase Line";

    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure CustOnBeforeVAT(var Customer: Record Customer; var IsHandled: Boolean)
    begin
        if not Log.ActiveB(Customer."No.") then
            exit;
        Log.Add('S');
        Customer.ValidateRegNoXws();
        if Log.Mode() <> 'b1n' then
            IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure VendOnBeforeVAT(var Vendor: Record Vendor; var IsHandled: Boolean; CurrFieldNo: Integer)
    begin
        if not Log.ActiveB(Vendor."No.") then
            exit;
        Log.Add('S cur=' + Format(CurrFieldNo));
        Vendor.ValidateRegNoXws();
        if Log.Mode() <> 'b1n' then
            IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure ContOnBeforeVAT(var Contact: Record Contact; var IsHandled: Boolean)
    begin
        if not Log.ActiveB(Contact."No.") then
            exit;
        Log.Add('S');
        Contact.ValidateRegNoXws();
        if Log.Mode() <> 'b1n' then
            IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnBeforeUpdateUnitPrice', '', false, false)]
    local procedure SLOnBeforeUpdateUnitPrice(var SalesLine: Record "Sales Line"; xSalesLine: Record "Sales Line"; CalledByFieldNo: Integer; CurrFieldNo: Integer; var Handled: Boolean)
    begin
        case Log.Mode() of
            'c1':
                begin
                    SavedSL := xSalesLine;
                    Log.Add('U by=' + Format(CalledByFieldNo) + ' cur=' + Format(CurrFieldNo) + ' x=' + RelSL(SalesLine, SavedSL));
                end;
            'c2':
                Log.Add('U by=' + Format(CalledByFieldNo) + ' cur=' + Format(CurrFieldNo) + ' x=' + RelSL(SalesLine, xSalesLine));
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnBeforeUpdateDirectUnitCost', '', false, false)]
    local procedure PLOnBeforeUpdateDirectUnitCost(var PurchLine: Record "Purchase Line"; xPurchLine: Record "Purchase Line"; CalledByFieldNo: Integer; CurrFieldNo: Integer; var Handled: Boolean)
    begin
        case Log.Mode() of
            'c1':
                begin
                    SavedPL := xPurchLine;
                    Log.Add('U by=' + Format(CalledByFieldNo) + ' cur=' + Format(CurrFieldNo) + ' x=' + RelPL(PurchLine, SavedPL));
                end;
            'c2':
                Log.Add('U by=' + Format(CalledByFieldNo) + ' cur=' + Format(CurrFieldNo) + ' x=' + RelPL(PurchLine, xPurchLine));
        end;
    end;

    local procedure RelSL(var R: Record "Sales Line"; var X: Record "Sales Line"): Text
    begin
        exit(Format(X.Type) + '|' + X."Document No." + '/' + Format(X."Line No.") + '|no=' + Rel(X."No.", R."No.") + '|ref=' + X."Item Reference No." + '|q=' + Format(X.Quantity) + ' rref=' + R."Item Reference No.");
    end;

    local procedure RelPL(var R: Record "Purchase Line"; var X: Record "Purchase Line"): Text
    begin
        exit(Format(X.Type) + '|' + X."Document No." + '/' + Format(X."Line No.") + '|no=' + Rel(X."No.", R."No.") + '|ref=' + X."Item Reference No." + '|q=' + Format(X.Quantity) + ' rref=' + R."Item Reference No.");
    end;

    local procedure Rel(XNo: Code[20]; RNo: Code[20]): Text
    begin
        if XNo = '' then
            exit('blank');
        if XNo = RNo then
            exit('same');
        exit('other');
    end;
}

// The Library-like sequences, in a codeunit outside the test codeunit (in the corpus: XApp A).
codeunit 54012 "XWS Lib"
{
    procedure CreateSalesLineSimple(var SalesLine: Record "Sales Line"; SalesHeader: Record "Sales Header")
    var
        RecRef: RecordRef;
    begin
        SalesLine.Init();
        SalesLine.Validate("Document Type", SalesHeader."Document Type");
        SalesLine.Validate("Document No.", SalesHeader."No.");
        RecRef.GetTable(SalesLine);
        SalesLine.Validate("Line No.", NextLineNo(RecRef));
        SalesLine.Insert(true);
    end;

    procedure CreatePurchLineSimple(var PurchLine: Record "Purchase Line"; PurchHeader: Record "Purchase Header")
    var
        RecRef: RecordRef;
    begin
        PurchLine.Init();
        PurchLine.Validate("Document Type", PurchHeader."Document Type");
        PurchLine.Validate("Document No.", PurchHeader."No.");
        RecRef.GetTable(PurchLine);
        PurchLine.Validate("Line No.", NextLineNo(RecRef));
        PurchLine.Insert(true);
    end;

    // Next line number from the document key fields held in the RecordRef (fields 1 and 3), 10000 steps.
    procedure NextLineNo(RecRef: RecordRef): Integer
    var
        Other: RecordRef;
        LineNo: Integer;
    begin
        Other.Open(RecRef.Number);
        Other.Field(1).SetRange(RecRef.Field(1).Value);
        Other.Field(3).SetRange(RecRef.Field(3).Value);
        if Other.FindLast() then
            LineNo := Other.Field(4).Value;
        exit(LineNo + 10000);
    end;

    procedure CustomerAddress(var Customer: Record Customer; EntryField: Integer)
    begin
        Customer.Init();
        Customer."No." := 'XWS1';
        Customer.Insert(true);
        Customer.Validate(Address, 'NEWA');
        Customer.Validate("Address 2", 'NEWA2');
        if EntryField = Customer.FieldNo("Country/Region Code") then
            Customer.Validate("Country/Region Code", 'XW2')
        else
            Customer.Validate("VAT Registration No.", 'NEWVAT');
        Customer.Validate(City, 'NEWC');
        Customer.Validate(County, 'NEWCO');
        Customer.Validate("Post Code", 'XWS-PC');
        Customer.Modify(true);
    end;

    procedure VendorAddress(var Vendor: Record Vendor; EntryField: Integer)
    begin
        Vendor.Init();
        Vendor."No." := 'XWS1';
        Vendor.Insert(true);
        Vendor.Validate(Address, 'NEWA');
        Vendor.Validate("Address 2", 'NEWA2');
        if EntryField = Vendor.FieldNo("Country/Region Code") then
            Vendor.Validate("Country/Region Code", 'XW2')
        else
            Vendor.Validate("VAT Registration No.", 'NEWVAT');
        Vendor.Validate(City, 'NEWC');
        Vendor.Validate(County, 'NEWCO');
        Vendor.Validate("Post Code", 'XWS-PC');
        Vendor.Modify(true);
    end;

    procedure ContactAddress(var Contact: Record Contact; EntryField: Integer)
    begin
        Contact.Init();
        Contact."No." := 'XWS1';
        Contact.Insert(true);
        Contact.Validate(Address, 'NEWA');
        Contact.Validate("Address 2", 'NEWA2');
        if EntryField = Contact.FieldNo("Country/Region Code") then
            Contact.Validate("Country/Region Code", 'XW2')
        else
            Contact.Validate("VAT Registration No.", 'NEWVAT');
        Contact.Validate(City, 'NEWC');
        Contact.Validate(County, 'NEWCO');
        Contact.Validate("Post Code", 'XWS-PC');
        Contact.Modify(true);
    end;
}
