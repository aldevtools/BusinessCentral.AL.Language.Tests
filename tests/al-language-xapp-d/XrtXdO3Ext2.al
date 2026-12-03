// Objects of the xRec-after-record-methods probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecRecMethods*Tests.al.
// BC versions: 27, 28, 29

tableextension 78945 "XRT O3 Ext2" extends "XRT O3 Tbl"
{
    var
        Log: Codeunit "XRT O3 Log";

    trigger OnBeforeInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.BI', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.BI');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.BI!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.I', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.I');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.I!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterInsert()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.AI', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.AI');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.AI!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnBeforeDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.BD', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.BD');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.BD!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.D', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.D');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.D!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterDelete()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.AD', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.AD');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.AD!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnBeforeModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.BM', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.BM');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.BM!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.M', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.M');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.M!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterModify()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.AM', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.AM');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.AM!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnBeforeRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.BR', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.BR');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.BR!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.R', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.R');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.R!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
    trigger OnAfterRename()
    var
        Src: Record "XRT O3 Tbl";
        Doer: Codeunit "XRT O3 Doer";
        Act: Integer;
    begin
        Log.Put('E2.AR', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
        Act := Log.Take('E2.AR');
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
            14: Rec.XTouch2();
            15: XTouch2();
            16: Rec.TouchTab();
            17: Doer.RunNone(Rec);
            18: Doer.RunVar(Rec);
            19: Doer.RunVal(Rec);
            20: Doer.RunEv(Rec);
            21: Doer.RunEv(Rec);
            22: Doer.RunEvVal(Rec);
            23: Doer.RunMan(Rec);
            24: Rec.XChainNone2();
            25: Rec.XChainEv2();
            26: begin Rec.V := 'avw'; Rec.Validate(W, 'vlw'); end;
            27: begin Rec.V := 'amt'; if Rec.Modify(true) then; end;
        end;
        if Act <> 0 then
            Log.Put('E2.AR!', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure XTouch2()
    begin
        V := 'xpr';
        Log.Put('XP2', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure XChainNone2()
    var
        Doer: Codeunit "XRT O3 Doer";
    begin
        Doer.RunNone(Rec);
        Log.Put('XC2', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;

    procedure XChainEv2()
    var
        Doer: Codeunit "XRT O3 Doer";
    begin
        Doer.RunEv(Rec);
        Log.Put('XC2', Log.Fmt(xRec.K, xRec.V, xRec.W, xRec.F, xRec.GetFilters()), Log.Fmt(Rec.K, Rec.V, Rec.W, Rec.F, Rec.GetFilters()));
    end;
}
