// Objects of the xRec var-parameter and field probe (al-runner issue 6924); tests in XRecVarFieldsTests.al.
// BC versions: 27, 28, 29

table 79260 "XVF Tbl"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
        key(VK; V) { }
    }

    var
        Log: Codeunit "XVF Log";

    trigger OnInsert()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log.Put('T.I', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log.Take('T.I');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            40:
                begin
                    Rec.TPVar(xRec);
                end;
        end;
        if Route <> 0 then
            Log.Put('T.I!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnDelete()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log.Put('T.D', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log.Take('T.D');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            40:
                begin
                    Rec.TPVar(xRec);
                end;
        end;
        if Route <> 0 then
            Log.Put('T.D!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnModify()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log.Put('T.M', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log.Take('T.M');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            40:
                begin
                    Rec.TPVar(xRec);
                end;
        end;
        if Route <> 0 then
            Log.Put('T.M!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnRename()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log.Put('T.R', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log.Take('T.R');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            40:
                begin
                    Rec.TPVar(xRec);
                end;
        end;
        if Route <> 0 then
            Log.Put('T.R!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure ReadX()
    begin
        Log.Put('tp', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure WriteX()
    begin
        xRec.V := 'pw';
        Log.Put('tw', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure PassX()
    begin
        Log.Put('p1<', xRec.K, xRec.V, Rec.K, Rec.V);
        Rec.TakeVar(xRec);
        Log.Put('p1>', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure TakeVar(var X: Record "XVF Tbl")
    begin
        Log.Put('p2<', X.K, X.V, Rec.K, Rec.V);
        Log.Put('p2x<', xRec.K, xRec.V, Rec.K, Rec.V);
        X.V := 'bw';
        Log.Put('p2>', X.K, X.V, Rec.K, Rec.V);
        Log.Put('p2x>', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure TPVar(var X: Record "XVF Tbl")
    begin
        Log.Put('t<', X.K, X.V, Rec.K, Rec.V);
        V := 'rch';
        Log.Put('t=', X.K, X.V, Rec.K, Rec.V);
        X.V := 'xch';
        Log.Put('t>', X.K, X.V, Rec.K, Rec.V);
        Log.Put('tx', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

}

tableextension 79261 "XVF Tbl Ext" extends "XVF Tbl"
{
    var
        Log2: Codeunit "XVF Log";

    trigger OnBeforeInsert()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.BI', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.BI');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.BI!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnInsert()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.OI', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.OI');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.OI!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterInsert()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.AI', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.AI');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.AI!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnBeforeDelete()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.BD', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.BD');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.BD!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnDelete()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.OD', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.OD');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.OD!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterDelete()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.AD', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.AD');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.AD!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnBeforeModify()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.BM', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.BM');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.BM!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnModify()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.OM', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.OM');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.OM!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterModify()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.AM', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.AM');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.AM!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnBeforeRename()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.BR', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.BR');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.BR!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnRename()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.OR', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.OR');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.OR!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterRename()
    var
        Cu: Codeunit "XVF Cu";
        Other: Record "XVF Tbl";
        Route: Integer;
    begin
        Log2.Put('E.AR', xRec.K, xRec.V, Rec.K, Rec.V);
        Route := Log2.Take('E.AR');
        case Route of
            1:
                begin
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            2:
                begin
                    Cu.WriteVar(Rec, xRec);
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            3:
                begin
                    Rec.ReadX();
                    xRec.V := 'xw';
                    Rec.ReadX();
                    Rec.EReadX();
                end;
            4:
                begin
                    Rec.WriteX();
                end;
            5:
                begin
                    Rec.EWriteX();
                end;
            6:
                begin
                    Rec.PassX();
                end;
            7:
                begin
                    Rec.EPassX();
                end;
            20:
                begin
                    Rec.V := 'rv';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            21:
                begin
                    Rec.V := 'rv';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            22:
                begin
                    Rec.V := 'rv';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            23:
                begin
                    Rec.V := 'rv';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            24:
                begin
                    Rec.V := 'rv';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            25:
                begin
                    Rec.V := 'rv';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            30:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            31:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetCurrentKey(V);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            32:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.Reset();
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            33:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.FilterGroup(2);
                    Rec.SetRange(V, 'a');
                    Rec.FilterGroup(0);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            34:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Rec.SetFilter(V, 's*');
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            35:
                begin
                    Rec.V := 'rv';
                    xRec.V := 'xw';
                    Other.SetRange(K, 'K1');
                    Rec.CopyFilters(Other);
                    Log2.Put('f', xRec.K, xRec.V, Rec.K, Rec.V);
                end;
            41:
                begin
                    Rec.EPVar(xRec);
                end;
            42:
                begin
                    Rec.EChain(xRec, true);
                end;
            43:
                begin
                    Rec.EChain(xRec, false);
                end;
        end;
        if Route <> 0 then
            Log2.Put('E.AR!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure EReadX()
    begin
        Log2.Put('ep', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure EWriteX()
    begin
        xRec.V := 'qw';
        Log2.Put('ew', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure EPassX()
    begin
        Log2.Put('q1<', xRec.K, xRec.V, Rec.K, Rec.V);
        Rec.TakeVar(xRec);
        Log2.Put('q1>', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure EPVar(var X: Record "XVF Tbl")
    begin
        Log2.Put('e<', X.K, X.V, Rec.K, Rec.V);
        V := 'rch';
        Log2.Put('e=', X.K, X.V, Rec.K, Rec.V);
        X.V := 'xch';
        Log2.Put('e>', X.K, X.V, Rec.K, Rec.V);
        Log2.Put('ex', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure EChain(var X: Record "XVF Tbl"; Change: Boolean)
    var
        Cu: Codeunit "XVF Cu";
    begin
        Log2.Put('h<', X.K, X.V, Rec.K, Rec.V);
        Cu.Raise(Rec, X, Change);
        Log2.Put('h>', X.K, X.V, Rec.K, Rec.V);
        Log2.Put('hx', xRec.K, xRec.V, Rec.K, Rec.V);
    end;
}

codeunit 79263 "XVF Cu"
{
    procedure WriteVar(var R: Record "XVF Tbl"; var X: Record "XVF Tbl")
    var
        Log: Codeunit "XVF Log";
    begin
        Log.Put('c<', X.K, X.V, R.K, R.V);
        X.V := 'cw';
        Log.Put('c>', X.K, X.V, R.K, R.V);
    end;

    procedure Raise(var R: Record "XVF Tbl"; var X: Record "XVF Tbl"; Change: Boolean)
    var
        Log: Codeunit "XVF Log";
    begin
        Log.Put('r<', X.K, X.V, R.K, R.V);
        OnRaise(R, X, Change);
        Log.Put('r>', X.K, X.V, R.K, R.V);
    end;

    [IntegrationEvent(false, false)]
    procedure OnRaise(var R: Record "XVF Tbl"; var X: Record "XVF Tbl"; Change: Boolean)
    begin
    end;
}

codeunit 79265 "XVF Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XVF Cu", 'OnRaise', '', false, false)]
    local procedure HandleRaise(var R: Record "XVF Tbl"; var X: Record "XVF Tbl"; Change: Boolean)
    var
        Log: Codeunit "XVF Log";
    begin
        Log.Put('s<', X.K, X.V, R.K, R.V);
        if not Change then
            exit;
        R.V := 'sub';
        Log.Put('s=', X.K, X.V, R.K, R.V);
        X.V := 'sxc';
        Log.Put('s>', X.K, X.V, R.K, R.V);
    end;
}

codeunit 79262 "XVF Log"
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

    procedure Put(Tag: Text; XK: Code[20]; XV: Text; RK: Code[20]; RV: Text)
    begin
        if Lines <> '' then
            Lines += ' ; ';
        Lines += Tag + ' x=' + XK + ',' + XV + ' r=' + RK + ',' + RV;
    end;

    procedure Dump(): Text
    begin
        exit(Lines);
    end;
}
