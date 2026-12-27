// Objects of the xRec-as-a-parameter probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecParam*Tests.al.
// BC versions: 27, 28, 29

tableextension 79208 "XRP S Ext" extends "XRP S Tbl"
{
    var
        Log: Codeunit "XRP S Log";

    trigger OnBeforeInsert()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.BI', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.BI');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.BI!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnInsert()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.I', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.I');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.I!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnAfterInsert()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.AI', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.AI');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.AI!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnBeforeDelete()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.BD', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.BD');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.BD!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnDelete()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.D', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.D');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.D!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnAfterDelete()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.AD', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.AD');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.AD!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnBeforeModify()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.BM', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.BM');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.BM!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnModify()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.M', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.M');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.M!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnAfterModify()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.AM', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.AM');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.AM!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnBeforeRename()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.BR', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.BR');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.BR!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnRename()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.R', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.R');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.R!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnAfterRename()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('E.AR', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('E.AR');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            3: Rec.EPVar(xRec);
            4: Rec.EPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
            11: Rec.ChVarVar(xRec);
            12: Rec.ChVarVar(xRec);
            13: Rec.ChVarVal(xRec);
            14: Rec.ChVarVal(xRec);
            15: Rec.ChValVar(xRec);
            16: Rec.ChValVar(xRec);
            17: Rec.ChValVal(xRec);
            18: Rec.ChValVal(xRec);
        end;
        if Route <> 0 then
            Log.Put('E.AR!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure EPVar(var X: Record "XRP S Tbl")
    begin
        Log.Put('e<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        V := 'rch';
        Kind := Kind::RCh;
        Log.Put('e=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        X.V := 'xch';
        X.Kind := X.Kind::XCh;
        Log.Put('e>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('ex', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure EPVal(X: Record "XRP S Tbl")
    begin
        Log.Put('e<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        V := 'rch';
        Kind := Kind::RCh;
        Log.Put('e=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        X.V := 'xch';
        X.Kind := X.Kind::XCh;
        Log.Put('e>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('ex', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure ChVarVar(var X: Record "XRP S Tbl")
    var
        Cu: Codeunit "XRP S Cu";
    begin
        Log.Put('h<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Cu.RaiseVar(Rec, X);
        Log.Put('h>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('hx', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure ChVarVal(var X: Record "XRP S Tbl")
    var
        Cu: Codeunit "XRP S Cu";
    begin
        Log.Put('h<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Cu.RaiseVal(Rec, X);
        Log.Put('h>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('hx', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure ChValVar(X: Record "XRP S Tbl")
    var
        Cu: Codeunit "XRP S Cu";
    begin
        Log.Put('h<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Cu.RaiseVar(Rec, X);
        Log.Put('h>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('hx', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure ChValVal(X: Record "XRP S Tbl")
    var
        Cu: Codeunit "XRP S Cu";
    begin
        Log.Put('h<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Cu.RaiseVal(Rec, X);
        Log.Put('h>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('hx', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure EPlain()
    begin
        V := 'epl';
        Kind := Kind::EPl;
    end;
}
