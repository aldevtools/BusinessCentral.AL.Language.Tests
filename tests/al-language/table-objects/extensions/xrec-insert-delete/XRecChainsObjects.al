// Subscriber of the xRec chain probe (al-runner issue 6924), used by "LT WXC Chain Tests" (XRecChainsTests.al).
// It subscribes to the Customer event OnBeforeVATRegistrationValidation, raised from the OnValidate trigger of
// "VAT Registration No." when the number changes; it does nothing while the log's mode is empty (every other corpus test).
// In the modes of the probe it calls a procedure of the Customer table extension in XApp A on its var Customer parameter
// (mode b), first reads Rec and xRec in another extension procedure (bx), or calls it on a copy (bcopy), and sets IsHandled
// so the base validation stops there.
codeunit 54310 "LT WXC Cust Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "XA WXC Log";
        Copy: Record Customer;
    begin
        case Log.Mode() of
            '':
                exit;
            'b':
                Customer.ValidateRegistrationNoWxc();
            'bx':
                begin
                    Customer.ReadXRecWxc();
                    Customer.ValidateRegistrationNoWxc();
                end;
            'bcopy':
                begin
                    Copy := Customer;
                    Copy.ValidateRegistrationNoWxc();
                end;
        end;
        IsHandled := true;
    end;
}
