// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: own objects 85096-85100 (XRecActsLoadObjects.al and XRecActsLoadTests.al).
// Probe (al-runner pull request 11106): Modify through the xRec of an Insert(true) in a table extension's OnBeforeInsert, OnInsert and
//   OnAfterInsert, with a SetLoadFields list (on the caller's record or on xRec) and the other ways to a row version of 0.
//   Each test compares one string: return, error code, error text (first 90 characters, table name shortened to "Y Row"),
//   what the triggers logged, and the stored rows. Observed in a standalone app on the 28 series, minor 5.
// BC versions: 27, 28, 29

table 85096 "LT XEL Load Row"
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

    trigger OnModify()
    var
        Mode: Codeunit "LT XEL Load Mode";
    begin
        Mode.Put('[T.M x=' + xRec.K + '/' + xRec.A + '/' + xRec.B + '/' + xRec.C + ' r=' + Rec.K + '/' + Rec.A + '/' + Rec.B + '/' + Rec.C + ']');
    end;
}

tableextension 85097 "LT XEL Load Row Ext" extends "LT XEL Load Row"
{

    trigger OnBeforeInsert()
    var
        Mode: Codeunit "LT XEL Load Mode";
        Ok: Boolean;
    begin
        if Mode.Site() <> 'BI' then begin
            if 'BI' = 'BI' then begin
                Rec.B := 'rb';
                Rec.C := 'rc';
            end;
            exit;
        end;
        if 'BI' = 'BI' then begin
            Rec.B := 'rb';
            Rec.C := 'rc';
        end;
        case Mode.Pre() of
            'SLF':
                xRec.SetLoadFields(A);
            'GET':
                xRec.Get(Rec.K);
            'CLR', 'CLB':
                Clear(xRec);
            'KEY':
                xRec.K := 'K1';
            'KEYN':
                xRec.K := 'K8';
            'INIT':
                xRec.Init();
        end;
        case Mode.Wr() of
            'A':
                xRec.A := 'MA';
            'B':
                xRec.B := 'MB';
            'C':
                xRec.C := 'MC';
        end;
        case Mode.Md() of
            'F':
                xRec.Modify(false);
            'T':
                xRec.Modify(true);
            'VF':
                ModifyVal(xRec, false);
            'VT':
                ModifyVal(xRec, true);
            'UF':
                Ok := xRec.Modify(false);
            'UT':
                Ok := xRec.Modify(true);
        end;
        Mode.Put('[done ' + Format(Ok) + ']');
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "LT XEL Load Mode";
        Ok: Boolean;
    begin
        if Mode.Site() <> 'I' then begin
            if 'I' = 'BI' then begin
                Rec.B := 'rb';
                Rec.C := 'rc';
            end;
            exit;
        end;
        if 'I' = 'BI' then begin
            Rec.B := 'rb';
            Rec.C := 'rc';
        end;
        case Mode.Pre() of
            'SLF':
                xRec.SetLoadFields(A);
            'GET':
                xRec.Get(Rec.K);
            'CLR', 'CLB':
                Clear(xRec);
            'KEY':
                xRec.K := 'K1';
            'KEYN':
                xRec.K := 'K8';
            'INIT':
                xRec.Init();
        end;
        case Mode.Wr() of
            'A':
                xRec.A := 'MA';
            'B':
                xRec.B := 'MB';
            'C':
                xRec.C := 'MC';
        end;
        case Mode.Md() of
            'F':
                xRec.Modify(false);
            'T':
                xRec.Modify(true);
            'VF':
                ModifyVal(xRec, false);
            'VT':
                ModifyVal(xRec, true);
            'UF':
                Ok := xRec.Modify(false);
            'UT':
                Ok := xRec.Modify(true);
        end;
        Mode.Put('[done ' + Format(Ok) + ']');
    end;

    trigger OnAfterInsert()
    var
        Mode: Codeunit "LT XEL Load Mode";
        Ok: Boolean;
    begin
        if Mode.Site() <> 'AI' then begin
            if 'AI' = 'BI' then begin
                Rec.B := 'rb';
                Rec.C := 'rc';
            end;
            exit;
        end;
        if 'AI' = 'BI' then begin
            Rec.B := 'rb';
            Rec.C := 'rc';
        end;
        case Mode.Pre() of
            'SLF':
                xRec.SetLoadFields(A);
            'GET':
                xRec.Get(Rec.K);
            'CLR', 'CLB':
                Clear(xRec);
            'KEY':
                xRec.K := 'K1';
            'KEYN':
                xRec.K := 'K8';
            'INIT':
                xRec.Init();
        end;
        case Mode.Wr() of
            'A':
                xRec.A := 'MA';
            'B':
                xRec.B := 'MB';
            'C':
                xRec.C := 'MC';
        end;
        case Mode.Md() of
            'F':
                xRec.Modify(false);
            'T':
                xRec.Modify(true);
            'VF':
                ModifyVal(xRec, false);
            'VT':
                ModifyVal(xRec, true);
            'UF':
                Ok := xRec.Modify(false);
            'UT':
                Ok := xRec.Modify(true);
        end;
        Mode.Put('[done ' + Format(Ok) + ']');
    end;

    local procedure ModifyVal(R: Record "LT XEL Load Row"; Run: Boolean)
    begin
        R.Modify(Run);
    end;
}

codeunit 85098 "LT XEL Load Mode"
{
    SingleInstance = true;

    var
        VSite: Text;
        VList: Text;
        VPre: Text;
        VWr: Text;
        VMd: Text;
        Log: Text;

    procedure Arm(NewSite: Text; NewList: Text; NewPre: Text; NewWr: Text; NewMd: Text)
    begin
        VSite := NewSite;
        VList := NewList;
        VPre := NewPre;
        VWr := NewWr;
        VMd := NewMd;
        Log := '';
    end;

    procedure Site(): Text
    begin
        exit(VSite);
    end;

    procedure List(): Text
    begin
        exit(VList);
    end;

    procedure Pre(): Text
    begin
        exit(VPre);
    end;

    procedure Wr(): Text
    begin
        exit(VWr);
    end;

    procedure Md(): Text
    begin
        exit(VMd);
    end;

    procedure Put(Line: Text)
    begin
        Log += Line;
    end;

    procedure All(): Text
    begin
        exit(Log);
    end;
}

codeunit 85099 "LT XEL Load Work"
{
    trigger OnRun()
    var
        R: Record "LT XEL Load Row";
        Mode: Codeunit "LT XEL Load Mode";
    begin
        case Mode.List() of
            'ONE':
                R.SetLoadFields(A);
            'TWO':
                R.SetLoadFields(A, B);
            'ZERO':
                R.SetLoadFields();
            'CLEARED':
                begin
                    R.SetLoadFields(A);
                    R.SetLoadFields();
                end;
            'GETNO':
                R.Get('K1');
            'GETONE':
                begin
                    R.SetLoadFields(A);
                    R.Get('K1');
                end;
        end;
        R.K := 'K9';
        R.A := 'a9';
        R.B := 'b9';
        R.C := 'c9';
        R.Insert(true);
    end;
}
