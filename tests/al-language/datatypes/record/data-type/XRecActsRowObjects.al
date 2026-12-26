table 85048 "LT XEA Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Text[10]) { }
        field(3; B; Text[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
    var
        Mode: Codeunit "LT XEA Mode";

    trigger OnInsert()
    begin
        Mode.Put('T.I r=' + Rec.K);
    end;

    trigger OnModify()
    begin
        Mode.Put('T.M x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnDelete()
    var
        O: Record "LT XEA Row";
        Nest: Codeunit "LT XEA Nest";
    begin
        case Mode.At('T.D') of
            1:
                xRec.Delete(false);
            2:
                xRec.Delete(true);
            3:
                begin
                    xRec.Get('K4');
                    xRec.Delete(false);
                end;
            4:
                begin
                    xRec.Get('K4');
                    xRec.Delete(true);
                end;
            5:
                xRec.FindFirst();
            6:
                xRec.FindSet();
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            8:
                Nest.ModifyTrueVal(xRec);
            9:
                Nest.ModifyTrueVar(xRec);
            10:
                Clear(xRec);
            11:
                begin
                    Clear(xRec);
                    xRec.B := 'c';
                end;
            12:
                begin
                    Clear(xRec);
                    xRec.SetRange(A, 'a1');
                end;
            13:
                begin
                    O.K := 'K7';
                    O.Insert(true);
                    xRec.B := 'N';
                    xRec.Modify(false);
                end;
        end;
        Mode.Put('T.D x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

}

tableextension 85049 "LT XEA Row Ext" extends "LT XEA Row"
{
    var
        ModeE: Codeunit "LT XEA Mode";

    trigger OnBeforeModify()
    begin
        ModeE.Put('E.BM x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnBeforeDelete()
    var
        O: Record "LT XEA Row";
        Nest: Codeunit "LT XEA Nest";
    begin
        case ModeE.At('E.BD') of
            1:
                xRec.Delete(false);
            2:
                xRec.Delete(true);
            3:
                begin
                    xRec.Get('K4');
                    xRec.Delete(false);
                end;
            4:
                begin
                    xRec.Get('K4');
                    xRec.Delete(true);
                end;
            5:
                xRec.FindFirst();
            6:
                xRec.FindSet();
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            8:
                Nest.ModifyTrueVal(xRec);
            9:
                Nest.ModifyTrueVar(xRec);
            10:
                Clear(xRec);
            11:
                begin
                    Clear(xRec);
                    xRec.B := 'c';
                end;
            12:
                begin
                    Clear(xRec);
                    xRec.SetRange(A, 'a1');
                end;
            13:
                begin
                    O.K := 'K7';
                    O.Insert(true);
                    xRec.B := 'N';
                    xRec.Modify(false);
                end;
        end;
        ModeE.Put('E.BD x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnDelete()
    begin
        ModeE.Put('E.D x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

    trigger OnAfterDelete()
    begin
        ModeE.Put('E.AD x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B);
    end;

}

codeunit 85050 "LT XEA Mode"
{
    SingleInstance = true;

    var
        Setup: Integer;
        ActSite: Text;
        ActNo: Integer;
        Lines: List of [Text];

    procedure Arm(NewSetup: Integer; NewSite: Text; NewAct: Integer)
    begin
        Setup := NewSetup;
        ActSite := NewSite;
        ActNo := NewAct;
        Clear(Lines);
    end;

    procedure GetSetup(): Integer
    begin
        exit(Setup);
    end;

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

    procedure Put(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Entries(): List of [Text]
    begin
        exit(Lines);
    end;
}

codeunit 85051 "LT XEA Nest"
{
    procedure ModifyTrueVar(var R: Record "LT XEA Row")
    begin
        R.B := 'M';
        R.Modify(true);
    end;

    procedure ModifyTrueVal(R: Record "LT XEA Row")
    begin
        R.B := 'N';
        R.Modify(true);
    end;
}

codeunit 85052 "LT XEA Worker"
{
    trigger OnRun()
    var
        Mode: Codeunit "LT XEA Mode";
        R: Record "LT XEA Row";
        O: Record "LT XEA Row";
        G: Guid;
    begin
        case Mode.GetSetup() of
            1, 3:
                begin
                    if Mode.GetSetup() = 1 then
                        R.Get('K1')
                    else
                        R.Get('K2');
                    R.Delete(true);
                end;
            2, 4:
                begin
                    if Mode.GetSetup() = 2 then
                        R.SetRange(K, 'K1', 'K2')
                    else
                        R.SetRange(K, 'K2', 'K3');
                    R.DeleteAll(true);
                    Mode.Put('filters ' + R.GetFilters());
                end;
            // A partial record with an assigned SystemId whose row another variable replaced, the new row with the same
            // SystemId (22) or a new one (23).
            22, 23:
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                    G := CreateGuid();
                    R.SystemId := G;
                    O.Get('K1');
                    O.Delete(false);
                    O.B := 'NB';
                    if Mode.GetSetup() = 22 then begin
                        O.SystemId := G;
                        O.Insert(false, true);
                    end else
                        O.Insert(false);
                    Mode.Put('B=' + R.B);
                end;
        end;
    end;
}
