// Objects of the xRec var-parameter sinks and reads probe (al-runner issue 10290); the cells and facts are in the header of
// XRecVarSinksTests.al, which holds the tests.
// BC versions: 27, 28, 29

table 79239 "XVS Tbl"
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
    }

    var
        Log: Codeunit "XVS Log";

    trigger OnInsert()
    begin
        Log.Put('T.I', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('T.I') of
            1:
                Rec.PSetRec(xRec);
            2:
                Rec.PSetRecClean(xRec);
            3:
                Rec.PSetRecNamed(xRec);
            4:
                Rec.PSetView(xRec);
            5:
                Rec.PSetViewClean(xRec);
            6:
                Rec.PSetRecView(xRec);
            7:
                Rec.PSetRecViewClean(xRec);
            8:
                Rec.PRunV(xRec);
            9:
                Rec.PRunK(xRec);
            10:
                Rec.PRunClean(xRec);
            11:
                Rec.PFpb(xRec);
            12:
                Rec.PFpbClean(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            16:
                Rec.PCpyOutNo(xRec);
            17:
                Rec.PTfOutRd(xRec);
            18:
                Rec.PTfOutNo(xRec);
            19:
                Rec.PAsgIn(xRec);
            20:
                Rec.PCpyIn(xRec);
            21:
                Rec.PTfIn(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            24:
                Rec.PNamedParam(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('T.I!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnDelete()
    begin
        Log.Put('T.D', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('T.D') of
            1:
                Rec.PSetRec(xRec);
            2:
                Rec.PSetRecClean(xRec);
            3:
                Rec.PSetRecNamed(xRec);
            4:
                Rec.PSetView(xRec);
            5:
                Rec.PSetViewClean(xRec);
            6:
                Rec.PSetRecView(xRec);
            7:
                Rec.PSetRecViewClean(xRec);
            8:
                Rec.PRunV(xRec);
            9:
                Rec.PRunK(xRec);
            10:
                Rec.PRunClean(xRec);
            11:
                Rec.PFpb(xRec);
            12:
                Rec.PFpbClean(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            16:
                Rec.PCpyOutNo(xRec);
            17:
                Rec.PTfOutRd(xRec);
            18:
                Rec.PTfOutNo(xRec);
            19:
                Rec.PAsgIn(xRec);
            20:
                Rec.PCpyIn(xRec);
            21:
                Rec.PTfIn(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            24:
                Rec.PNamedParam(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('T.D!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnModify()
    begin
        Log.Put('T.M', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('T.M') of
            1:
                Rec.PSetRec(xRec);
            2:
                Rec.PSetRecClean(xRec);
            3:
                Rec.PSetRecNamed(xRec);
            4:
                Rec.PSetView(xRec);
            5:
                Rec.PSetViewClean(xRec);
            6:
                Rec.PSetRecView(xRec);
            7:
                Rec.PSetRecViewClean(xRec);
            8:
                Rec.PRunV(xRec);
            9:
                Rec.PRunK(xRec);
            10:
                Rec.PRunClean(xRec);
            11:
                Rec.PFpb(xRec);
            12:
                Rec.PFpbClean(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            16:
                Rec.PCpyOutNo(xRec);
            17:
                Rec.PTfOutRd(xRec);
            18:
                Rec.PTfOutNo(xRec);
            19:
                Rec.PAsgIn(xRec);
            20:
                Rec.PCpyIn(xRec);
            21:
                Rec.PTfIn(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            24:
                Rec.PNamedParam(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('T.M!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnRename()
    begin
        Log.Put('T.R', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('T.R') of
            1:
                Rec.PSetRec(xRec);
            2:
                Rec.PSetRecClean(xRec);
            3:
                Rec.PSetRecNamed(xRec);
            4:
                Rec.PSetView(xRec);
            5:
                Rec.PSetViewClean(xRec);
            6:
                Rec.PSetRecView(xRec);
            7:
                Rec.PSetRecViewClean(xRec);
            8:
                Rec.PRunV(xRec);
            9:
                Rec.PRunK(xRec);
            10:
                Rec.PRunClean(xRec);
            11:
                Rec.PFpb(xRec);
            12:
                Rec.PFpbClean(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            16:
                Rec.PCpyOutNo(xRec);
            17:
                Rec.PTfOutRd(xRec);
            18:
                Rec.PTfOutNo(xRec);
            19:
                Rec.PAsgIn(xRec);
            20:
                Rec.PCpyIn(xRec);
            21:
                Rec.PTfIn(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            24:
                Rec.PNamedParam(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('T.R!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    procedure PSetRec(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        X.V := 'xch';
        P.SetRecord(xRec);
        Log.Add('pg ' + P.GetKV());
    end;

    procedure PSetRecClean(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        P.SetRecord(xRec);
        Log.Add('pg ' + P.GetKV());
    end;

    procedure PSetRecNamed(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        xRec.V := 'xch';
        P.SetRecord(X);
        Log.Add('pg ' + P.GetKV());
    end;

    procedure PSetView(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        X.V := 'xch';
        X.SetRange(V, 'xf');
        P.SetTableView(xRec);
        Log.Add('pt ' + P.GetView() + ' ' + P.GetKV());
    end;

    procedure PSetViewClean(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        P.SetTableView(xRec);
        Log.Add('pt ' + P.GetView() + ' ' + P.GetKV());
    end;

    procedure PSetRecView(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        X.V := 'xch';
        X.SetRange(V, 'xf');
        P.SetRecord(xRec);
        P.SetTableView(xRec);
        Log.Add('pb ' + P.GetView() + ' ' + P.GetKV());
    end;

    procedure PSetRecViewClean(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        P.SetRecord(xRec);
        P.SetTableView(xRec);
        Log.Add('pb ' + P.GetView() + ' ' + P.GetKV());
    end;

    procedure PRunV(var X: Record "XVS Tbl")
    begin
        X.V := 'xch';
        Page.Run(Page::"XVS Card", xRec);
    end;

    procedure PRunK(var X: Record "XVS Tbl")
    begin
        X.K := 'B';
        Page.Run(Page::"XVS Card", xRec);
    end;

    procedure PRunClean(var X: Record "XVS Tbl")
    begin
        Page.Run(Page::"XVS Card", xRec);
    end;

    procedure PFpb(var X: Record "XVS Tbl")
    var
        F: FilterPageBuilder;
    begin
        X.V := 'xch';
        X.SetRange(V, 'xf');
        F.AddRecord('T', xRec);
        Log.Add('fp ' + F.GetView('T', false));
    end;

    procedure PFpbClean(var X: Record "XVS Tbl")
    var
        F: FilterPageBuilder;
    begin
        F.AddRecord('T', xRec);
        Log.Add('fp ' + F.GetView('T', false));
    end;

    procedure PAsgOutRd(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        X.V := 'xch';
        Tmp := xRec;
        Log.Add('c ' + Tmp.K + ',' + Tmp.V);
    end;

    procedure PAsgOutNo(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        X.V := 'xch';
        Tmp := xRec;
    end;

    procedure PCpyOutRd(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        X.V := 'xch';
        Tmp.Copy(xRec);
        Log.Add('c ' + Tmp.K + ',' + Tmp.V);
    end;

    procedure PCpyOutNo(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        X.V := 'xch';
        Tmp.Copy(xRec);
    end;

    procedure PTfOutRd(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        X.V := 'xch';
        Tmp.TransferFields(xRec);
        Log.Add('c ' + Tmp.K + ',' + Tmp.V);
    end;

    procedure PTfOutNo(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        X.V := 'xch';
        Tmp.TransferFields(xRec);
    end;

    procedure PAsgIn(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        Tmp := Rec;
        Tmp.V := 'asg';
        X := Tmp;
        Log.Add('p ' + xRec.K + ',' + xRec.V);
    end;

    procedure PCpyIn(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        Tmp := Rec;
        Tmp.V := 'cpy';
        X.Copy(Tmp);
        Log.Add('p ' + xRec.K + ',' + xRec.V);
    end;

    procedure PTfIn(var X: Record "XVS Tbl")
    var
        Tmp: Record "XVS Tbl";
    begin
        Tmp := Rec;
        Tmp.V := 'tfi';
        X.TransferFields(Tmp);
        Log.Add('p ' + xRec.K + ',' + xRec.V);
    end;

    procedure PParamRead(var X: Record "XVS Tbl")
    begin
        Log.Add('r ' + X.K + ',' + X.V);
    end;

    procedure PNamedOnly(var X: Record "XVS Tbl")
    begin
        Log.Add('n ' + xRec.K + ',' + xRec.V);
    end;

    procedure PNamedParam(var X: Record "XVS Tbl")
    begin
        Log.Add('n ' + xRec.K + ',' + xRec.V);
        Log.Add('r ' + X.K + ',' + X.V);
    end;

    procedure PNamedThenParam(var X: Record "XVS Tbl")
    begin
        Log.Add('n ' + xRec.K);
        X.V := 'xch';
        Log.Add('r ' + X.K + ',' + X.V);
    end;

    procedure PParamWriteRead(var X: Record "XVS Tbl")
    begin
        X.V := 'xch';
        Log.Add('r ' + X.K + ',' + X.V);
    end;

    procedure PXRecWriteParamRead(var X: Record "XVS Tbl")
    begin
        xRec.V := 'xch';
        Log.Add('r ' + X.K + ',' + X.V);
    end;

    procedure PSetViewNamed(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card";
    begin
        xRec.SetRange(V, 'xf');
        P.SetTableView(X);
        Log.Add('pn ' + P.GetView() + ' ' + P.GetKV());
    end;

    procedure PFpbNamed(var X: Record "XVS Tbl")
    var
        F: FilterPageBuilder;
    begin
        xRec.SetRange(V, 'xf');
        F.AddRecord('T', X);
        Log.Add('fn ' + F.GetView('T', false));
    end;

    procedure PModalV(var X: Record "XVS Tbl")
    begin
        X.V := 'xch';
        Page.RunModal(Page::"XVS Card2", xRec);
    end;

    procedure PModalK(var X: Record "XVS Tbl")
    begin
        X.K := 'B';
        Page.RunModal(Page::"XVS Card2", xRec);
    end;

    procedure PModalRec(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card2";
    begin
        X.V := 'xch';
        P.SetRecord(xRec);
        P.RunModal();
    end;

    procedure PModalView(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card2";
    begin
        X.V := 'xch';
        X.SetRange(V, 'sto');
        P.SetTableView(xRec);
        P.RunModal();
    end;

    procedure PRunPH(var X: Record "XVS Tbl")
    begin
        X.V := 'xch';
        Page.Run(Page::"XVS Card2", xRec);
    end;

    procedure PRunPHK(var X: Record "XVS Tbl")
    begin
        X.K := 'B';
        Page.Run(Page::"XVS Card2", xRec);
    end;

    procedure PNamedFilterRead(var X: Record "XVS Tbl")
    begin
        xRec.SetRange(V, 'xf');
        Log.Add('nf ' + X.GetView());
    end;

    procedure PRunPRec(var X: Record "XVS Tbl")
    var
        P: Page "XVS Card2";
    begin
        X.V := 'xch';
        P.SetRecord(xRec);
        P.Run();
    end;

    procedure PModalKNamed(var X: Record "XVS Tbl")
    begin
        xRec.K := 'B';
        Page.RunModal(Page::"XVS Card2", X);
    end;
}

page 79241 "XVS Card"
{
    PageType = Card;
    SourceTable = "XVS Tbl";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(V; Rec.V) { ApplicationArea = All; }
        }
    }

    procedure GetKV(): Text
    begin
        exit(Rec.K + ',' + Rec.V);
    end;

    procedure GetView(): Text
    begin
        exit(Rec.GetView());
    end;
}

page 79244 "XVS Card2"
{
    PageType = Card;
    SourceTable = "XVS Tbl";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(V; Rec.V) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "XVS Log";

    trigger OnOpenPage()
    begin
        Log.Add('op ' + Rec.K + ',' + Rec.V + ' ' + Rec.GetView());
    end;
}

tableextension 79240 "XVS Tbl Ext" extends "XVS Tbl"
{
    var
        Log: Codeunit "XVS Log";

    trigger OnBeforeInsert()
    begin
        Log.Put('E.BI', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.BI') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.BI!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnInsert()
    begin
        Log.Put('E.OI', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterInsert()
    begin
        Log.Put('E.AI', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.AI') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.AI!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Put('E.BD', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.BD') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.BD!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnDelete()
    begin
        Log.Put('E.OD', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterDelete()
    begin
        Log.Put('E.AD', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.AD') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.AD!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnBeforeModify()
    begin
        Log.Put('E.BM', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.BM') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.BM!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnModify()
    begin
        Log.Put('E.OM', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterModify()
    begin
        Log.Put('E.AM', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.AM') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.AM!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnBeforeRename()
    begin
        Log.Put('E.BR', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.BR') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.BR!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnRename()
    begin
        Log.Put('E.OR', xRec.K, xRec.V, Rec.K, Rec.V);
    end;

    trigger OnAfterRename()
    begin
        Log.Put('E.AR', xRec.K, xRec.V, Rec.K, Rec.V);
        case Log.Take('E.AR') of
            1:
                Rec.PSetRec(xRec);
            4:
                Rec.PSetView(xRec);
            8:
                Rec.PRunV(xRec);
            11:
                Rec.PFpb(xRec);
            13:
                Rec.PAsgOutRd(xRec);
            14:
                Rec.PAsgOutNo(xRec);
            15:
                Rec.PCpyOutRd(xRec);
            17:
                Rec.PTfOutRd(xRec);
            22:
                Rec.PParamRead(xRec);
            23:
                Rec.PNamedOnly(xRec);
            25:
                Rec.PNamedThenParam(xRec);
            26:
                Rec.PParamWriteRead(xRec);
            27:
                Rec.PXRecWriteParamRead(xRec);
            28:
                Rec.PSetViewNamed(xRec);
            29:
                Rec.PFpbNamed(xRec);
            30:
                Rec.PModalV(xRec);
            31:
                Rec.PModalK(xRec);
            32:
                Rec.PModalRec(xRec);
            33:
                Rec.PModalView(xRec);
            34:
                Rec.PRunPH(xRec);
            35:
                Rec.PRunPHK(xRec);
            36:
                Rec.PNamedFilterRead(xRec);
            37:
                Rec.PRunPRec(xRec);
            38:
                Rec.PModalKNamed(xRec);
        end;
        Log.Put('E.AR!', xRec.K, xRec.V, Rec.K, Rec.V);
    end;
}

// Single instance state of one run: the route to take at one trigger position and the lines the routes write.
codeunit 79242 "XVS Log"
{
    SingleInstance = true;

    var
        Pos: Text;
        Route: Integer;
        Lines: Text;

    procedure Reset(NewPos: Text; NewRoute: Integer)
    begin
        Pos := NewPos;
        Route := NewRoute;
        Lines := '';
    end;

    procedure Take(Tag: Text): Integer
    begin
        if Tag = Pos then
            exit(Route);
        exit(0);
    end;

    procedure Put(Tag: Text; XK: Code[20]; XV: Text; RK: Code[20]; RV: Text)
    begin
        Add(Tag + ' x=' + XK + ',' + XV + ' r=' + RK + ',' + RV);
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

// The tests use this codeunit only, so the single instance log has no test codeunit of its own.
codeunit 79247 "XVS Runner"
{
    var
        Log: Codeunit "XVS Log";

    procedure Run(Op: Integer; Pos: Text; Route: Integer)
    var
        R: Record "XVS Tbl";
    begin
        R.Reset();
        R.DeleteAll(false);
        R.Init();
        R.K := 'OLD';
        R.V := 'sto';
        R.Insert(false);
        R.Init();
        R.K := 'B';
        R.V := 'bee';
        R.Insert(false);
        Log.Reset(Pos, Route);
        case Op of
            1:
                begin
                    R.Init();
                    R.K := 'NEW';
                    R.V := 'buf';
                    R.Insert(true);
                end;
            2:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Delete(true);
                end;
            3:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Modify(true);
                end;
            4:
                begin
                    R.Get('OLD');
                    R.V := 'buf';
                    R.Rename('REN');
                end;
        end;
    end;

    procedure Dump(): Text
    begin
        exit(Log.Dump());
    end;

    procedure Note(Line: Text)
    begin
        Log.Add(Line);
    end;
}
