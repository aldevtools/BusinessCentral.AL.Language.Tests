// Fixtures for the xRec chain probe of al-runner issue 6924 (test codeunit "LT WXC Chain Tests" 54320 in the main app,
// tests/al-language/table-objects/extensions/xrec-insert-delete/XRecChainsTests.al).
// A Sales Line table extension whose OnInsert, OnModify and OnDelete pass xRec as a var argument to a procedure of the same
// extension, which hands it by value to a codeunit procedure, and then call a second extension procedure with xRec; a Customer
// table extension procedure without parameters that passes Rec and xRec as var arguments to a codeunit procedure.
// The triggers and procedures do nothing while the log's mode is empty (every other corpus test that inserts Sales Lines).
codeunit 54300 "XA WXC Log"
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

codeunit 54301 "XA WXC SL Reader"
{
    // The codeunit of chain A: the record comes in by value, Type is read first.
    procedure ReadSalesLine(xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXC Log";
    begin
        Log.Add('C x=' + L(xSalesLine) + ' flag=' + Format(Flag));
    end;

    procedure ReadAndChangeSalesLine(xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXC Log";
    begin
        Log.Add('C x=' + L(xSalesLine) + ' flag=' + Format(Flag));
        xSalesLine."Description 2" := 'CU';
        xSalesLine.Quantity := 99;
        Log.Add('C2 x=' + L(xSalesLine));
    end;

    local procedure L(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

tableextension 54302 "XA WXC SL Ext" extends "Sales Line"
{
    trigger OnInsert()
    begin
        ChainWxc('I');
    end;

    trigger OnModify()
    begin
        ChainWxc('M');
    end;

    trigger OnDelete()
    begin
        ChainWxc('D');
    end;

    local procedure ChainWxc(Kind: Text)
    var
        Log: Codeunit "XA WXC Log";
    begin
        if Log.Mode() = '' then
            exit;
        Log.Add(Kind + ' r=' + LWxc(Rec));
        HandleSalesLineWxc(xRec, Quantity <> 0);
        SecondSalesLineWxc(xRec);
        if Log.Mode() in ['cuchg', 'varchg'] then
            Log.Add('T2 x=' + LWxc(xRec) + ' r=' + LWxc(Rec));
    end;

    procedure HandleSalesLineWxc(var xSalesLine: Record "Sales Line"; Flag: Boolean)
    var
        Log: Codeunit "XA WXC Log";
        Reader: Codeunit "XA WXC SL Reader";
    begin
        case Log.Mode() of
            'cu':
                Reader.ReadSalesLine(xSalesLine, Flag);
            'var':
                Log.Add('P x=' + LWxc(xSalesLine) + ' flag=' + Format(Flag));
            'cuchg':
                begin
                    Reader.ReadAndChangeSalesLine(xSalesLine, Flag);
                    Log.Add('P x=' + LWxc(xSalesLine));
                end;
            'varchg':
                begin
                    xSalesLine."Description 2" := 'P';
                    xSalesLine.Quantity := 98;
                    Reader.ReadSalesLine(xSalesLine, Flag);
                end;
        end;
    end;

    procedure SecondSalesLineWxc(var xSalesLine: Record "Sales Line")
    var
        Log: Codeunit "XA WXC Log";
    begin
        Log.Add('Q x=' + LWxc(xSalesLine));
    end;

    local procedure LWxc(var SL: Record "Sales Line"): Text
    begin
        exit(Format(SL.Type) + '|' + Format(SL."Document No.") + '/' + Format(SL."Line No.") + '|' + SL."No." + '|' + Format(SL.Quantity) + '|' + SL."Description 2");
    end;
}

codeunit 54303 "XA WXC Cust Reg"
{
    // The codeunit of chain B: both records come in as var; the VAT numbers are compared first.
    procedure ValidateRegistrationNo(var Customer: Record Customer; var xCustomer: Record Customer)
    var
        Log: Codeunit "XA WXC Log";
        Same: Boolean;
    begin
        Same := Customer."VAT Registration No." = xCustomer."VAT Registration No.";
        Log.Add('C same=' + Format(Same) + ' r=' + L(Customer) + ' x=' + L(xCustomer));
    end;

    local procedure L(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}

tableextension 54304 "XA WXC Cust Ext" extends Customer
{
    procedure ValidateRegistrationNoWxc()
    var
        Reg: Codeunit "XA WXC Cust Reg";
    begin
        Reg.ValidateRegistrationNo(Rec, xRec);
    end;

    procedure ReadXRecWxc()
    var
        Log: Codeunit "XA WXC Log";
    begin
        Log.Add('E r=' + LWxc(Rec) + ' x=' + LWxc(xRec));
    end;

    local procedure LWxc(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;
}
