// Fixtures of the xRec layout probe (al-runner issue 6924, "LT WXL Layout Tests" in the main app,
// tests/al-language/table-objects/extensions/xrec-insert-delete/XRecLayoutTests.al): layouts A, AMainSub, AOtherSub, Split, Main
// and Q log here. Layout A: a Sales Line table extension and a Customer table extension with their codeunits, and a subscriber of
// OnBeforeVATRegistrationValidation, all in this app. The triggers and the subscriber do nothing unless the log names their layout.

codeunit 54420 "XA WXL Log"
{
    // The log of the layout probe. CurLayout names the one layout whose objects act; every other layout's trigger and
    // subscriber exits at once (and so does every other corpus test, which never sets a layout).
    SingleInstance = true;

    var
        Lines: List of [Text];
        CurLayout: Text;
        CurMode: Text;

    procedure Reset()
    begin
        Clear(Lines);
        CurLayout := '';
        CurMode := '';
    end;

    procedure SetMode(Layout: Text; NewMode: Text)
    begin
        CurLayout := Layout;
        CurMode := NewMode;
    end;

    procedure ModeFor(Layout: Text): Text
    begin
        if (CurLayout = '') or (Layout <> CurLayout) then
            exit('');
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

codeunit 54421 "XA WXL SL Reader"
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

codeunit 54422 "XA WXL Cust Reg"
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

tableextension 54423 "XA WXL SL Ext" extends "Sales Line"
{
    // Chain A of layout 'A': trigger -> local procedure -> HandleSalesLine (var xSalesLine) -> codeunit (by value),
    // then a second extension procedure with xRec.
    trigger OnInsert()
    begin
        WxlChainA('I');
    end;

    trigger OnModify()
    begin
        WxlChainA('M');
    end;

    trigger OnDelete()
    begin
        WxlChainA('D');
    end;

    local procedure WxlChainA(Kind: Text)
    var
        Log: Codeunit "XA WXL Log";
    begin
        if Log.ModeFor('A') = '' then
            exit;
        Log.Add(Kind + ' r=' + WxlLA(Rec));
        WxlHandleA(xRec, Quantity <> 0);
        WxlSecondA(xRec);
        if Log.ModeFor('A') = 'varchg' then
            Log.Add('T2 x=' + WxlLA(xRec) + ' r=' + WxlLA(Rec));
    end;

    procedure WxlHandleA(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXL Log";
        Reader: Codeunit "XA WXL SL Reader";
    begin
        case Log.ModeFor('A') of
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

    procedure WxlSecondA(var xSalesLine: Record "Sales Line")
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('Q x=' + WxlLA(xSalesLine));
    end;

    local procedure WxlLA(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

tableextension 54424 "XA WXL Cust Ext" extends Customer
{
    // Chain B: procedures without parameters that pass Rec and xRec as var arguments to a codeunit.
    procedure WxlValA()
    var
        Reg: Codeunit "XA WXL Cust Reg";
    begin
        Reg.ValidateRegistrationNo(Rec, xRec);
    end;

    // The procedure assigns a field of xRec first, then calls the codeunit, then reads xRec again.
    procedure WxlValPwA()
    var
        Reg: Codeunit "XA WXL Cust Reg";
        Log: Codeunit "XA WXL Log";
    begin
        xRec.Name := 'PW';
        Reg.ValidateRegistrationNo(Rec, xRec);
        Log.Add('E x=' + WxlLA(xRec));
    end;

    // The codeunit assigns a field of its var parameter xCustomer; the procedure reads xRec after the call.
    procedure WxlValCwA()
    var
        Reg: Codeunit "XA WXL Cust Reg";
        Log: Codeunit "XA WXL Log";
    begin
        Reg.ValidateAndAssign(Rec, xRec);
        Log.Add('E x=' + WxlLA(xRec));
    end;

    // A second procedure call on the same record: reads Rec and xRec.
    procedure WxlReadXA()
    var
        Log: Codeunit "XA WXL Log";
    begin
        Log.Add('F r=' + WxlLA(Rec) + ' x=' + WxlLA(xRec));
    end;

    local procedure WxlLA(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

codeunit 54425 "XA WXL Cust Subscriber"
{
    // Layout A: subscriber, Customer extension and codeunit all in XApp A.
    // It acts only for its own layouts; for every other layout and every other corpus test it does nothing.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "XA WXL Log";
    begin
        case Log.ModeFor('A') of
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
