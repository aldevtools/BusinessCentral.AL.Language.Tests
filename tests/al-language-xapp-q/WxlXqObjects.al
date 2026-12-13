// Layout Q of the xRec layout probe (al-runner issue 6924, XRecLayoutTests.al in the main app).

codeunit 54461 "XQ WXL SL Reader"
{
    // Chain A: the record comes in by value; Type is read first.
    procedure ReadSalesLine(xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('C x=' + L(xSalesLine) + ' flag=' + Format(Flag));
    end;

    local procedure L(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

codeunit 54462 "XQ WXL Cust Reg"
{
    // Chain B: both records come in as var; the VAT numbers are compared first.
    procedure ValidateRegistrationNo(var Customer: Record Customer; var xCustomer: Record Customer)
    var
        Log: Codeunit "XA WXL Log";
        Same: Boolean;
    begin
        Same := Customer."VAT Registration No." = xCustomer."VAT Registration No.";
        Log.Add('C same=' + Format(Same) + ' r=' + L(Customer) + ' x=' + L(xCustomer));
    end;

    // The same read, then an assignment to the var parameter xCustomer.
    procedure ValidateAndAssign(var Customer: Record Customer; var xCustomer: Record Customer)
    var
        Log: Codeunit "XA WXL Log";
        Same: Boolean;
    begin
        Same := Customer."VAT Registration No." = xCustomer."VAT Registration No.";
        Log.Add('C same=' + Format(Same) + ' r=' + L(Customer) + ' x=' + L(xCustomer));
        xCustomer.Name := 'CW';
    end;

    local procedure L(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

tableextension 54463 "XQ WXL SL Ext" extends "Sales Line"
{
    // Chain A of layout 'Q': trigger -> local procedure -> HandleSalesLine (var xSalesLine) -> codeunit (by value),
    // then a second extension procedure with xRec.
    trigger OnInsert()
    begin
        WxlChainQ('I');
    end;

    trigger OnModify()
    begin
        WxlChainQ('M');
    end;

    trigger OnDelete()
    begin
        WxlChainQ('D');
    end;

    local procedure WxlChainQ(Kind: Text)
    var
        Log: Codeunit "XA WXL Log";
    begin
        if Log.ModeFor('Q') = '' then
            exit;
        Log.Add(Kind + ' r=' + WxlLQ(Rec));
        WxlHandleQ(xRec, Quantity <> 0);
        WxlSecondQ(xRec);
        if Log.ModeFor('Q') = 'varchg' then
            Log.Add('T2 x=' + WxlLQ(xRec) + ' r=' + WxlLQ(Rec));
    end;

    procedure WxlHandleQ(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXL Log";
        Reader: Codeunit "XQ WXL SL Reader";
    begin
        case Log.ModeFor('Q') of
            'cu':
                Reader.ReadSalesLine(xSalesLine, Flag);
            'varchg':
                begin
                    xSalesLine."Description 2" := 'P';
                    xSalesLine.Quantity := 98;
                    Reader.ReadSalesLine(xSalesLine, Flag);
                end;
        end;
    end;

    procedure WxlSecondQ(var xSalesLine: Record "Sales Line")
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('Q x=' + WxlLQ(xSalesLine));
    end;

    local procedure WxlLQ(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

tableextension 54464 "XQ WXL Cust Ext" extends Customer
{
    // Chain B: procedures without parameters that pass Rec and xRec as var arguments to a codeunit.
    procedure WxlValQ()
    var
        Reg: Codeunit "XQ WXL Cust Reg";
    begin
        Reg.ValidateRegistrationNo(Rec, xRec);
    end;

    // The procedure assigns a field of xRec first, then calls the codeunit, then reads xRec again.
    procedure WxlValPwQ()
    var
        Reg: Codeunit "XQ WXL Cust Reg";
        Log: Codeunit "XA WXL Log";
    begin
        xRec.Name := 'PW';
        Reg.ValidateRegistrationNo(Rec, xRec);
        Log.Add('E x=' + WxlLQ(xRec));
    end;

    // The codeunit assigns a field of its var parameter xCustomer; the procedure reads xRec after the call.
    procedure WxlValCwQ()
    var
        Reg: Codeunit "XQ WXL Cust Reg";
        Log: Codeunit "XA WXL Log";
    begin
        Reg.ValidateAndAssign(Rec, xRec);
        Log.Add('E x=' + WxlLQ(xRec));
    end;

    // A second procedure call on the same record: reads Rec and xRec.
    procedure WxlReadXQ()
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('F r=' + WxlLQ(Rec) + ' x=' + WxlLQ(xRec));
    end;

    local procedure WxlLQ(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

codeunit 54465 "XQ WXL Cust Subscriber"
{
    // Layout Q: subscriber, Customer extension and codeunit all in XApp Q (it logs into XApp A's log).
    // It acts only for its own layouts; for every other layout and every other corpus test it does nothing.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "XA WXL Log";
    begin
        case Log.ModeFor('Q') of
            'b':
                begin
                    Customer.WxlValQ();
                    IsHandled := true;
                end;
            'bpw':
                begin
                    Customer.WxlValPwQ();
                    Customer.WxlReadXQ();
                    IsHandled := true;
                end;
            'bcw':
                begin
                    Customer.WxlValCwQ();
                    Customer.WxlReadXQ();
                    IsHandled := true;
                end;
        end;
    end;
}
