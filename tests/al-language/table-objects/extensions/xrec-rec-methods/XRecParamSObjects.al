// Objects of the xRec-as-a-parameter probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecParam*Tests.al.
// BC versions: 27, 28, 29

table 79206 "XRP S Tbl"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
        field(3; Kind; Option) { OptionMembers = " ",Sto,Buf,RCh,XCh,SCh,SXc,EPl; }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "XRP S Log";

    trigger OnInsert()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('T.I', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('T.I');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
        end;
        if Route <> 0 then
            Log.Put('T.I!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnDelete()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('T.D', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('T.D');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
        end;
        if Route <> 0 then
            Log.Put('T.D!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnModify()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('T.M', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('T.M');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
        end;
        if Route <> 0 then
            Log.Put('T.M!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
    trigger OnRename()
    var
        Cu: Codeunit "XRP S Cu";
        Route: Integer;
    begin
        Log.Put('T.R', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Route := Log.Take('T.R');
        case Route of
            1: Rec.TPVar(xRec);
            2: Rec.TPVal(xRec);
            5: Cu.RunVar(Rec, xRec);
            6: Cu.RunVal(Rec, xRec);
            7: Cu.RaiseVar(Rec, xRec);
            8: Cu.RaiseVar(Rec, xRec);
            9: Cu.RaiseVal(Rec, xRec);
            10: Cu.RaiseVal(Rec, xRec);
        end;
        if Route <> 0 then
            Log.Put('T.R!', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure TPVar(var X: Record "XRP S Tbl")
    begin
        Log.Put('t<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        V := 'rch';
        Kind := Kind::RCh;
        Log.Put('t=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        X.V := 'xch';
        X.Kind := X.Kind::XCh;
        Log.Put('t>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('tx', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;

    procedure TPVal(X: Record "XRP S Tbl")
    begin
        Log.Put('t<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        V := 'rch';
        Kind := Kind::RCh;
        Log.Put('t=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        X.V := 'xch';
        X.Kind := X.Kind::XCh;
        Log.Put('t>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
        Log.Put('tx', Log.Fmt(xRec.K, xRec.V, xRec.Kind), Log.Fmt(Rec.K, Rec.V, Rec.Kind));
    end;
}

codeunit 79207 "XRP S Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Pos: Text;
        Route: Integer;
        Taken: Boolean;

    procedure Reset(NewPos: Text; NewRoute: Integer)
    begin
        Lines := '';
        Pos := NewPos;
        Route := NewRoute;
        Taken := false;
    end;

    procedure Take(Tag: Text): Integer
    begin
        if Taken or (Tag <> Pos) then
            exit(0);
        Taken := true;
        exit(Route);
    end;

    procedure SubChanges(): Boolean
    begin
        exit(Route mod 2 = 0);
    end;

    procedure Fmt(K: Code[20]; V: Text; Kind: Option): Text
    begin
        exit(K + ',' + V + ',' + Format(Kind));
    end;

    procedure Put(Tag: Text; X: Text; R: Text)
    begin
        if Lines <> '' then
            Lines += ' ; ';
        Lines += Tag + ' x=' + X + ' r=' + R;
    end;

    procedure Dump(): Text
    begin
        exit(Lines);
    end;
}
