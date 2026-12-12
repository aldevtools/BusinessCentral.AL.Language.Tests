// Objects of the xRec-after-record-methods probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecRecMethods*Tests.al.
// BC versions: 27, 28, 29

table 78936 "XRT O3 Tbl"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
        field(2; V; Text[30]) { }
        field(3; W; Text[30])
        {
            trigger OnValidate()
            begin
                Log.Put('T.VW', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
            end;
        }
        field(4; F; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("XRT O3 Tbl" where(K = field(K)));
        }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "XRT O3 Log";

    trigger OnInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('T.I', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('T.I');
        case Act of
            2: Rec.Validate(V, 'val');
            3: Rec.Validate(W, 'vlw');
            4: Rec.V := 'asg';
            5: if Rec.Get(Rec.K) then;
            6: if Rec.Find() then;
            7: Rec.SetRange(V, 'flt');
            8: if Rec.Modify() then;
            9: if Rec.Modify(true) then;
            10: Rec.CalcFields(F);
            11: Rec.TestField(K);
            12: Rec.Init();
            13: begin Src.K := 'SRC'; Src.V := 'trf'; Src.W := 'trf'; Rec.TransferFields(Src, false); end;
            14: Rec.TouchTab();
            15: TouchTab();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.ChainNone();
            25: Rec.ChainEv();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('T.I!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('T.D', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('T.D');
        case Act of
            2: Rec.Validate(V, 'val');
            3: Rec.Validate(W, 'vlw');
            4: Rec.V := 'asg';
            5: if Rec.Get(Rec.K) then;
            6: if Rec.Find() then;
            7: Rec.SetRange(V, 'flt');
            8: if Rec.Modify() then;
            9: if Rec.Modify(true) then;
            10: Rec.CalcFields(F);
            11: Rec.TestField(K);
            12: Rec.Init();
            13: begin Src.K := 'SRC'; Src.V := 'trf'; Src.W := 'trf'; Rec.TransferFields(Src, false); end;
            14: Rec.TouchTab();
            15: TouchTab();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.ChainNone();
            25: Rec.ChainEv();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('T.D!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('T.M', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('T.M');
        case Act of
            2: Rec.Validate(V, 'val');
            3: Rec.Validate(W, 'vlw');
            4: Rec.V := 'asg';
            5: if Rec.Get(Rec.K) then;
            6: if Rec.Find() then;
            7: Rec.SetRange(V, 'flt');
            8: if Rec.Modify() then;
            9: if Rec.Modify(true) then;
            10: Rec.CalcFields(F);
            11: Rec.TestField(K);
            12: Rec.Init();
            13: begin Src.K := 'SRC'; Src.V := 'trf'; Src.W := 'trf'; Rec.TransferFields(Src, false); end;
            14: Rec.TouchTab();
            15: TouchTab();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.ChainNone();
            25: Rec.ChainEv();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('T.M!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('T.R', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('T.R');
        case Act of
            2: Rec.Validate(V, 'val');
            3: Rec.Validate(W, 'vlw');
            4: Rec.V := 'asg';
            5: if Rec.Get(Rec.K) then;
            6: if Rec.Find() then;
            7: Rec.SetRange(V, 'flt');
            8: if Rec.Modify() then;
            9: if Rec.Modify(true) then;
            10: Rec.CalcFields(F);
            11: Rec.TestField(K);
            12: Rec.Init();
            13: begin Src.K := 'SRC'; Src.V := 'trf'; Src.W := 'trf'; Rec.TransferFields(Src, false); end;
            14: Rec.TouchTab();
            15: TouchTab();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.ChainNone();
            25: Rec.ChainEv();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('T.R!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure TouchTab()
    begin
        V := 'tpr';
        Log.Put('P', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure ChainNone()
    var
        Doer: Codeunit "XRT O3 Doer";
    begin
        Doer.RunNone(Rec);
        Log.Put('PC', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure ChainEv()
    var
        Doer: Codeunit "XRT O3 Doer";
    begin
        Doer.RunEv(Rec);
        Log.Put('PC', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
}

// singleinstance-shared-on-purpose: the test codeunits of this set split by operation (BC 27 reports at most 500 tests per codeunit); every test starts with Log.Reset, so no state carries from one test to the next.
codeunit 78937 "XRT O3 Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Pos: Text;
        Act: Integer;
        Taken: Boolean;

    procedure Reset(NewPos: Text; NewAct: Integer)
    begin
        Lines := '';
        Pos := NewPos;
        Act := NewAct;
        Taken := false;
    end;

    procedure Take(Tag: Text): Integer
    begin
        if Taken or (Tag <> Pos) then
            exit(0);
        Taken := true;
        exit(Act);
    end;

    procedure CurAct(): Integer
    begin
        exit(Act);
    end;

    procedure Fmt(K: Code[20]; V: Text; W: Text; F: Boolean; Filters: Text): Text
    var
        Res: Text;
    begin
        Res := K + ',' + V + ',' + W + ',' + Format(F);
        if Filters <> '' then
            Res += ',{' + Filters + '}';
        exit(Res);
    end;

    procedure Put(Tag: Text; X: Text; R: Text)
    begin
        Add(Tag + ' x=' + X + ' r=' + R);
    end;

    procedure Add(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ; ';
        Lines += Line;
    end;

    procedure Dump(): Text
    begin
        exit(Lines);
    end;
}

codeunit 78938 "XRT O3 Doer"
{
    var
        Log: Codeunit "XRT O3 Log";

    procedure RunNone(var R: Record "XRT O3 Tbl")
    begin
        OnTouchNone(R);
    end;

    procedure RunVar(var R: Record "XRT O3 Tbl")
    begin
        R.V := 'cuv';
        Log.Add('CV r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;

    procedure RunVal(R: Record "XRT O3 Tbl")
    begin
        R.V := 'cvl';
        Log.Add('CL r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;

    procedure RunEv(var R: Record "XRT O3 Tbl")
    begin
        OnTouch(R);
    end;

    procedure RunEvVal(var R: Record "XRT O3 Tbl")
    begin
        OnTouchVal(R);
        Log.Add('CE r=' + Log.Fmt(R.K, R.V, R.W, R.F, R.GetFilters()));
    end;

    procedure RunMan(var R: Record "XRT O3 Tbl")
    begin
        OnTouchManual(R);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTouchNone(var R: Record "XRT O3 Tbl")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTouch(var R: Record "XRT O3 Tbl")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTouchVal(R: Record "XRT O3 Tbl")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTouchManual(var R: Record "XRT O3 Tbl")
    begin
    end;
}
