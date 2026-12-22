// Objects for XRecChains453Tests.al (al-runner issue 6924): the chain base event subscriber -> extension procedure without parameters ->
// codeunit procedure with (var Rec, var xRec), for Customer, Vendor and Contact. The facts are in the header of XRecChains453Tests.al.

tableextension 54352 "LT WXD Cust Ext" extends Customer
{
    fields
    {
        field(54350; "LT WXD Postal Country"; Code[10])
        {
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                Validate("Country/Region Code", "LT WXD Postal Country");
            end;
        }
    }

    procedure ValidateRegistrationNoWxd()
    var
        Reg: Codeunit "LT WXD Reg";
    begin
        Reg.ValidateCustomer(Rec, xRec);
    end;
}

tableextension 54353 "LT WXD Vend Ext" extends Vendor
{
    fields
    {
        field(54350; "LT WXD Postal Country"; Code[10])
        {
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                Validate("Country/Region Code", "LT WXD Postal Country");
            end;
        }
    }

    procedure ValidateRegistrationNoWxd()
    var
        Reg: Codeunit "LT WXD Reg";
    begin
        Reg.ValidateVendor(Rec, xRec);
    end;
}

tableextension 54354 "LT WXD Cont Ext" extends Contact
{
    fields
    {
        field(54350; "LT WXD Postal Country"; Code[10])
        {
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                Validate("Country/Region Code", "LT WXD Postal Country");
            end;
        }
    }

    procedure ValidateRegistrationNoWxd()
    var
        Reg: Codeunit "LT WXD Reg";
    begin
        Reg.ValidateContact(Rec, xRec);
    end;
}

codeunit 54350 "LT WXD Log"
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
}

codeunit 54351 "LT WXD Reg"
{
    // The codeunit at the end of the chain: Rec and xRec both come in as var; the VAT numbers are compared first.
    procedure ValidateCustomer(var Customer: Record Customer; var xCustomer: Record Customer)
    var
        Log: Codeunit "LT WXD Log";
        SameVat: Boolean;
    begin
        SameVat := Customer."VAT Registration No." = xCustomer."VAT Registration No.";
        Log.Add('C vat=' + Format(SameVat) + ' cty=' + Format(Customer."Country/Region Code" = xCustomer."Country/Region Code") +
            ' r=' + LCust(Customer) + ' x=' + LCust(xCustomer));
    end;

    procedure ValidateVendor(var Vendor: Record Vendor; var xVendor: Record Vendor)
    var
        Log: Codeunit "LT WXD Log";
        SameVat: Boolean;
    begin
        SameVat := Vendor."VAT Registration No." = xVendor."VAT Registration No.";
        Log.Add('C vat=' + Format(SameVat) + ' cty=' + Format(Vendor."Country/Region Code" = xVendor."Country/Region Code") +
            ' r=' + LVend(Vendor) + ' x=' + LVend(xVendor));
    end;

    procedure ValidateContact(var Contact: Record Contact; var xContact: Record Contact)
    var
        Log: Codeunit "LT WXD Log";
        SameVat: Boolean;
    begin
        SameVat := Contact."VAT Registration No." = xContact."VAT Registration No.";
        Log.Add('C vat=' + Format(SameVat) + ' cty=' + Format(Contact."Country/Region Code" = xContact."Country/Region Code") +
            ' r=' + LCont(Contact) + ' x=' + LCont(xContact));
    end;

    local procedure LCust(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + C."Country/Region Code" + '|' + Format(C."Last Date Modified" = 0D) + '|' + C."LT WXD Postal Country");
    end;

    local procedure LVend(var V: Record Vendor): Text
    begin
        exit(V."No." + '|' + V.Name + '|' + V."VAT Registration No." + '|' + V."Country/Region Code" + '|' + Format(V."Last Date Modified" = 0D) + '|' + V."LT WXD Postal Country");
    end;

    local procedure LCont(var C: Record Contact): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + C."Country/Region Code" + '|' + Format(C."Last Date Modified" = 0D) + '|' + C."LT WXD Postal Country");
    end;
}

codeunit 54355 "LT WXD Subscribers"
{
    // The subscriber takes the base event's var record and calls the no-argument extension procedure on it.
    // Mode 'h': IsHandled := true; 'f': IsHandled stays false (the base validation goes on); 'copy': the procedure runs on a copy;
    // 'e': the procedure runs, then the subscriber raises an error.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeCustVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "LT WXD Log";
        Copy: Record Customer;
    begin
        case Log.Mode() of
            '':
                exit;
            'h', 'f', 'e':
                Customer.ValidateRegistrationNoWxd();
            'copy':
                begin
                    Copy := Customer;
                    Copy.ValidateRegistrationNoWxd();
                end;
        end;
        IsHandled := Log.Mode() <> 'f';
        if Log.Mode() = 'e' then
            Error('WXD flow error');
    end;

    [EventSubscriber(ObjectType::Table, Database::Vendor, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVendVATRegistrationValidation(var Vendor: Record Vendor; var IsHandled: Boolean; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT WXD Log";
        Copy: Record Vendor;
    begin
        if Log.Mode() = '' then
            exit;
        Log.Add('S fno=' + Format(CurrFieldNo));
        case Log.Mode() of
            'h', 'f', 'e':
                Vendor.ValidateRegistrationNoWxd();
            'copy':
                begin
                    Copy := Vendor;
                    Copy.ValidateRegistrationNoWxd();
                end;
        end;
        IsHandled := Log.Mode() <> 'f';
        if Log.Mode() = 'e' then
            Error('WXD flow error');
    end;

    [EventSubscriber(ObjectType::Table, Database::Contact, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeContVATRegistrationValidation(var Contact: Record Contact; var IsHandled: Boolean)
    var
        Log: Codeunit "LT WXD Log";
        Copy: Record Contact;
    begin
        case Log.Mode() of
            '':
                exit;
            'h', 'f', 'e':
                Contact.ValidateRegistrationNoWxd();
            'copy':
                begin
                    Copy := Contact;
                    Copy.ValidateRegistrationNoWxd();
                end;
        end;
        IsHandled := Log.Mode() <> 'f';
        if Log.Mode() = 'e' then
            Error('WXD flow error');
    end;
}

codeunit 54356 "LT WXD Helper"
{
    // A library-style helper: the test hands its record over as var, the helper validates on it.
    procedure SetCountry(var Customer: Record Customer; CountryCode: Code[10])
    begin
        Customer.Validate("Country/Region Code", CountryCode);
    end;

    procedure SetCountry(var Vendor: Record Vendor; CountryCode: Code[10])
    begin
        Vendor.Validate("Country/Region Code", CountryCode);
    end;

    procedure SetCountry(var Contact: Record Contact; CountryCode: Code[10])
    begin
        Contact.Validate("Country/Region Code", CountryCode);
    end;
}
