// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 82020..82024 (BTE Code, BTE Line, BTE Code Ext, BTE Log,
//   BTE Other Record Tests)
// local object: a table's procedures that hand a local record of another table by value to a procedure of the same table (and of a
//   table extension of it) are what is under test.
// Probe (al-runner issue 8973, group E): a procedure of a table calls another procedure of the same table and hands it, by value, a
//   local record of ANOTHER table that holds group 0 SetRange filters and was set up by Init and field assignments (no read). The
//   shape of Base Application's table 175 "Standard Vendor Purchase Code": ApplyStdCodesToPurchaseLines calls its own
//   GetNextLineNo(PurchLine). ByValueTableProcedureView.al measured callers that are a codeunit or a third table, not the callee's
//   own table. Cells:
//   - the issue's shape: two group 0 filters and Init, the callee called without a receiver;
//   - no filter (control); a declared secondary key read descending with one filter; a filter in group 2;
//   - the callee called with a receiver (Rec.GetNextLineNo(Line));
//   - the path started by the table's OnInsert trigger;
//   - the record a global variable of the table;
//   - the record after a FindSet read (a current row) instead of Init;
//   - a table extension procedure handing its local record to a local procedure of the extension.
//   The callee reads (callee) its filter group, the filters of groups -1 to 6, Count, key, order, the fields and GetView; then (own)
//   sets its own filter on Doc No. and reads FindLast; the caller's record after the call (caller after).
// Facts (observed on a local BC 29.0 W1 Linux container; 27.5 and 28.5 by the local observe runs and the corpus CI):
//   - the callee's by-value copy has the view of a fresh record (no filter in groups -1 to 6, filter group 0, the primary key,
//     ascending, Count of the whole table) and the field values set by Init and the assignments (Line No. 0), or the FindSet row;
//   - its own filter and FindLast give the last line of the document; the caller keeps its filters, filter group, key and order;
//   - the same with no receiver and the receiver form, from a procedure and from OnInsert, a local and a global record, and in a
//     table extension.
// BC versions: 27.5, 28.5, 29.0
table 82020 "BTE Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Doc No."; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    var
        GlobalLine: Record "BTE Line";

    trigger OnInsert()
    begin
        ApplyLines('plain');
    end;

    procedure ApplyLines(Shape: Text)
    var
        Line: Record "BTE Line";
        Log: Codeunit "BTE Log";
        NextNo: Integer;
    begin
        if Shape = 'global' then begin
            ApplyGlobal();
            exit;
        end;
        case Shape of
            'plain', 'receiver':
                begin
                    Line.SetRange("Doc No.", "Doc No.");
                    Line.SetRange(Kind, 'K1');
                end;
            'keydesc':
                begin
                    Line.SetCurrentKey(Kind, "Line No.");
                    Line.Ascending(false);
                    Line.SetRange("Doc No.", "Doc No.");
                end;
            'group2':
                begin
                    Line.FilterGroup(2);
                    Line.SetRange("Doc No.", "Doc No.");
                    Line.FilterGroup(0);
                end;
            'findset':
                begin
                    Line.SetRange("Doc No.", "Doc No.");
                    Line.SetRange(Kind, 'K1');
                    Line.FindSet();
                end;
        end;
        if Shape <> 'findset' then begin
            Line.Init();
            Line."Doc No." := "Doc No.";
            Line.Kind := 'K1';
            Line.Descr := 'new';
        end;
        if Shape = 'receiver' then
            NextNo := Rec.GetNextLineNo(Line)
        else
            NextNo := GetNextLineNo(Line);
        Log.Put('caller after', Log.Describe(Line) + ' next=' + Format(NextNo));
    end;

    local procedure ApplyGlobal()
    var
        Log: Codeunit "BTE Log";
        NextNo: Integer;
    begin
        Clear(GlobalLine);
        GlobalLine.SetRange("Doc No.", "Doc No.");
        GlobalLine.SetRange(Kind, 'K1');
        GlobalLine.Init();
        GlobalLine."Doc No." := "Doc No.";
        GlobalLine.Kind := 'K1';
        GlobalLine.Descr := 'new';
        NextNo := GetNextLineNo(GlobalLine);
        Log.Put('caller after', Log.Describe(GlobalLine) + ' next=' + Format(NextNo));
    end;

    procedure GetNextLineNo(Line: Record "BTE Line"): Integer
    var
        Log: Codeunit "BTE Log";
    begin
        Log.Put('callee', Log.Describe(Line));
        Line.SetRange("Doc No.", Line."Doc No.");
        if Line.FindLast() then;
        Log.Put('own', Log.Describe(Line));
        exit(Line."Line No." + 10000);
    end;
}

table 82021 "BTE Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Kind; Code[10]) { }
        field(4; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
        key(ByKind; Kind, "Line No.") { }
    }
}

tableextension 82022 "BTE Code Ext" extends "BTE Code"
{
    procedure ExtApplyLines()
    var
        Line: Record "BTE Line";
        Log: Codeunit "BTE Log";
        NextNo: Integer;
    begin
        Line.SetRange("Doc No.", "Doc No.");
        Line.SetRange(Kind, 'K1');
        Line.Init();
        Line."Doc No." := "Doc No.";
        Line.Kind := 'K1';
        Line.Descr := 'new';
        NextNo := ExtNextLineNo(Line);
        Log.Put('caller after', Log.Describe(Line) + ' next=' + Format(NextNo));
    end;

    local procedure ExtNextLineNo(Line: Record "BTE Line"): Integer
    var
        Log: Codeunit "BTE Log";
    begin
        Log.Put('callee', Log.Describe(Line));
        Line.SetRange("Doc No.", Line."Doc No.");
        if Line.FindLast() then;
        Log.Put('own', Log.Describe(Line));
        exit(Line."Line No." + 10000);
    end;
}

codeunit 82023 "BTE Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Slot: Text; Value: Text)
    begin
        Entries.Set(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not called)');
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;

    procedure Describe(var R: Record "BTE Line"): Text
    var
        G: Integer;
        Grp: Integer;
        F: Text;
        Res: Text;
    begin
        Grp := R.FilterGroup();
        Res := 'temp=' + Format(R.IsTemporary());
        for G := -1 to 6 do begin
            R.FilterGroup(G);
            F := R.GetFilters();
            if F <> '' then
                Res += StrSubstNo(' g%1={%2}', G, F);
        end;
        R.FilterGroup(Grp);
        Res += StrSubstNo(' grp=%1 n=%2 key=%3 asc=%4', Grp, R.Count(), R.CurrentKey(), R.Ascending());
        Res += StrSubstNo(' row=%1/%2 kind=%3 descr=%4', R."Doc No.", R."Line No.", R.Kind, R.Descr);
        exit(Res + ' view=' + R.GetView());
    end;
}

codeunit 82024 "BTE Other Record Tests"
{
    Subtype = Test;

    local procedure Setup(var C: Record "BTE Code")
    var
        L: Record "BTE Line";
        Log: Codeunit "BTE Log";
    begin
        Log.Reset();
        C.DeleteAll();
        L.DeleteAll();
        AddLine('D1', 10000, 'K1');
        AddLine('D1', 20000, 'K2');
        AddLine('D1', 30000, 'K1');
        AddLine('D2', 10000, 'K1');
        C."Code" := 'S1';
        C."Doc No." := 'D1';
        C.Insert(false);
    end;

    local procedure AddLine(DocNo: Code[10]; LineNo: Integer; NewKind: Code[10])
    var
        L: Record "BTE Line";
    begin
        L."Doc No." := DocNo;
        L."Line No." := LineNo;
        L.Kind := NewKind;
        L.Descr := 'old';
        L.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "BTE Log";
    begin
        Observer.Observe('callee', Log.Take('callee'));
        Observer.Observe('own', Log.Take('own'));
        Observer.Observe('caller after', Log.Take('caller after'));
    end;

    [Test]
    procedure OwnProc_TwoGroup0Filters_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('plain');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1),Kind=FILTER(K1)) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_NoFilter_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('none');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_SecondaryKeyDesc_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('keydesc');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Kind,Line No. asc=No row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Kind,Line No.) ORDER(Descending) WHERE(Doc No.=FILTER(D1)) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_Group2Filter_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('group2');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g2={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_ReceiverForm_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('receiver');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1),Kind=FILTER(K1)) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_FromOnInsert_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C."Code" := 'S2';
        C.Insert(true);
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1),Kind=FILTER(K1)) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_GlobalRecord_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('global');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1),Kind=FILTER(K1)) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure OwnProc_FindSetRow()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ApplyLines('findset');
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/10000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=D1/10000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1),Kind=FILTER(K1)) next=40000');
        Observer.Verify();
    end;

    [Test]
    procedure TableExtProc_TwoGroup0Filters_Init()
    var
        C: Record "BTE Code";
        Observer: Codeunit "Probe Observer";
    begin
        Setup(C);
        C.ExtApplyLines();
        ObserveAll(Observer);
        Observer.Expect('callee', 'temp=No grp=0 n=4 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('own', 'temp=No g0={Doc No.: D1} grp=0 n=3 key=Doc No.,Line No. asc=Yes row=D1/30000 kind=K1 descr=old view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1))');
        Observer.Expect('caller after', 'temp=No g0={Doc No.: D1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=D1/0 kind=K1 descr=new view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(D1),Kind=FILTER(K1)) next=40000');
        Observer.Verify();
    end;
}
