// Layout AOtherSub of the xRec layout probe (al-runner issue 6924, XRecLayoutTests.al in the main app).

codeunit 54480 "XR WXL Cust Subscriber"
{
    // Layout AOtherSub: this subscriber in XApp R calls the Customer extension of XApp A.
    // It acts only for its own layouts; for every other layout and every other corpus test it does nothing.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "XA WXL Log";
    begin
        case Log.ModeFor('AOtherSub') of
            'b':
                begin
                    Customer.WxlValA();
                    IsHandled := true;
                end;
            'bpw':
                begin
                    Customer.WxlValPwA();
                    Customer.WxlReadXA();
                    IsHandled := true;
                end;
            'bcw':
                begin
                    Customer.WxlValCwA();
                    Customer.WxlReadXA();
                    IsHandled := true;
                end;
        end;
    end;
}
