// Test-app objects of the xRec layout probe (al-runner issue 6924), used by "LT WXL Layout Tests" (XRecLayoutTests.al).
// Layouts Main and Split: Sales Line and Customer table extensions and their codeunits in this app (Split: the codeunits of
// XApp A). The subscriber of OnBeforeVATRegistrationValidation serves the layouts Main, Split and AMainSub (it calls the Customer
// extension of XApp A). Every trigger and the subscriber do nothing unless the log "XA WXL Log" names their layout (every other
// corpus test).

codeunit 54400 "LT WXL SL Reader M"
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

codeunit 54401 "LT WXL Cust Reg M"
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

tableextension 54402 "LT WXL SL Ext M" extends "Sales Line"
{
    // Chain A of layout 'Main': trigger -> local procedure -> HandleSalesLine (var xSalesLine) -> codeunit (by value),
    // then a second extension procedure with xRec.
    trigger OnInsert()
    begin
        WxlChainM('I');
    end;

    trigger OnModify()
    begin
        WxlChainM('M');
    end;

    trigger OnDelete()
    begin
        WxlChainM('D');
    end;

    local procedure WxlChainM(Kind: Text)
    var
        Log: Codeunit "XA WXL Log";
    begin
        if Log.ModeFor('Main') = '' then
            exit;
        Log.Add(Kind + ' r=' + WxlLM(Rec));
        WxlHandleM(xRec, Quantity <> 0);
        WxlSecondM(xRec);
        if Log.ModeFor('Main') = 'varchg' then
            Log.Add('T2 x=' + WxlLM(xRec) + ' r=' + WxlLM(Rec));
    end;

    procedure WxlHandleM(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXL Log";
        Reader: Codeunit "LT WXL SL Reader M";
    begin
        case Log.ModeFor('Main') of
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

    procedure WxlSecondM(var xSalesLine: Record "Sales Line")
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('Q x=' + WxlLM(xSalesLine));
    end;

    local procedure WxlLM(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

tableextension 54403 "LT WXL SL Ext Split" extends "Sales Line"
{
    // Chain A of layout 'Split': trigger -> local procedure -> HandleSalesLine (var xSalesLine) -> codeunit (by value),
    // then a second extension procedure with xRec.
    trigger OnInsert()
    begin
        WxlChainSp('I');
    end;

    trigger OnModify()
    begin
        WxlChainSp('M');
    end;

    trigger OnDelete()
    begin
        WxlChainSp('D');
    end;

    local procedure WxlChainSp(Kind: Text)
    var
        Log: Codeunit "XA WXL Log";
    begin
        if Log.ModeFor('Split') = '' then
            exit;
        Log.Add(Kind + ' r=' + WxlLSp(Rec));
        WxlHandleSp(xRec, Quantity <> 0);
        WxlSecondSp(xRec);
        if Log.ModeFor('Split') = 'varchg' then
            Log.Add('T2 x=' + WxlLSp(xRec) + ' r=' + WxlLSp(Rec));
    end;

    procedure WxlHandleSp(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXL Log";
        Reader: Codeunit "XA WXL SL Reader";
    begin
        case Log.ModeFor('Split') of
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

    procedure WxlSecondSp(var xSalesLine: Record "Sales Line")
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('Q x=' + WxlLSp(xSalesLine));
    end;

    local procedure WxlLSp(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

tableextension 54404 "LT WXL Cust Ext M" extends Customer
{
    // Chain B: procedures without parameters that pass Rec and xRec as var arguments to a codeunit.
    procedure WxlValM()
    var
        Reg: Codeunit "LT WXL Cust Reg M";
    begin
        Reg.ValidateRegistrationNo(Rec, xRec);
    end;

    // The procedure assigns a field of xRec first, then calls the codeunit, then reads xRec again.
    procedure WxlValPwM()
    var
        Reg: Codeunit "LT WXL Cust Reg M";
        Log: Codeunit "XA WXL Log";
    begin
        xRec.Name := 'PW';
        Reg.ValidateRegistrationNo(Rec, xRec);
        Log.Add('E x=' + WxlLM(xRec));
    end;

    // The codeunit assigns a field of its var parameter xCustomer; the procedure reads xRec after the call.
    procedure WxlValCwM()
    var
        Reg: Codeunit "LT WXL Cust Reg M";
        Log: Codeunit "XA WXL Log";
    begin
        Reg.ValidateAndAssign(Rec, xRec);
        Log.Add('E x=' + WxlLM(xRec));
    end;

    // A second procedure call on the same record: reads Rec and xRec.
    procedure WxlReadXM()
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('F r=' + WxlLM(Rec) + ' x=' + WxlLM(xRec));
    end;

    local procedure WxlLM(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

tableextension 54405 "LT WXL Cust Ext Split" extends Customer
{
    // Chain B: procedures without parameters that pass Rec and xRec as var arguments to a codeunit.
    procedure WxlValSp()
    var
        Reg: Codeunit "XA WXL Cust Reg";
    begin
        Reg.ValidateRegistrationNo(Rec, xRec);
    end;

    // The procedure assigns a field of xRec first, then calls the codeunit, then reads xRec again.
    procedure WxlValPwSp()
    var
        Reg: Codeunit "XA WXL Cust Reg";
        Log: Codeunit "XA WXL Log";
    begin
        xRec.Name := 'PW';
        Reg.ValidateRegistrationNo(Rec, xRec);
        Log.Add('E x=' + WxlLSp(xRec));
    end;

    // The codeunit assigns a field of its var parameter xCustomer; the procedure reads xRec after the call.
    procedure WxlValCwSp()
    var
        Reg: Codeunit "XA WXL Cust Reg";
        Log: Codeunit "XA WXL Log";
    begin
        Reg.ValidateAndAssign(Rec, xRec);
        Log.Add('E x=' + WxlLSp(xRec));
    end;

    // A second procedure call on the same record: reads Rec and xRec.
    procedure WxlReadXSp()
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('F r=' + WxlLSp(Rec) + ' x=' + WxlLSp(xRec));
    end;

    local procedure WxlLSp(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

codeunit 54406 "LT WXL Cust Subscriber"
{
    // Layouts Main, Split and AMainSub: the subscriber in the test app.
    // It acts only for its own layouts; for every other layout and every other corpus test it does nothing.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "XA WXL Log";
    begin
        case Log.ModeFor('Main') of
            'b':
                begin
                    Customer.WxlValM();
                    IsHandled := true;
                end;
            'bpw':
                begin
                    Customer.WxlValPwM();
                    Customer.WxlReadXM();
                    IsHandled := true;
                end;
            'bcw':
                begin
                    Customer.WxlValCwM();
                    Customer.WxlReadXM();
                    IsHandled := true;
                end;
        end;
        case Log.ModeFor('Split') of
            'b':
                begin
                    Customer.WxlValSp();
                    IsHandled := true;
                end;
            'bpw':
                begin
                    Customer.WxlValPwSp();
                    Customer.WxlReadXSp();
                    IsHandled := true;
                end;
            'bcw':
                begin
                    Customer.WxlValCwSp();
                    Customer.WxlReadXSp();
                    IsHandled := true;
                end;
        end;
        case Log.ModeFor('AMainSub') of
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
