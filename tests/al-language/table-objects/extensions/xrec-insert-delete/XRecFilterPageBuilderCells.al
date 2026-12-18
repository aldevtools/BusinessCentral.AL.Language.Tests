// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in this file: table 86010, table extension 86011, log 86012, test codeunit 86013
// Probe (al-runner PR 10290, review round 3): what of a record that a table procedure got as its trigger's xRec (var parameter X, Cell<n>(xRec, ..)) reaches
//   the view of a FilterPageBuilder. In OnInsert and OnModify of the table (Tbl) and of its extension (Ext) the trigger logs xRec, calls Cell(xRec, setup, sink)
//   and then reads xRec again in the trigger, with a fresh FilterPageBuilder: AddRecord('T', xRec), AddRecordRef('T', xRec as RecordRef) and AddRecord('T', Rec)
//   plus AddField('T', xRec.V, 'a'). Setups: 0 and 1 nothing (sink on X, on xRec by name); 2..5 a by-name field write of V (X.V or xRec.V, sink on X or xRec);
//   6..9 SetRange on V (through X or xRec, sink on X or xRec); 10 C := X; 11 write, then C := X; 12 SetRange, then C.Copy(X); 13 SetRange, then C := X; 14 write
//   by name on xRec, then C := xRec (sink on C); 15 a by-name write of the key. Sinks: 1 AddRecord('T', S); 2 AddRecordRef('T', S as RecordRef); 3 AddRecord('T', Rec),
//   AddField('T', S.V, 'a'), AddField('T', S.K, 'b'); 4 AddRecordRef, then AddField('T', S.V, 'a'); 5 AddRecord('T', S), then AddField('T', S.V) without a text.
//   Every cell logs: pre = xRec as the trigger starts, in = GetView('T') after the sink (inside the procedure), x = xRec after the call, v = xRec.GetView(),
//   rec = Rec, and the three fresh views of xRec in the trigger after the call (ar = AddRecord | AddRecordRef | AddRecord(Rec)+AddField). "V1" stands for
//   "VERSION(1) SORTING(Field1)". Test names: <Tbl|Ext><Mod|Ins>_Setup<n>; each test runs the five sinks, each on fresh rows OLD/sto and B/bee (Mod: Rec.V = 'buf').
// Result: see the assertions (measured on BC 27.5, 28.5 and 29.0 locally; the pull request CI run confirms them).
// BC versions: 27.5, 28.5, 29.0

table 86010 "XFB Tbl"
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
        Log: Codeunit "XFB Log";

    trigger OnInsert()
    var
        F: FilterPageBuilder;
        R: RecordRef;
        Txt: Text;
    begin
        if Log.Pos() = 'T' then begin
            Log.Put('pre x=' + xRec.K + ',' + xRec.V);
            Cell(xRec, Log.Setup(), Log.Sink());
            Log.Put('x=' + xRec.K + ',' + xRec.V + ' v=' + xRec.GetView(false) + ' rec=' + Rec.K + ',' + Rec.V);
            F.AddRecord('T', xRec);
            Txt := F.GetView('T', false);
            Clear(F);
            R.GetTable(xRec);
            F.AddRecordRef('T', R);
            Txt += ' | ' + F.GetView('T', false);
            Clear(F);
            F.AddRecord('T', Rec);
            F.AddField('T', xRec.V, 'a');
            Txt += ' | ' + F.GetView('T', false);
            Log.Put('after ar=' + Txt);
        end;
    end;

    trigger OnModify()
    var
        F: FilterPageBuilder;
        R: RecordRef;
        Txt: Text;
    begin
        if Log.Pos() = 'T' then begin
            Log.Put('pre x=' + xRec.K + ',' + xRec.V);
            Cell(xRec, Log.Setup(), Log.Sink());
            Log.Put('x=' + xRec.K + ',' + xRec.V + ' v=' + xRec.GetView(false) + ' rec=' + Rec.K + ',' + Rec.V);
            F.AddRecord('T', xRec);
            Txt := F.GetView('T', false);
            Clear(F);
            R.GetTable(xRec);
            F.AddRecordRef('T', R);
            Txt += ' | ' + F.GetView('T', false);
            Clear(F);
            F.AddRecord('T', Rec);
            F.AddField('T', xRec.V, 'a');
            Txt += ' | ' + F.GetView('T', false);
            Log.Put('after ar=' + Txt);
        end;
    end;

    procedure Cell(var X: Record "XFB Tbl"; Setup: Integer; Sink: Integer)
    begin
        case Setup of
            0:
                Cell0(X, Sink);
            1:
                Cell1(X, Sink);
            2:
                Cell2(X, Sink);
            3:
                Cell3(X, Sink);
            4:
                Cell4(X, Sink);
            5:
                Cell5(X, Sink);
            6:
                Cell6(X, Sink);
            7:
                Cell7(X, Sink);
            8:
                Cell8(X, Sink);
            9:
                Cell9(X, Sink);
            10:
                Cell10(X, Sink);
            11:
                Cell11(X, Sink);
            12:
                Cell12(X, Sink);
            13:
                Cell13(X, Sink);
            14:
                Cell14(X, Sink);
            15:
                Cell15(X, Sink);
        end;
    end;

    local procedure Cell0(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        case Sink of
            1:
                begin
                    F.AddRecord('T', X);
                end;
            2:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', X.V, 'a');
                    F.AddField('T', X.K, 'b');
                end;
            4:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                    F.AddField('T', X.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', X);
                    F.AddField('T', X.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell1(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        case Sink of
            1:
                begin
                    F.AddRecord('T', xRec);
                end;
            2:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', xRec.V, 'a');
                    F.AddField('T', xRec.K, 'b');
                end;
            4:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                    F.AddField('T', xRec.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', xRec);
                    F.AddField('T', xRec.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell2(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.V := 'xch';
        case Sink of
            1:
                begin
                    F.AddRecord('T', X);
                end;
            2:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', X.V, 'a');
                    F.AddField('T', X.K, 'b');
                end;
            4:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                    F.AddField('T', X.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', X);
                    F.AddField('T', X.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell3(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        xRec.V := 'xch';
        case Sink of
            1:
                begin
                    F.AddRecord('T', xRec);
                end;
            2:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', xRec.V, 'a');
                    F.AddField('T', xRec.K, 'b');
                end;
            4:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                    F.AddField('T', xRec.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', xRec);
                    F.AddField('T', xRec.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell4(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        xRec.V := 'xch';
        case Sink of
            1:
                begin
                    F.AddRecord('T', X);
                end;
            2:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', X.V, 'a');
                    F.AddField('T', X.K, 'b');
                end;
            4:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                    F.AddField('T', X.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', X);
                    F.AddField('T', X.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell5(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.V := 'xch';
        case Sink of
            1:
                begin
                    F.AddRecord('T', xRec);
                end;
            2:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', xRec.V, 'a');
                    F.AddField('T', xRec.K, 'b');
                end;
            4:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                    F.AddField('T', xRec.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', xRec);
                    F.AddField('T', xRec.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell6(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.SetRange(V, 'xf');
        case Sink of
            1:
                begin
                    F.AddRecord('T', X);
                end;
            2:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', X.V, 'a');
                    F.AddField('T', X.K, 'b');
                end;
            4:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                    F.AddField('T', X.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', X);
                    F.AddField('T', X.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell7(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        xRec.SetRange(V, 'xf');
        case Sink of
            1:
                begin
                    F.AddRecord('T', xRec);
                end;
            2:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', xRec.V, 'a');
                    F.AddField('T', xRec.K, 'b');
                end;
            4:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                    F.AddField('T', xRec.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', xRec);
                    F.AddField('T', xRec.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell8(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        xRec.SetRange(V, 'xf');
        case Sink of
            1:
                begin
                    F.AddRecord('T', X);
                end;
            2:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', X.V, 'a');
                    F.AddField('T', X.K, 'b');
                end;
            4:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                    F.AddField('T', X.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', X);
                    F.AddField('T', X.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell9(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.SetRange(V, 'xf');
        case Sink of
            1:
                begin
                    F.AddRecord('T', xRec);
                end;
            2:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', xRec.V, 'a');
                    F.AddField('T', xRec.K, 'b');
                end;
            4:
                begin
                    R.GetTable(xRec);
                    F.AddRecordRef('T', R);
                    F.AddField('T', xRec.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', xRec);
                    F.AddField('T', xRec.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell10(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        C := X;
        case Sink of
            1:
                begin
                    F.AddRecord('T', C);
                end;
            2:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', C.V, 'a');
                    F.AddField('T', C.K, 'b');
                end;
            4:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                    F.AddField('T', C.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', C);
                    F.AddField('T', C.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell11(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.V := 'xch';
        C := X;
        case Sink of
            1:
                begin
                    F.AddRecord('T', C);
                end;
            2:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', C.V, 'a');
                    F.AddField('T', C.K, 'b');
                end;
            4:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                    F.AddField('T', C.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', C);
                    F.AddField('T', C.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell12(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.SetRange(V, 'xf');
        C.Copy(X);
        case Sink of
            1:
                begin
                    F.AddRecord('T', C);
                end;
            2:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', C.V, 'a');
                    F.AddField('T', C.K, 'b');
                end;
            4:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                    F.AddField('T', C.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', C);
                    F.AddField('T', C.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell13(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.SetRange(V, 'xf');
        C := X;
        case Sink of
            1:
                begin
                    F.AddRecord('T', C);
                end;
            2:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', C.V, 'a');
                    F.AddField('T', C.K, 'b');
                end;
            4:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                    F.AddField('T', C.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', C);
                    F.AddField('T', C.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell14(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        xRec.V := 'xch';
        C := xRec;
        case Sink of
            1:
                begin
                    F.AddRecord('T', C);
                end;
            2:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', C.V, 'a');
                    F.AddField('T', C.K, 'b');
                end;
            4:
                begin
                    R.GetTable(C);
                    F.AddRecordRef('T', R);
                    F.AddField('T', C.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', C);
                    F.AddField('T', C.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;

    local procedure Cell15(var X: Record "XFB Tbl"; Sink: Integer)
    var
        C: Record "XFB Tbl";
        F: FilterPageBuilder;
        R: RecordRef;
    begin
        X.K := 'B';
        case Sink of
            1:
                begin
                    F.AddRecord('T', X);
                end;
            2:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                end;
            3:
                begin
                    F.AddRecord('T', Rec);
                    F.AddField('T', X.V, 'a');
                    F.AddField('T', X.K, 'b');
                end;
            4:
                begin
                    R.GetTable(X);
                    F.AddRecordRef('T', R);
                    F.AddField('T', X.V, 'a');
                end;
            5:
                begin
                    F.AddRecord('T', X);
                    F.AddField('T', X.V);
                end;
        end;
        Log.Put('in=' + F.GetView('T', false));
    end;
}

tableextension 86011 "XFB Ext" extends "XFB Tbl"
{
    trigger OnInsert()
    var
        F: FilterPageBuilder;
        R: RecordRef;
        Txt: Text;
    begin
        if Log.Pos() = 'E' then begin
        Log.Put('pre x=' + xRec.K + ',' + xRec.V);
            Rec.Cell(xRec, Log.Setup(), Log.Sink());
        Log.Put('x=' + xRec.K + ',' + xRec.V + ' v=' + xRec.GetView(false) + ' rec=' + Rec.K + ',' + Rec.V);
        F.AddRecord('T', xRec);
        Txt := F.GetView('T', false);
        Clear(F);
        R.GetTable(xRec);
        F.AddRecordRef('T', R);
        Txt += ' | ' + F.GetView('T', false);
        Clear(F);
        F.AddRecord('T', Rec);
        F.AddField('T', xRec.V, 'a');
        Txt += ' | ' + F.GetView('T', false);
        Log.Put('after ar=' + Txt);
        end;
    end;

    trigger OnModify()
    var
        F: FilterPageBuilder;
        R: RecordRef;
        Txt: Text;
    begin
        if Log.Pos() = 'E' then begin
        Log.Put('pre x=' + xRec.K + ',' + xRec.V);
            Rec.Cell(xRec, Log.Setup(), Log.Sink());
        Log.Put('x=' + xRec.K + ',' + xRec.V + ' v=' + xRec.GetView(false) + ' rec=' + Rec.K + ',' + Rec.V);
        F.AddRecord('T', xRec);
        Txt := F.GetView('T', false);
        Clear(F);
        R.GetTable(xRec);
        F.AddRecordRef('T', R);
        Txt += ' | ' + F.GetView('T', false);
        Clear(F);
        F.AddRecord('T', Rec);
        F.AddField('T', xRec.V, 'a');
        Txt += ' | ' + F.GetView('T', false);
        Log.Put('after ar=' + Txt);
        end;
    end;

    var
        Log: Codeunit "XFB Log";
}

codeunit 86012 "XFB Log"
{
    SingleInstance = true;

    var
        PosV: Text;
        SetupV: Integer;
        SinkV: Integer;
        Lines: Text;

    procedure Arm(NewPos: Text; NewSetup: Integer; NewSink: Integer)
    begin
        PosV := NewPos;
        SetupV := NewSetup;
        SinkV := NewSink;
        Lines := '';
    end;

    procedure Pos(): Text
    begin
        exit(PosV);
    end;

    procedure Setup(): Integer
    begin
        exit(SetupV);
    end;

    procedure Sink(): Integer
    begin
        exit(SinkV);
    end;

    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line.Replace('VERSION(1) SORTING(Field1)', 'V1');
    end;

    procedure Take(): Text
    begin
        exit(Lines);
    end;
}

codeunit 86013 "XFB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XFB Log";

    local procedure Reset()
    var
        Tb: Record "XFB Tbl";
    begin
        Tb.DeleteAll();
        Tb.Init();
        Tb.K := 'OLD';
        Tb.V := 'sto';
        Tb.Insert();
        Tb.Init();
        Tb.K := 'B';
        Tb.V := 'bee';
        Tb.Insert();
    end;

    local procedure RunMod(Pos: Text; SetupId: Integer)
    var
        Tb: Record "XFB Tbl";
        Sink: Integer;
    begin
        for Sink := 1 to 5 do begin
            Reset();
            Tb.Get('OLD');
            Tb.V := 'buf';
            Log.Arm(Pos, SetupId, Sink);
            Tb.Modify(true);
            Observer.Observe('sink ' + Format(Sink), Log.Take());
            Log.Arm('', 0, 0);
        end;
    end;

    local procedure RunIns(Pos: Text; SetupId: Integer)
    var
        Tb: Record "XFB Tbl";
        Sink: Integer;
    begin
        for Sink := 1 to 5 do begin
            Reset();
            Tb.Init();
            Tb.K := 'NEW';
            Tb.V := 'buf';
            Log.Arm(Pos, SetupId, Sink);
            Tb.Insert(true);
            Observer.Observe('sink ' + Format(Sink), Log.Take());
            Log.Arm('', 0, 0);
        end;
    end;

    [Test]
    procedure TblMod_Setup0()
    begin
        RunMod('T', 0);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup0()
    begin
        RunMod('E', 0);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup0()
    begin
        RunIns('T', 0);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup0()
    begin
        RunIns('E', 0);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup1()
    begin
        RunMod('T', 1);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup1()
    begin
        RunMod('E', 1);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup1()
    begin
        RunIns('T', 1);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup1()
    begin
        RunIns('E', 1);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup2()
    begin
        RunMod('T', 2);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup2()
    begin
        RunMod('E', 2);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup2()
    begin
        RunIns('T', 2);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup2()
    begin
        RunIns('E', 2);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup3()
    begin
        RunMod('T', 3);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup3()
    begin
        RunMod('E', 3);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup3()
    begin
        RunIns('T', 3);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup3()
    begin
        RunIns('E', 3);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup4()
    begin
        RunMod('T', 4);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup4()
    begin
        RunMod('E', 4);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup4()
    begin
        RunIns('T', 4);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup4()
    begin
        RunIns('E', 4);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup5()
    begin
        RunMod('T', 5);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup5()
    begin
        RunMod('E', 5);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup5()
    begin
        RunIns('T', 5);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup5()
    begin
        RunIns('E', 5);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup6()
    begin
        RunMod('T', 6);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup6()
    begin
        RunMod('E', 6);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup6()
    begin
        RunIns('T', 6);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup6()
    begin
        RunIns('E', 6);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup7()
    begin
        RunMod('T', 7);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup7()
    begin
        RunMod('E', 7);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup7()
    begin
        RunIns('T', 7);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup7()
    begin
        RunIns('E', 7);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup8()
    begin
        RunMod('T', 8);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup8()
    begin
        RunMod('E', 8);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup8()
    begin
        RunIns('T', 8);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup8()
    begin
        RunIns('E', 8);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup9()
    begin
        RunMod('T', 9);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup9()
    begin
        RunMod('E', 9);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup9()
    begin
        RunIns('T', 9);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup9()
    begin
        RunIns('E', 9);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup10()
    begin
        RunMod('T', 10);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup10()
    begin
        RunMod('E', 10);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup10()
    begin
        RunIns('T', 10);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup10()
    begin
        RunIns('E', 10);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup11()
    begin
        RunMod('T', 11);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup11()
    begin
        RunMod('E', 11);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup11()
    begin
        RunIns('T', 11);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup11()
    begin
        RunIns('E', 11);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup12()
    begin
        RunMod('T', 12);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup12()
    begin
        RunMod('E', 12);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(xf)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup12()
    begin
        RunIns('T', 12);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup12()
    begin
        RunIns('E', 12);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(xf)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup13()
    begin
        RunMod('T', 13);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup13()
    begin
        RunMod('E', 13);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,buf v=V1 WHERE(Field2=1(xf)) rec=OLD,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup13()
    begin
        RunIns('T', 13);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup13()
    begin
        RunIns('E', 13);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,buf v=V1 WHERE(Field2=1(xf)) rec=NEW,buf ## after ar=V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(xf)) | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup14()
    begin
        RunMod('T', 14);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup14()
    begin
        RunMod('E', 14);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=OLD,xch v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup14()
    begin
        RunIns('T', 14);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup14()
    begin
        RunIns('E', 14);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=NEW,xch v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblMod_Setup15()
    begin
        RunMod('T', 15);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtMod_Setup15()
    begin
        RunMod('E', 15);
        Observer.Expect('sink 1', 'pre x=OLD,buf ## in=V1 ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=OLD,buf ## in=V1 ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=OLD,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=OLD,buf ## in=V1 WHERE(Field2=1(a)) ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=OLD,buf ## in=V1 ## x=B,buf v=V1 rec=OLD,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure TblIns_Setup15()
    begin
        RunIns('T', 15);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;

    [Test]
    procedure ExtIns_Setup15()
    begin
        RunIns('E', 15);
        Observer.Expect('sink 1', 'pre x=NEW,buf ## in=V1 ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 2', 'pre x=NEW,buf ## in=V1 ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 3', 'pre x=NEW,buf ## in=V1 WHERE(Field1=1(B),Field2=1(a)) ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 4', 'pre x=NEW,buf ## in=V1 WHERE(Field2=1(a)) ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Expect('sink 5', 'pre x=NEW,buf ## in=V1 ## x=B,buf v=V1 rec=NEW,buf ## after ar=V1 | V1 | V1 WHERE(Field2=1(a))');
        Observer.Verify();
    end;
}
