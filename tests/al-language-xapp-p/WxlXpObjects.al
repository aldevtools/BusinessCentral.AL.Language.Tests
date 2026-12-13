// Layout P of the xRec layout probe (al-runner issue 6924, XRecLayoutTests.al in the main app).

codeunit 54440 "XP WXL Log"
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

codeunit 54441 "XP WXL SL Reader"
{
    // Chain A: the record comes in by value; Type is read first.
    procedure ReadSalesLine(xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XP WXL Log";
    begin
        Log.Add('C x=' + L(xSalesLine) + ' flag=' + Format(Flag));
    end;

    local procedure L(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

codeunit 54442 "XP WXL Cust Reg"
{
    // Chain B: both records come in as var; the VAT numbers are compared first.
    procedure ValidateRegistrationNo(var Customer: Record Customer; var xCustomer: Record Customer)
    var
        Log: Codeunit "XP WXL Log";
        Same: Boolean;
    begin
        Same := Customer."VAT Registration No." = xCustomer."VAT Registration No.";
        Log.Add('C same=' + Format(Same) + ' r=' + L(Customer) + ' x=' + L(xCustomer));
    end;

    // The same read, then an assignment to the var parameter xCustomer.
    procedure ValidateAndAssign(var Customer: Record Customer; var xCustomer: Record Customer)
    var
        Log: Codeunit "XP WXL Log";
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

tableextension 54443 "XP WXL SL Ext" extends "Sales Line"
{
    // Chain A of layout 'P': trigger -> local procedure -> HandleSalesLine (var xSalesLine) -> codeunit (by value),
    // then a second extension procedure with xRec.
    trigger OnInsert()
    begin
        WxlChainP('I');
    end;

    trigger OnModify()
    begin
        WxlChainP('M');
    end;

    trigger OnDelete()
    begin
        WxlChainP('D');
    end;

    local procedure WxlChainP(Kind: Text)
    var
        Log: Codeunit "XP WXL Log";
    begin
        if Log.ModeFor('P') = '' then
            exit;
        Log.Add(Kind + ' r=' + WxlLP(Rec));
        WxlHandleP(xRec, Quantity <> 0);
        WxlSecondP(xRec);
        if Log.ModeFor('P') = 'varchg' then
            Log.Add('T2 x=' + WxlLP(xRec) + ' r=' + WxlLP(Rec));
    end;

    procedure WxlHandleP(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XP WXL Log";
        Reader: Codeunit "XP WXL SL Reader";
    begin
        case Log.ModeFor('P') of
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

    procedure WxlSecondP(var xSalesLine: Record "Sales Line")
    var
        Log: Codeunit "XP WXL Log";
    begin
        Log.Add('Q x=' + WxlLP(xSalesLine));
    end;

    local procedure WxlLP(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

tableextension 54444 "XP WXL Cust Ext" extends Customer
{
    // Chain B: procedures without parameters that pass Rec and xRec as var arguments to a codeunit.
    procedure WxlValP()
    var
        Reg: Codeunit "XP WXL Cust Reg";
    begin
        Reg.ValidateRegistrationNo(Rec, xRec);
    end;

    // The procedure assigns a field of xRec first, then calls the codeunit, then reads xRec again.
    procedure WxlValPwP()
    var
        Reg: Codeunit "XP WXL Cust Reg";
        Log: Codeunit "XP WXL Log";
    begin
        xRec.Name := 'PW';
        Reg.ValidateRegistrationNo(Rec, xRec);
        Log.Add('E x=' + WxlLP(xRec));
    end;

    // The codeunit assigns a field of its var parameter xCustomer; the procedure reads xRec after the call.
    procedure WxlValCwP()
    var
        Reg: Codeunit "XP WXL Cust Reg";
        Log: Codeunit "XP WXL Log";
    begin
        Reg.ValidateAndAssign(Rec, xRec);
        Log.Add('E x=' + WxlLP(xRec));
    end;

    // A second procedure call on the same record: reads Rec and xRec.
    procedure WxlReadXP()
    var
        Log: Codeunit "XP WXL Log";
    begin
        Log.Add('F r=' + WxlLP(Rec) + ' x=' + WxlLP(xRec));
    end;

    local procedure WxlLP(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

codeunit 54445 "XP WXL Cust Subscriber"
{
    // Layout P: subscriber, Customer extension and codeunit all in XApp P.
    // It acts only for its own layouts; for every other layout and every other corpus test it does nothing.
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnBeforeVATRegistrationValidation', '', false, false)]
    local procedure OnBeforeVATRegistrationValidation(var Customer: Record Customer; var IsHandled: Boolean)
    var
        Log: Codeunit "XP WXL Log";
    begin
        case Log.ModeFor('P') of
            'b':
                begin
                    Customer.WxlValP();
                    IsHandled := true;
                end;
            'bpw':
                begin
                    Customer.WxlValPwP();
                    Customer.WxlReadXP();
                    IsHandled := true;
                end;
            'bcw':
                begin
                    Customer.WxlValCwP();
                    Customer.WxlReadXP();
                    IsHandled := true;
                end;
        end;
    end;
}

codeunit 54446 "XP WXL Bridge"
{
    // The test app does not depend on XApp P (its dependency list is asserted elsewhere), so the tests reach P's log
    // through Codeunit.Run with a temporary Name/Value Buffer: Name 'reset', 'mode' (Value = the mode) or 'dump' (the log
    // lines come back as rows, ID = line number).
    TableNo = "Name/Value Buffer";

    trigger OnRun()
    var
        Log: Codeunit "XP WXL Log";
        i: Integer;
    begin
        case Rec.Name of
            'reset':
                Log.Reset();
            'mode':
                if Rec.Value = '' then
                    Log.SetMode('', '')
                else
                    Log.SetMode('P', Rec.Value);
            'dump':
                begin
                    Rec.DeleteAll();
                    for i := 1 to Log.Count() do begin
                        Rec.Init();
                        Rec.ID := i;
                        Rec.Name := 'line';
                        Rec.Value := CopyStr(Log.Line(i), 1, MaxStrLen(Rec.Value));
                        Rec.Insert();
                    end;
                end;
        end;
    end;
}
