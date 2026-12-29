// Objects of the xRec-after-record-methods probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecRecMethods*Tests.al.
// BC versions: 27, 28, 29

tableextension 78942 "XRT O3 Ext1" extends "XRT O3 Tbl"
{
    var
        Log: Codeunit "XRT O3 Log";

    trigger OnBeforeInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.BI', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.BI');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.BI!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.I', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.I');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.I!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.AI', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.AI');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.AI!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnBeforeDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.BD', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.BD');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.BD!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.D', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.D');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.D!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.AD', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.AD');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.AD!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnBeforeModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.BM', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.BM');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.BM!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.M', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.M');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.M!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.AM', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.AM');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.AM!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnBeforeRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.BR', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.BR');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.BR!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.R', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.R');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.R!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E1.AR', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E1.AR');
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
            14: Rec.XTouch1();
            15: XTouch1();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone1();
            25: Rec.XChainEv1();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E1.AR!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure XTouch1()
    begin
        V := 'xpr';
        Log.Put('XP1', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure XChainNone1()
    var
        Doer: Codeunit "XRT O3 Doer";
    begin
        Doer.RunNone(Rec);
        Log.Put('XC1', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure XChainEv1()
    var
        Doer: Codeunit "XRT O3 Doer";
    begin
        Doer.RunEv(Rec);
        Log.Put('XC1', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
}
