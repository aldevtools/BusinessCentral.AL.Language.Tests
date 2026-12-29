// Fixtures of XRecCallShapesTests.al (runner PR 10280 review, issue 6924): a table with one table extension, a SingleInstance
// log that holds the mode of the running test, and static event subscribers.
// Modes (Log.Mode()):
//   'sid'   every trigger and subscriber logs how Rec.SystemId and xRec.SystemId relate to the ids of the test (null, src = the
//           row the variable's buffer came from, oth = the row another variable inserted, new = none of these); at the position
//           Log.Pos(), Log.Act() runs Rec.Modify() (1) or Rec.Modify(true) (2).
//   'flt'   at the position Log.Pos() the trigger runs Rec.SetRange(V, 'a'), reads xRec's filters (F1, when Log.Read1()), runs
//           the act Log.Act() on Rec, Rec.SetRange(V, 'b') and reads xRec's filters again (F2). Readers (Log.Reader()):
//           1 xRec.GetFilters, 2 CopyFilters(xRec) into another record, 3 a by-value parameter, 4 Copy(xRec), 5 RecordRef.GetTable(xRec),
//           6 := xRec; controls on Rec: 7 a by-value parameter, 8 := Rec, 9 Rec.GetFilters. With Log.ReadAfterAct() it also reads
//           right after the act (Fa). Acts: 0 none, 1 SetCurrentKey(V), 2 Reset, 3 FilterGroup(2) + SetRange + FilterGroup(0), 4 SetFilter,
//           5 CopyFilters from another record.
//           In T.I, T.D, E.BI and E.BD the act is 1 SetCurrentKey(V) (also for any other number), 6 LockTable or 7 FilterGroup(2)
//           without a switch back; acts 6 and 7 also log Rec.GetFilters (R2), act 7 then xRec's and Rec's FilterGroup() (G2),
//           Rec.FilterGroup(0) and xRec's and Rec's filters and filter groups again (F0, R0, G0).
//   'chain' at the position Log.Pos() the trigger calls ProcA on Rec (qualified or not, Log.QualA()), which logs xRec and calls ProcB
//           on Rec (qualified or not, Log.QualB()), which returns xRec.
//   'fg'    at the position Log.Pos() (T.M, E.BM, E.AM, S.BM, S.AM) the shape Log.Act(): 1 Rec.SetRange(V, 'a'), FilterGroup(2),
//           SetRange(V, 'b'); 2 the same, then FilterGroup(0); 3 SetRange 'a', SetRange 'b' without FilterGroup; 4-6 nothing (the test set
//           the filters before Modify). Then it logs xRec's and Rec's GetFilters, FilterGroup() and GetFilter(V); for 1 and 4 also after
//           Rec.FilterGroup(0) (X0=).
// Positions: T.I, T.M, T.D, T.R (the table's OnInsert, OnModify, OnDelete, OnRename), E.BI, E.BM, E.BD, E.BR (the extension's
//   OnBefore triggers), E.AM (the extension's OnAfterModify), S.BI (the OnBeforeInsertEvent subscriber), S.BM, S.AM (the
//   OnBeforeModifyEvent and OnAfterModifyEvent subscribers, reading their xRec parameter).
table 96927 "XCS Row"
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
        Log: Codeunit "XCS Log";

    trigger OnInsert()
    begin
        Log.Note('T.I', Rec.SystemId, xRec.SystemId);
        if Log.ActAt('T.I') then
            case Log.Act() of
                1:
                    Rec.Modify();
                2:
                    Rec.Modify(true);
            end;
        if Log.FltAt('T.I') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            case Log.Act() of
                6:
                    Rec.LockTable();
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
            if Log.Act() in [6, 7] then
                Log.Add('R2=' + Rec.GetFilters());
            if Log.Act() = 7 then begin
                Log.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log.Add('F0=' + xRec.GetFilters());
                Log.Add('R0=' + Rec.GetFilters());
                Log.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
        end;
        if Log.ChainAt('T.I') then begin
            Log.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log.QualA() then
                Log.Add('PA ' + Rec.ProcA())
            else
                Log.Add('PA ' + ProcA());
        end;
    end;

    trigger OnModify()
    var
        O: Record "XCS Row";
        Other: Record "XCS Row";
        C: Record "XCS Row";
        RR: RecordRef;
        F: Text;
        Step: Integer;
    begin
        Log.Note('T.M', Rec.SystemId, xRec.SystemId);
        if Log.FltAt('T.M') then begin
            Rec.SetRange(V, 'a');
            for Step := 1 to 3 do begin
                if ((Step = 1) and Log.Read1()) or ((Step = 2) and Log.ReadAfterAct()) or (Step = 3) then begin
                    case Log.Reader() of
                        1:
                            F := xRec.GetFilters();
                        2:
                            begin
                                O.CopyFilters(xRec);
                                F := O.GetFilters();
                            end;
                        3:
                            F := Log.FiltersByValue(xRec);
                        4:
                            begin
                                C.Copy(xRec);
                                F := C.GetFilters();
                            end;
                        5:
                            begin
                                RR.GetTable(xRec);
                                F := RR.GetFilters();
                                RR.Close();
                            end;
                        6:
                            begin
                                C := xRec;
                                F := C.GetFilters();
                            end;
                        7:
                            F := Log.FiltersByValue(Rec);
                        8:
                            begin
                                C := Rec;
                                F := C.GetFilters();
                            end;
                        9:
                            F := Rec.GetFilters();
                    end;
                    case Step of
                        1:
                            Log.Add('F1=' + F);
                        2:
                            Log.Add('Fa=' + F);
                        3:
                            Log.Add('F2=' + F);
                    end;
                end;
                if Step = 1 then
                    case Log.Act() of
                        1:
                            Rec.SetCurrentKey(V);
                        2:
                            Rec.Reset();
                        3:
                            begin
                                Rec.FilterGroup(2);
                                Rec.SetRange(V, 'g');
                                Rec.FilterGroup(0);
                            end;
                        4:
                            Rec.SetFilter(V, 's*');
                        5:
                            begin
                                Other.SetRange(K, 'K1');
                                Rec.CopyFilters(Other);
                            end;
                    end;
                if Step = 2 then
                    Rec.SetRange(V, 'b');
            end;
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
        end;
        if Log.ChainAt('T.M') then begin
            Log.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log.QualA() then
                Log.Add('PA ' + Rec.ProcA())
            else
                Log.Add('PA ' + ProcA());
        end;
    end;

    trigger OnDelete()
    begin
        Log.Note('T.D', Rec.SystemId, xRec.SystemId);
        if Log.FltAt('T.D') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            case Log.Act() of
                6:
                    Rec.LockTable();
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
            if Log.Act() in [6, 7] then
                Log.Add('R2=' + Rec.GetFilters());
            if Log.Act() = 7 then begin
                Log.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log.Add('F0=' + xRec.GetFilters());
                Log.Add('R0=' + Rec.GetFilters());
                Log.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
        end;
        if Log.ChainAt('T.D') then begin
            Log.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log.QualA() then
                Log.Add('PA ' + Rec.ProcA())
            else
                Log.Add('PA ' + ProcA());
        end;
    end;

    trigger OnRename()
    begin
        Log.Note('T.R', Rec.SystemId, xRec.SystemId);
        if Log.FltAt('T.R') then begin
            Rec.SetRange(V, 'a');
            Log.Add('F1=' + xRec.GetFilters());
            Rec.SetCurrentKey(V);
            Rec.SetRange(V, 'b');
            Log.Add('F2=' + xRec.GetFilters());
        end;
        if Log.ChainAt('T.R') then begin
            Log.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log.QualA() then
                Log.Add('PA ' + Rec.ProcA())
            else
                Log.Add('PA ' + ProcA());
        end;
    end;

    procedure ProcA(): Text
    begin
        Log.Add('A x=' + xRec.K + '/' + xRec.V);
        if Log.QualB() then
            exit(Rec.ProcB());
        exit(ProcB());
    end;

    procedure ProcB(): Text
    begin
        exit(xRec.K + '/' + xRec.V);
    end;

    procedure XSid(): Guid
    begin
        exit(xRec.SystemId);
    end;
}

tableextension 96928 "XCS Row Ext" extends "XCS Row"
{
    trigger OnBeforeInsert()
    begin
        Log2.Note('E.BI', Rec.SystemId, xRec.SystemId);
        if Log2.ActAt('E.BI') then
            case Log2.Act() of
                1:
                    Rec.Modify();
                2:
                    Rec.Modify(true);
            end;
        if Log2.FltAt('E.BI') then begin
            Rec.SetRange(V, 'a');
            Log2.Add('F1=' + xRec.GetFilters());
            case Log2.Act() of
                6:
                    Rec.LockTable();
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log2.Add('F2=' + xRec.GetFilters());
            if Log2.Act() in [6, 7] then
                Log2.Add('R2=' + Rec.GetFilters());
            if Log2.Act() = 7 then begin
                Log2.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log2.Add('F0=' + xRec.GetFilters());
                Log2.Add('R0=' + Rec.GetFilters());
                Log2.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
        end;
        if Log2.ChainAt('E.BI') then begin
            Log2.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log2.QualA() then
                Log2.Add('PA ' + Rec.ProcA())
            else
                Log2.Add('PA ' + ProcA());
        end;
    end;

    trigger OnBeforeModify()
    begin
        Log2.Note('E.BM', Rec.SystemId, xRec.SystemId);
        if Log2.FltAt('E.BM') then begin
            Rec.SetRange(V, 'a');
            Log2.Add('F1=' + xRec.GetFilters());
            Rec.SetCurrentKey(V);
            Rec.SetRange(V, 'b');
            Log2.Add('F2=' + xRec.GetFilters());
        end;
        if Log2.FgAt('E.BM') then begin
            if Log2.Act() in [1, 2, 3] then begin
                Rec.SetRange(V, 'a');
                if Log2.Act() in [1, 2] then
                    Rec.FilterGroup(2);
                Rec.SetRange(V, 'b');
                if Log2.Act() = 2 then
                    Rec.FilterGroup(0);
            end;
            Log2.Add('X=' + xRec.GetFilters() + ' XG=' + Format(xRec.FilterGroup()) + ' XV=' + xRec.GetFilter(V) + ' R=' + Rec.GetFilters() + ' RG=' + Format(Rec.FilterGroup()) + ' RV=' + Rec.GetFilter(V));
            if Log2.Act() in [1, 4] then begin
                Rec.FilterGroup(0);
                Log2.Add('X0=' + xRec.GetFilters() + ' XG=' + Format(xRec.FilterGroup()) + ' XV=' + xRec.GetFilter(V) + ' R=' + Rec.GetFilters() + ' RG=' + Format(Rec.FilterGroup()) + ' RV=' + Rec.GetFilter(V));
            end;
        end;
        if Log2.ChainAt('E.BM') then begin
            Log2.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log2.QualA() then
                Log2.Add('PA ' + Rec.ProcA())
            else
                Log2.Add('PA ' + ProcA());
        end;
    end;

    trigger OnAfterModify()
    begin
        if Log2.FgAt('E.AM') then begin
            if Log2.Act() in [1, 2, 3] then begin
                Rec.SetRange(V, 'a');
                if Log2.Act() in [1, 2] then
                    Rec.FilterGroup(2);
                Rec.SetRange(V, 'b');
                if Log2.Act() = 2 then
                    Rec.FilterGroup(0);
            end;
            Log2.Add('X=' + xRec.GetFilters() + ' XG=' + Format(xRec.FilterGroup()) + ' XV=' + xRec.GetFilter(V) + ' R=' + Rec.GetFilters() + ' RG=' + Format(Rec.FilterGroup()) + ' RV=' + Rec.GetFilter(V));
            if Log2.Act() in [1, 4] then begin
                Rec.FilterGroup(0);
                Log2.Add('X0=' + xRec.GetFilters() + ' XG=' + Format(xRec.FilterGroup()) + ' XV=' + xRec.GetFilter(V) + ' R=' + Rec.GetFilters() + ' RG=' + Format(Rec.FilterGroup()) + ' RV=' + Rec.GetFilter(V));
            end;
        end;
    end;

    trigger OnBeforeDelete()
    begin
        Log2.Note('E.BD', Rec.SystemId, xRec.SystemId);
        if Log2.FltAt('E.BD') then begin
            Rec.SetRange(V, 'a');
            Log2.Add('F1=' + xRec.GetFilters());
            case Log2.Act() of
                6:
                    Rec.LockTable();
                7:
                    Rec.FilterGroup(2);
                else
                    Rec.SetCurrentKey(V);
            end;
            Rec.SetRange(V, 'b');
            Log2.Add('F2=' + xRec.GetFilters());
            if Log2.Act() in [6, 7] then
                Log2.Add('R2=' + Rec.GetFilters());
            if Log2.Act() = 7 then begin
                Log2.Add('G2 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
                Rec.FilterGroup(0);
                Log2.Add('F0=' + xRec.GetFilters());
                Log2.Add('R0=' + Rec.GetFilters());
                Log2.Add('G0 x=' + Format(xRec.FilterGroup()) + ' r=' + Format(Rec.FilterGroup()));
            end;
        end;
        if Log2.ChainAt('E.BD') then begin
            Log2.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log2.QualA() then
                Log2.Add('PA ' + Rec.ProcA())
            else
                Log2.Add('PA ' + ProcA());
        end;
    end;

    trigger OnBeforeRename()
    begin
        Log2.Note('E.BR', Rec.SystemId, xRec.SystemId);
        if Log2.ChainAt('E.BR') then begin
            Log2.Add('T x=' + xRec.K + '/' + xRec.V);
            if Log2.QualA() then
                Log2.Add('PA ' + Rec.ProcA())
            else
                Log2.Add('PA ' + ProcA());
        end;
    end;

    var
        Log2: Codeunit "XCS Log";
}

codeunit 96929 "XCS Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        M: Text;
        P: Text;
        A: Integer;
        Rd: Integer;
        R1: Boolean;
        RA: Boolean;
        QA: Boolean;
        QB: Boolean;
        SrcId: Guid;
        OthId: Guid;

    procedure Reset(NewMode: Text; NewPos: Text; NewAct: Integer)
    begin
        Lines := '';
        M := NewMode;
        P := NewPos;
        A := NewAct;
        Rd := 0;
        R1 := false;
        RA := false;
        QA := false;
        QB := false;
    end;

    procedure SetFilterReads(NewReader: Integer; NewRead1: Boolean; NewReadAfterAct: Boolean)
    begin
        Rd := NewReader;
        R1 := NewRead1;
        RA := NewReadAfterAct;
    end;

    procedure SetChain(NewQualA: Boolean; NewQualB: Boolean)
    begin
        QA := NewQualA;
        QB := NewQualB;
    end;

    procedure SetIds(NewSrc: Guid; NewOth: Guid)
    begin
        SrcId := NewSrc;
        OthId := NewOth;
    end;

    procedure Rel(Id: Guid): Text
    begin
        if IsNullGuid(Id) then
            exit('null');
        if Id = SrcId then
            exit('src');
        if Id = OthId then
            exit('oth');
        exit('new');
    end;

    procedure Note(Where: Text; RecId: Guid; XId: Guid)
    var
        Line: Text;
    begin
        if M <> 'sid' then
            exit;
        Line := Where + ' r=' + Rel(RecId) + ' x=' + Rel(XId);
        if (XId = RecId) and not IsNullGuid(XId) then
            Line += ' x=r';
        Add(Line);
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

    procedure ActAt(Where: Text): Boolean
    begin
        exit((M = 'sid') and (P = Where) and (A <> 0));
    end;

    procedure FltAt(Where: Text): Boolean
    begin
        exit((M = 'flt') and (P = Where));
    end;

    procedure FgAt(Where: Text): Boolean
    begin
        exit((M = 'fg') and (P = Where));
    end;

    procedure ChainAt(Where: Text): Boolean
    begin
        exit((M = 'chain') and (P = Where));
    end;

    procedure Act(): Integer
    begin
        exit(A);
    end;

    procedure Reader(): Integer
    begin
        exit(Rd);
    end;

    procedure Read1(): Boolean
    begin
        exit(R1);
    end;

    procedure ReadAfterAct(): Boolean
    begin
        exit(RA);
    end;

    procedure QualA(): Boolean
    begin
        exit(QA);
    end;

    procedure QualB(): Boolean
    begin
        exit(QB);
    end;

    procedure FiltersByValue(Row: Record "XCS Row"): Text
    begin
        exit(Row.GetFilters());
    end;
}

codeunit 96930 "XCS Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XCS Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record "XCS Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XCS Log";
    begin
        Log.Note('S.BI', Rec.SystemId, Rec.XSid());
        if Log.ActAt('S.BI') then
            case Log.Act() of
                1:
                    Rec.Modify();
                2:
                    Rec.Modify(true);
            end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XCS Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBeforeModify(var Rec: Record "XCS Row"; var xRec: Record "XCS Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XCS Log";
    begin
        Log.Note('S.BM', Rec.SystemId, xRec.SystemId);
        Log.Note('S.BM.rp', Rec.SystemId, Rec.XSid());
        if Log.FgAt('S.BM') then begin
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
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XCS Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModify(var Rec: Record "XCS Row"; var xRec: Record "XCS Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XCS Log";
    begin
        if Log.FgAt('S.AM') then begin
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
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XCS Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "XCS Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XCS Log";
    begin
        Log.Note('S.BD', Rec.SystemId, Rec.XSid());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XCS Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure OnBeforeRename(var Rec: Record "XCS Row"; var xRec: Record "XCS Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "XCS Log";
    begin
        Log.Note('S.BR', Rec.SystemId, xRec.SystemId);
        Log.Note('S.BR.rp', Rec.SystemId, Rec.XSid());
    end;
}
