// Fixtures of XRecCallShapesLayoutTests.al (runner PR 10280 review round 4, issue 6924): the xRec reads of XRecCallShapesObjects.al
// on two more table layouts. "XCS Plain" has no table extension. "XCS Quiet" has five table extensions in this app that only add
// a field, so none declares an insert, modify or delete trigger. Both use the log "XCS Layout Log" (96937, below).
// Modes (Log.Mode()):
//   'flt' at T.I (OnInsert) or T.D (OnDelete): Rec.SetRange(V, 'a'), xRec's filters (F1), the act Log.Act() (7 FilterGroup(2)
//         without a switch back, any other number SetCurrentKey(V)), Rec.SetRange(V, 'b'), xRec's filters (F2); for act 7 also
//         Rec's filters (R2), xRec's and Rec's FilterGroup() (G2), Rec.FilterGroup(0) and the same again (F0, R0, G0). Then xRec's
//         fields (X=K/V) and what ProcX, called on Rec, returns: its xRec's fields and filters (P=).
//   'fg'  at T.M ("XCS Plain" only, OnModify): the shapes of "XCS Row" OnModify (XRecCallShapesObjects.al), then P= as above.
//   'xw'  at T.I, T.M ("XCS Plain" only) or T.D: xRec.SetRange(V, 'x'), xRec's and Rec's filters (W), Rec.SetRange(V, 'b'), the same
//         (B), xRec.MarkedOnly(true), xRec's and Rec's MarkedOnly() (M).
table 96932 "XCS Plain"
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
        key(VKey; V) { }
    }

    var
        Log: Codeunit "XCS Layout Log";

    trigger OnInsert()
    begin
        if Log.XwAt('T.I') then begin
            xRec.SetRange(V, 'x');
            Log.Add('W x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            Rec.SetRange(V, 'b');
            Log.Add('B x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            xRec.MarkedOnly(true);
            Log.Add('M x=' + Format(xRec.MarkedOnly()) + ' r=' + Format(Rec.MarkedOnly()));
        end;
        if Log.FltAt('T.I') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            case Log.Act() of
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
            if Log.Act() = 7 then begin
                Log.Add('R2=' + Rec.GetFilters());
                Log.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log.Add('F0=' + xRec.GetFilters());
                Log.Add('R0=' + Rec.GetFilters());
                Log.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
            Log.Add('X=' + xRec.K + '/' + xRec.V);
            Log.Add('P=' + ProcX());
        end;
    end;

    trigger OnModify()
    begin
        if Log.XwAt('T.M') then begin
            xRec.SetRange(V, 'x');
            Log.Add('W x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            Rec.SetRange(V, 'b');
            Log.Add('B x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            xRec.MarkedOnly(true);
            Log.Add('M x=' + Format(xRec.MarkedOnly()) + ' r=' + Format(Rec.MarkedOnly()));
        end;
        if Log.FgAt('T.M') then begin
            if Log.Act() in [1, 2, 3] then begin
                Rec.SetRange(V, 'a');
                if Log.Act() in [1, 2] then
                    Rec.FilterGroup(2);
                Rec.SetRange(V, 'b');
                if Log.Act() = 2 then
                    Rec.FilterGroup(0);
            end;
            Log.Add('X=' + xRec.GetFilters() + ' XG=' + Format(xRec.FilterGroup()) + ' XV=' + xRec.GetFilter(V) + ' R=' + Rec.GetFilters() + ' RG=' + Format(Rec.FilterGroup()) + ' RV=' + Rec.GetFilter(V));
            if Log.Act() in [1, 4] then begin
                Rec.FilterGroup(0);
                Log.Add('X0=' + xRec.GetFilters() + ' XG=' + Format(xRec.FilterGroup()) + ' XV=' + xRec.GetFilter(V) + ' R=' + Rec.GetFilters() + ' RG=' + Format(Rec.FilterGroup()) + ' RV=' + Rec.GetFilter(V));
            end;
            Log.Add('P=' + ProcX());
        end;
    end;

    trigger OnDelete()
    begin
        if Log.XwAt('T.D') then begin
            xRec.SetRange(V, 'x');
            Log.Add('W x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            Rec.SetRange(V, 'b');
            Log.Add('B x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            xRec.MarkedOnly(true);
            Log.Add('M x=' + Format(xRec.MarkedOnly()) + ' r=' + Format(Rec.MarkedOnly()));
        end;
        if Log.FltAt('T.D') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            case Log.Act() of
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
            if Log.Act() = 7 then begin
                Log.Add('R2=' + Rec.GetFilters());
                Log.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log.Add('F0=' + xRec.GetFilters());
                Log.Add('R0=' + Rec.GetFilters());
                Log.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
            Log.Add('X=' + xRec.K + '/' + xRec.V);
            Log.Add('P=' + ProcX());
        end;
    end;

    procedure ProcX(): Text
    begin
        exit(xRec.K + '/' + xRec.V + ' ' + xRec.GetFilters());
    end;
}

table 96933 "XCS Quiet"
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
        key(VKey; V) { }
    }

    var
        Log: Codeunit "XCS Layout Log";

    trigger OnInsert()
    begin
        if Log.XwAt('T.I') then begin
            xRec.SetRange(V, 'x');
            Log.Add('W x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            Rec.SetRange(V, 'b');
            Log.Add('B x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            xRec.MarkedOnly(true);
            Log.Add('M x=' + Format(xRec.MarkedOnly()) + ' r=' + Format(Rec.MarkedOnly()));
        end;
        if Log.FltAt('T.I') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            case Log.Act() of
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
            if Log.Act() = 7 then begin
                Log.Add('R2=' + Rec.GetFilters());
                Log.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log.Add('F0=' + xRec.GetFilters());
                Log.Add('R0=' + Rec.GetFilters());
                Log.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
            Log.Add('X=' + xRec.K + '/' + xRec.V);
            Log.Add('P=' + ProcX());
        end;
    end;

    trigger OnDelete()
    begin
        if Log.XwAt('T.D') then begin
            xRec.SetRange(V, 'x');
            Log.Add('W x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            Rec.SetRange(V, 'b');
            Log.Add('B x=' + xRec.GetFilters() + ' r=' + Rec.GetFilters());
            xRec.MarkedOnly(true);
            Log.Add('M x=' + Format(xRec.MarkedOnly()) + ' r=' + Format(Rec.MarkedOnly()));
        end;
        if Log.FltAt('T.D') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            case Log.Act() of
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
            if Log.Act() = 7 then begin
                Log.Add('R2=' + Rec.GetFilters());
                Log.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log.Add('F0=' + xRec.GetFilters());
                Log.Add('R0=' + Rec.GetFilters());
                Log.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
            Log.Add('X=' + xRec.K + '/' + xRec.V);
            Log.Add('P=' + ProcX());
        end;
    end;

    procedure ProcX(): Text
    begin
        exit(xRec.K + '/' + xRec.V + ' ' + xRec.GetFilters());
    end;
}

tableextension 96932 "XCS Quiet Ext1" extends "XCS Quiet"
{
    fields
    {
        field(96932; Q1; Integer) { }
    }
}

tableextension 96933 "XCS Quiet Ext2" extends "XCS Quiet"
{
    fields
    {
        field(96933; Q2; Integer) { }
    }
}

tableextension 96934 "XCS Quiet Ext3" extends "XCS Quiet"
{
    fields
    {
        field(96934; Q3; Integer) { }
    }
}

tableextension 96935 "XCS Quiet Ext4" extends "XCS Quiet"
{
    fields
    {
        field(96935; Q4; Integer) { }
    }
}

tableextension 96936 "XCS Quiet Ext5" extends "XCS Quiet"
{
    fields
    {
        field(96936; Q5; Integer) { }
    }
}

codeunit 96937 "XCS Layout Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        M: Text;
        P: Text;
        A: Integer;

    procedure Reset(NewMode: Text; NewPos: Text; NewAct: Integer)
    begin
        Lines := '';
        M := NewMode;
        P := NewPos;
        A := NewAct;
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

    procedure Mode(): Text
    begin
        exit(M);
    end;

    procedure FltAt(Where: Text): Boolean
    begin
        exit((M = 'flt') and (P = Where));
    end;

    procedure FgAt(Where: Text): Boolean
    begin
        exit((M = 'fg') and (P = Where));
    end;

    procedure XwAt(Where: Text): Boolean
    begin
        exit((M = 'xw') and (P = Where));
    end;

    procedure Act(): Integer
    begin
        exit(A);
    end;
}
