// Objects for XRecActsLateTests.al (al-runner pull request 11106).

table 85090 "LT XEL Row"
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

    trigger OnModify()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        Mode.Put('[T.M x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    procedure ClearMe()
    begin
        Clear(Rec);
    end;
}

tableextension 85091 "LT XEL Row Ext" extends "LT XEL Row"
{
    trigger OnBeforeInsert()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        case Mode.At('E.BI') of
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            14:
                begin
                    if xRec.Get(Rec.K) then;
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            15:
                begin
                    xRec.Get('K4');
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            16:
                xRec.ClearMe();
        end;
        Mode.Put('[E.BI x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        case Mode.At('E.I') of
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            14:
                begin
                    if xRec.Get(Rec.K) then;
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            15:
                begin
                    xRec.Get('K4');
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            16:
                xRec.ClearMe();
        end;
        Mode.Put('[E.I x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    trigger OnAfterInsert()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        case Mode.At('E.AI') of
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            14:
                begin
                    if xRec.Get(Rec.K) then;
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            15:
                begin
                    xRec.Get('K4');
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            16:
                xRec.ClearMe();
        end;
        Mode.Put('[E.AI x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    trigger OnBeforeModify()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        Mode.Put('[E.BM x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    trigger OnBeforeDelete()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        case Mode.At('E.BD') of
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            14:
                begin
                    if xRec.Get(Rec.K) then;
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            15:
                begin
                    xRec.Get('K4');
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            16:
                xRec.ClearMe();
        end;
        Mode.Put('[E.BD x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        case Mode.At('E.D') of
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            14:
                begin
                    if xRec.Get(Rec.K) then;
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            15:
                begin
                    xRec.Get('K4');
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            16:
                xRec.ClearMe();
        end;
        Mode.Put('[E.D x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;

    trigger OnAfterDelete()
    var
        Mode: Codeunit "LT XEL Mode";
    begin
        case Mode.At('E.AD') of
            7:
                begin
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            14:
                begin
                    if xRec.Get(Rec.K) then;
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            15:
                begin
                    xRec.Get('K4');
                    xRec.B := 'M';
                    xRec.Modify(true);
                end;
            16:
                xRec.ClearMe();
        end;
        Mode.Put('[E.AD x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + ']');
    end;
}

table 85092 "LT XEL Pk"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 85093 "LT XEL Mode"
{
    SingleInstance = true;

    var
        Setup: Integer;
        ActSite: Text;
        ActNo: Integer;
        Lines: Text;

    procedure Arm(NewSetup: Integer; NewSite: Text; NewAct: Integer)
    begin
        Setup := NewSetup;
        ActSite := NewSite;
        ActNo := NewAct;
        Lines := '';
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

    procedure Put(T: Text)
    begin
        Lines += T;
    end;

    procedure All(): Text
    begin
        exit(Lines);
    end;
}

codeunit 85094 "LT XEL Worker"
{
    trigger OnRun()
    var
        Mode: Codeunit "LT XEL Mode";
        R: Record "LT XEL Row";
        P: Record "LT XEL Pk";
    begin
        case Mode.GetSetup() of
            1:
                begin
                    R.Get('K1');
                    R.Delete(true);
                end;
            4:
                begin
                    R.K := 'K9';
                    R.A := 'a9';
                    R.B := 'b9';
                    R.Insert(true);
                end;
            5:
                begin
                    P.K := 'K1';
                    asserterror P.Insert(true);
                    Mode.Put(' after');
                end;
        end;
    end;
}
