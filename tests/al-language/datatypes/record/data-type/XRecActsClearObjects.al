// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: own objects 85107-85114 (XRecActsClearObjects.al and XRecActsClearTests.al).
// Probe (al-runner pull request 11106): Clear of xRec in the insert and delete triggers, with marks, MarkedOnly, direction
//   and a current filter group on the record; plain, inside another table's triggers, under a RecordRef, in a page's OnInit
//   and on a temporary record.
// BC versions: 27, 28, 29

table 85107 "LT XEL Clr Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Text[10]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
        key(AK; A) { }
    }

    trigger OnInsert()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('TI') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[TI x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[TI x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('TD') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[TD x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[TD x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

}

tableextension 85108 "LT XEL Clr Row Ext" extends "LT XEL Clr Row"
{
    trigger OnBeforeInsert()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('BI') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[BI x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[BI x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

    trigger OnInsert()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('I') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[I x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[I x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

    trigger OnAfterInsert()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('AI') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[AI x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[AI x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

    trigger OnBeforeDelete()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('BD') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[BD x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[BD x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

    trigger OnDelete()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('D') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[D x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[D x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

    trigger OnAfterDelete()
    var
        Mode: Codeunit "LT XEL Clr Mode";
    begin
        case Mode.At('AD') of
            'CLR':
                Clear(xRec);
            'EM':
                begin
                    Rec.Mark(true);
                    Rec.MarkedOnly(true);
                end;
            'EA':
                Rec.Ascending(false);
            'EG':
                Rec.FilterGroup(2);
        end;
        if Mode.Full() then
            Mode.Put('[AD x=' + Mode.B(xRec.MarkedOnly()) + Mode.B(xRec.Ascending()) + Format(xRec.FilterGroup()) + '/' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + '/' + Mode.B(xRec.Mark()) + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']')
        else
            Mode.Put('[AD x=' + xRec.GetFilters() + '/' + xRec.CurrentKey() + '/' + xRec.K + ' r=' + Mode.B(Rec.MarkedOnly()) + Mode.B(Rec.Ascending()) + Format(Rec.FilterGroup()) + '/' + Rec.GetFilters() + '/' + Rec.CurrentKey() + '/' + Rec.K + '/' + Mode.B(Rec.Mark()) + ']');
    end;

}

table 85109 "LT XEL Clr Outer"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; K; Code[10]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Body: Codeunit "LT XEL Clr Body";
    begin
        Body.RunDb();
    end;

    trigger OnModify()
    var
        Body: Codeunit "LT XEL Clr Body";
    begin
        Body.RunDb();
    end;

    trigger OnDelete()
    var
        Body: Codeunit "LT XEL Clr Body";
    begin
        Body.RunDb();
    end;
}

page 85110 "LT XEL Clr Page"
{
    PageType = Card;
    SourceTable = "LT XEL Clr Outer";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    var
        Body: Codeunit "LT XEL Clr Body";
    begin
        Body.RunDb();
    end;
}

codeunit 85111 "LT XEL Clr Mode"
{
    SingleInstance = true;

    var
        VOp: Text;
        VSite: Text;
        VState: Text;
        VEarly: Text;
        VCtx: Text;
        VFull: Boolean;
        Log: Text;

    procedure Arm(NewOp: Text; NewSite: Text; NewState: Text; NewEarly: Text; NewCtx: Text; NewFull: Boolean)
    begin
        VOp := NewOp;
        VSite := NewSite;
        VState := NewState;
        VEarly := NewEarly;
        VCtx := NewCtx;
        VFull := NewFull;
        Log := '';
    end;

    procedure At(Site: Text): Text
    begin
        if Site = VSite then
            exit('CLR');
        if (Site = 'BI') or (Site = 'BD') then
            exit(VEarly);
        exit('');
    end;

    procedure Full(): Boolean
    begin
        exit(VFull);
    end;

    procedure Op(): Text
    begin
        exit(VOp);
    end;

    procedure State(): Text
    begin
        exit(VState);
    end;

    procedure Ctx(): Text
    begin
        exit(VCtx);
    end;

    procedure B(V: Boolean): Text
    begin
        if V then
            exit('Y');
        exit('N');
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

codeunit 85112 "LT XEL Clr Body"
{
    procedure RunDb()
    var
        R: Record "LT XEL Clr Row";
        Mode: Codeunit "LT XEL Clr Mode";
        S: Text;
        I: Integer;
    begin
        S := Mode.State();
        if StrPos(S, 'K') > 0 then
            R.SetCurrentKey(A);
        if StrPos(S, 'F') > 0 then
            R.SetRange(K, 'K1', 'K3');
        if StrPos(S, 'D') > 0 then
            R.Ascending(false);
        if StrPos(S, '3') > 0 then begin
            R.Get('K2');
            R.Mark(true);
            if Mode.Op() = 'D' then
                R.Get('K3')
            else
                R.Get('K1');
            R.Mark(true);
        end;
        if (StrPos(S, '3') > 0) or (StrPos(S, '1') > 0) then begin
            if Mode.Op() = 'D' then
                R.Get('K1')
            else
                R.K := 'K9';
            R.Mark(true);
        end;
        if StrPos(S, 'M') > 0 then
            R.MarkedOnly(true);
        if StrPos(S, 'G') > 0 then
            R.FilterGroup(2);
        if Mode.Op() = 'D' then begin
            R.Get('K1');
            R.Delete(true);
        end else begin
            R.K := 'K9';
            R.Insert(true);
        end;
        Mode.Put(' after=' + Mode.B(R.MarkedOnly()) + Mode.B(R.Ascending()) + Format(R.FilterGroup()) + '/' + R.GetFilters() + '/' + R.CurrentKey() + '/' + R.K + '/' + Mode.B(R.Mark()));
        R.FilterGroup(2);
        Mode.Put('/g2=' + R.GetFilters());
        R.FilterGroup(0);
        Mode.Put('/g0=' + R.GetFilters() + '/n=' + Format(R.Count()));
        R.SetRange(K);
        R.MarkedOnly(true);
        Mode.Put('/m=' + Format(R.Count()));
    end;

    procedure RunTmp()
    var
        R: Record "LT XEL Clr Row" temporary;
        Mode: Codeunit "LT XEL Clr Mode";
        S: Text;
        I: Integer;
    begin
        for I := 1 to 4 do begin
            R.K := 'K' + Format(I);
            R.A := 'a1';
            R.Insert(false);
        end;
        S := Mode.State();
        if StrPos(S, 'K') > 0 then
            R.SetCurrentKey(A);
        if StrPos(S, 'F') > 0 then
            R.SetRange(K, 'K1', 'K3');
        if StrPos(S, 'D') > 0 then
            R.Ascending(false);
        if StrPos(S, '3') > 0 then begin
            R.Get('K2');
            R.Mark(true);
            if Mode.Op() = 'D' then
                R.Get('K3')
            else
                R.Get('K1');
            R.Mark(true);
        end;
        if (StrPos(S, '3') > 0) or (StrPos(S, '1') > 0) then begin
            if Mode.Op() = 'D' then
                R.Get('K1')
            else
                R.K := 'K9';
            R.Mark(true);
        end;
        if StrPos(S, 'M') > 0 then
            R.MarkedOnly(true);
        if StrPos(S, 'G') > 0 then
            R.FilterGroup(2);
        if Mode.Op() = 'D' then begin
            R.Get('K1');
            R.Delete(true);
        end else begin
            R.K := 'K9';
            R.Insert(true);
        end;
        Mode.Put(' after=' + Mode.B(R.MarkedOnly()) + Mode.B(R.Ascending()) + Format(R.FilterGroup()) + '/' + R.GetFilters() + '/' + R.CurrentKey() + '/' + R.K + '/' + Mode.B(R.Mark()));
        R.FilterGroup(2);
        Mode.Put('/g2=' + R.GetFilters());
        R.FilterGroup(0);
        Mode.Put('/g0=' + R.GetFilters() + '/n=' + Format(R.Count()));
        R.SetRange(K);
        R.MarkedOnly(true);
        Mode.Put('/m=' + Format(R.Count()));
    end;
}

codeunit 85113 "LT XEL Clr Work"
{
    trigger OnRun()
    var
        O: Record "LT XEL Clr Outer";
        Ref: RecordRef;
        Mode: Codeunit "LT XEL Clr Mode";
        Body: Codeunit "LT XEL Clr Body";
    begin
        case Mode.Ctx() of
            '':
                Body.RunDb();
            'TMP':
                Body.RunTmp();
            'MA':
                O.ModifyAll(F, 7, true);
            'DA':
                O.DeleteAll(true);
            'NI':
                begin
                    O.K := 'O9';
                    O.Insert(true);
                end;
            'RM':
                begin
                    Ref.Open(Database::"LT XEL Clr Outer");
                    Ref.FindFirst();
                    Ref.Modify(true);
                end;
            'RI':
                begin
                    Ref.Open(Database::"LT XEL Clr Outer");
                    Ref.Field(1).Value := 'O9';
                    Ref.Insert(true);
                end;
            'RD':
                begin
                    Ref.Open(Database::"LT XEL Clr Outer");
                    Ref.FindFirst();
                    Ref.Delete(true);
                end;
        end;
    end;
}
