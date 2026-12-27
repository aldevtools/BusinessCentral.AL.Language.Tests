// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: own objects 85040-85047 (this file and XRecActsBufferTests.al).
// Probe (al-runner pull request 11106): a table with OnInsert and OnDelete and its table extension with the OnBefore, On and
//   OnAfter triggers of both. Each trigger runs the act the test armed for its site (once), then logs "<site> x=<xRec K/A/B>
//   r=<Rec K/A/B>". "LT XAB Plain" is the same fields without any trigger.
// BC versions: 27, 28, 29

table 85040 "LT XAB Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Text[10]) { }
        field(3; B; Text[10]) { }
        field(4; C; Text[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }

    procedure SetB(V: Text[10])
    begin
        B := V;
    end;

    trigger OnInsert()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('T.I') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('T.I');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnDelete()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('T.D') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('T.D');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

}

tableextension 85042 "LT XAB Row Ext" extends "LT XAB Row"
{
    trigger OnBeforeInsert()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('E.BI') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('E.BI');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnInsert()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('E.I') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('E.I');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnAfterInsert()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('E.AI') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('E.AI');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnBeforeDelete()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('E.BD') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('E.BD');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnDelete()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('E.D') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('E.D');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnAfterDelete()
    var
        O: Record "LT XAB Row";
        Mode: Codeunit "LT XAB Mode";
        Log: Codeunit "LT XAB Log";
        Nest: Codeunit "LT XAB Nest";
    begin
        case Mode.At('E.AD') of
            1:
                xRec.B := 'Z';
            2:
                xRec := Rec;
            3:
                xRec.Get('K4');
            4:
                xRec.Init();
            5:
                Clear(xRec);
            6:
                xRec.SetLoadFields(A);
            7:
                begin
                    xRec.SetLoadFields(A);
                    xRec.Get('K4');
                end;
            8:
                begin
                    O.Get('K4');
                    xRec.TransferFields(O);
                end;
            9:
                xRec.Validate(B, 'V');
            10:
                Nest.WriteVar(xRec);
            11:
                Nest.WriteVal(xRec);
            12:
                xRec.SetB('T');
            13:
                Nest.ModifyVar(xRec);
            14:
                Nest.ModifyVal(xRec);
        end;
        Log.Site('E.AD');
        Log.Put(' x=' + xRec.K);
        Log.Put('/' + xRec.A);
        Log.Put('/' + xRec.B);
        Log.Put(' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

}

table 85041 "LT XAB Plain"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Text[10]) { }
        field(3; B; Text[10]) { }
        field(4; C; Text[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 85043 "LT XAB Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Site(Name: Text)
    begin
        Lines.Add(Name);
    end;

    procedure Put(Value: Text)
    begin
        Lines.Set(Lines.Count(), Lines.Get(Lines.Count()) + Value);
    end;

    procedure All(): Text
    var
        L: Text;
        R: Text;
    begin
        foreach L in Lines do
            R += L + ';';
        exit(R);
    end;
}

codeunit 85044 "LT XAB Mode"
{
    SingleInstance = true;

    var
        Setup: Integer;
        ActSite: Text;
        ActNo: Integer;

    procedure Arm(NewSetup: Integer; NewSite: Text; NewAct: Integer)
    begin
        Setup := NewSetup;
        ActSite := NewSite;
        ActNo := NewAct;
    end;

    procedure GetSetup(): Integer
    begin
        exit(Setup);
    end;

    // The action fires once: at the first row of a DeleteAll, and not again in a nested statement.
    procedure At(Site: Text): Integer
    var
        N: Integer;
    begin
        if Site <> ActSite then
            exit(0);
        N := ActNo;
        ActNo := 0;
        exit(N);
    end;
}

codeunit 85045 "LT XAB Nest"
{
    procedure WriteVar(var R: Record "LT XAB Row")
    begin
        R.B := 'P';
    end;

    procedure WriteVal(R: Record "LT XAB Row")
    begin
        R.B := 'Q';
    end;

    procedure ModifyVar(var R: Record "LT XAB Row")
    begin
        R.B := 'M';
        R.Modify(false);
    end;

    procedure ModifyVal(R: Record "LT XAB Row")
    begin
        R.B := 'N';
        R.Modify(false);
    end;
}

codeunit 85046 "LT XAB Worker"
{
    trigger OnRun()
    var
        Mode: Codeunit "LT XAB Mode";
        R: Record "LT XAB Row";
        P: Record "LT XAB Plain";
    begin
        case Mode.GetSetup() of
            1:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.Delete(true);
                    Ret(R.K, R.A, R.B);
                end;
            2:
                begin
                    R.Get('K1');
                    R.Delete(true);
                    Ret(R.K, R.A, R.B);
                end;
            3:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.K := 'K9';
                    R.Insert(true);
                    Ret(R.K, R.A, R.B);
                end;
            5:
                begin
                    R.SetRange(K, 'K1');
                    R.DeleteAll(true);
                    Ret(R.K, R.A, R.B);
                end;
            6:
                begin
                    R.SetRange(K, 'K1', 'K3');
                    R.DeleteAll(true);
                    Ret(R.K, R.A, R.B);
                end;
            21:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.K := 'K9';
                    R.SystemId := CreateGuid();
                    Ret(R.K, R.A, R.B);
                end;
            22:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.SystemId := CreateGuid();
                    Ret(R.K, R.A, R.B);
                end;
            23:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.K := 'K4';
                    Ret(R.K, R.A, R.B);
                end;
            28:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.K := 'K9';
                    OtherB('K1');
                    Ret(R.K, R.A, R.B);
                end;
            29:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.K := 'K9';
                    R.Insert(true);
                    OtherB('K1');
                    Ret(R.K, R.A, R.B);
                end;
            30:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    R.K := 'K9';
                    R.Insert(false);
                    OtherB('K1');
                    Ret(R.K, R.A, R.B);
                end;
            41:
                begin
                    P.SetLoadFields(A);
                    P.Get('K1');
                    P.K := 'K9';
                    P.SystemId := CreateGuid();
                    Ret(P.K, P.A, P.B);
                end;
            42:
                begin
                    P.SetLoadFields(A);
                    P.Get('K1');
                    P.SystemId := CreateGuid();
                    Ret(P.K, P.A, P.B);
                end;
            49:
                begin
                    P.SetLoadFields(A);
                    P.Get('K1');
                    P.K := 'K9';
                    P.Insert(true);
                    OtherB('K1');
                    Ret(P.K, P.A, P.B);
                end;
            50:
                begin
                    P.SetLoadFields(A);
                    P.Get('K1');
                    P.K := 'K9';
                    P.Insert(false);
                    OtherB('K1');
                    Ret(P.K, P.A, P.B);
                end;
        end;
    end;

    local procedure Ret(K: Text; A: Text; B: Text)
    var
        Log: Codeunit "LT XAB Log";
    begin
        Log.Site('ret r=' + K + '/' + A + '/' + B);
    end;

    local procedure OtherB(RowKey: Code[10])
    var
        O: Record "LT XAB Row";
        Q: Record "LT XAB Plain";
    begin
        O.Get(RowKey);
        O.B := 'ob';
        O.Modify(false);
        Q.Get(RowKey);
        Q.B := 'ob';
        Q.Modify(false);
    end;
}
