// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 56320..56321, 56326 and 50312..50315 (LT XHB Row, LT XHB Row Ext, LT XHB Log, LT XHB Helper,
//   LT XHB Runner, LT XHB Subs, LT XHB Frames Tests)
// local object: the field trigger, table procedures, table extension procedure, codeunits and subscribers that read xRec are what is
//   under test.
// Probe (al-runner pull request 10203, review round 1; al-runner issue 6924): which xRec each frame between a field trigger and an
//   event raise reads. A stored row R1 (Val OLD, Name OLDN) is read with Get, Name is set to MID, then Validate(Val, 'NEW'). The field
//   trigger logs T, calls a table procedure P that raises OnBeforeCheck(var Rec), the subscriber calls a table extension procedure (E)
//   and a table procedure (Q), P logs P2 after the raise, the trigger logs T2. Every site logs xRec and Rec as Code/Val/Name. Cells:
//   - the trigger calls P directly; through a codeunit procedure with Rec by var; with Rec by value; through Codeunit.Run(Rec) of a
//     TableNo codeunit (U = its OnRun); `if Codeunit.Run(...)` inside the write transaction and after a Commit; `if TryProc(var Rec)`,
//     `if TryProc(Rec)` by value, and TryProc as a statement;
//   - a subscriber of a first event that calls Rec.Proc raising the second event (F, E1);
//   - a codeunit publisher with a var Rec parameter (CE, CQ);
//   - each cell again on a fresh record that was never inserted (R2, Val OLD, Name MID).
// Facts:
//   - by var, through Codeunit.Run, through a TryFunction with a var parameter, as a statement, and through events every site reads
//     the trigger's xRec (R1/OLD/MID, fresh: R2/OLD/MID);
//   - every copy by value (codeunit procedure, TryFunction) has a blank xRec (//) at P, E, Q and P2; the trigger keeps its xRec at T2;
//   - `if Codeunit.Run(...)` inside the write transaction raises an error and OnRun is not reached; after Commit it runs (run=ok) with
//     the trigger's xRec at every site.
// BC versions: 27.5, 28.5, 29.0

table 56320 "LT XHB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XHB Log";
                Helper: Codeunit "LT XHB Helper";
            begin
                Log.Add('T x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
                case Log.Mode() of
                    'direct':
                        RaiseProc();
                    'cu-var':
                        Helper.ViaVar(Rec);
                    'cu-val':
                        Helper.ViaVal(Rec);
                    'run':
                        Codeunit.Run(Codeunit::"LT XHB Runner", Rec);
                    'run-used':
                        if Codeunit.Run(Codeunit::"LT XHB Runner", Rec) then
                            Log.Add('run=ok')
                        else
                            Log.Add('run=fail');
                    'try-var':
                        if Helper.TryVar(Rec) then
                            Log.Add('try=ok')
                        else
                            Log.Add('try=fail');
                    'try-val':
                        if Helper.TryVal(Rec) then
                            Log.Add('try=ok')
                        else
                            Log.Add('try=fail');
                    'try-stmt':
                        Helper.TryVar(Rec);
                    'event2':
                        RaiseFirst();
                    'cu-event':
                        Helper.RaiseCu(Rec);
                end;
                Log.Add('T2 x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
            end;
        }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    procedure Fmt(R: Record "LT XHB Row"): Text
    begin
        exit(R."Code" + '/' + R.Val + '/' + R.Name);
    end;

    procedure RaiseProc()
    var
        Log: Codeunit "LT XHB Log";
        IsHandled: Boolean;
    begin
        Log.Add('P x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
        OnBeforeCheck(Rec, IsHandled);
        Log.Add('P2 x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
    end;

    procedure RaiseFirst()
    var
        Log: Codeunit "LT XHB Log";
    begin
        Log.Add('F x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
        OnFirst(Rec);
    end;

    procedure TblRead(Tag: Text)
    var
        Log: Codeunit "LT XHB Log";
    begin
        Log.Add(Tag + ' x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeCheck(var Row: Record "LT XHB Row"; var IsHandled: Boolean)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnFirst(var Row: Record "LT XHB Row")
    begin
    end;
}

tableextension 56321 "LT XHB Row Ext" extends "LT XHB Row"
{
    procedure ExtRead(Tag: Text)
    var
        Log: Codeunit "LT XHB Log";
    begin
        Log.Add(Tag + ' x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
    end;
}

codeunit 50312 "LT XHB Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        CurMode: Text;

    procedure Reset(NewMode: Text)
    begin
        Lines := '';
        CurMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurMode);
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Text(): Text
    begin
        exit(Lines);
    end;
}

codeunit 50313 "LT XHB Helper"
{
    procedure ViaVar(var R: Record "LT XHB Row")
    begin
        R.RaiseProc();
    end;

    procedure ViaVal(R: Record "LT XHB Row")
    begin
        R.RaiseProc();
    end;

    [TryFunction]
    procedure TryVar(var R: Record "LT XHB Row")
    begin
        R.RaiseProc();
    end;

    [TryFunction]
    procedure TryVal(R: Record "LT XHB Row")
    begin
        R.RaiseProc();
    end;

    procedure RaiseCu(var R: Record "LT XHB Row")
    begin
        OnCuEvent(R);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCuEvent(var Row: Record "LT XHB Row")
    begin
    end;
}

codeunit 50314 "LT XHB Runner"
{
    TableNo = "LT XHB Row";

    trigger OnRun()
    begin
        Rec.TblRead('U');
        Rec.RaiseProc();
    end;
}

codeunit 50315 "LT XHB Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XHB Row", 'OnBeforeCheck', '', false, false)]
    local procedure OnBeforeCheck(var Row: Record "LT XHB Row"; var IsHandled: Boolean)
    begin
        Row.ExtRead('E');
        Row.TblRead('Q');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XHB Row", 'OnFirst', '', false, false)]
    local procedure OnFirst(var Row: Record "LT XHB Row")
    begin
        Row.ExtRead('E1');
        Row.RaiseProc();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT XHB Helper", 'OnCuEvent', '', false, false)]
    local procedure OnCuEvent(var Row: Record "LT XHB Row")
    begin
        Row.ExtRead('CE');
        Row.TblRead('CQ');
    end;
}

codeunit 56326 "LT XHB Frames Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XHB Log";

    local procedure RunGet(Mode: Text; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT XHB Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Code" := 'R1';
        Row.Val := 'OLD';
        Row.Name := 'OLDN';
        Row.Insert(false);
        Log.Reset(Mode);
        Row.Get('R1');
        Row.Name := 'MID';
        Row.Validate(Val, 'NEW');
        Observer.Observe('log', Log.Text());
        Observer.Observe('rec', Row.Fmt(Row));
    end;

    local procedure RunFresh(Mode: Text; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT XHB Row";
    begin
        Row.DeleteAll();
        Log.Reset(Mode);
        Row.Init();
        Row."Code" := 'R2';
        Row.Val := 'OLD';
        Row.Name := 'MID';
        Row.Validate(Val, 'NEW');
        Observer.Observe('log', Log.Text());
        Observer.Observe('rec', Row.Fmt(Row));
    end;

    [Test]
    procedure Get_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('direct', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_CodeunitVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('cu-var', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_CodeunitValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('cu-val', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;P x=// r=R1/NEW/MID;E x=// r=R1/NEW/MID;Q x=// r=R1/NEW/MID;P2 x=// r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_CodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('run', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;U x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_CodeunitRunUsed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XHB Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Code" := 'R1';
        Row.Val := 'OLD';
        Row.Name := 'OLDN';
        Row.Insert(false);
        Log.Reset('run-used');
        Row.Get('R1');
        Row.Name := 'MID';
        asserterror Row.Validate(Val, 'NEW');
        Observer.Observe('error', Format(GetLastErrorText() <> ''));
        ClearLastError();
        Observer.Observe('log', Log.Text());
        Observer.Expect('error', 'Yes');
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Verify();
    end;

    [Test]
    procedure Committed_CodeunitRunUsed()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XHB Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Code" := 'R1';
        Row.Val := 'OLD';
        Row.Name := 'OLDN';
        Row.Insert(false);
        Commit();
        Log.Reset('run-used');
        Row.Get('R1');
        Row.Name := 'MID';
        Row.Validate(Val, 'NEW');
        Observer.Observe('log', Log.Text());
        Observer.Observe('rec', Row.Fmt(Row));
        Row.DeleteAll();
        Commit();
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;U x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;run=ok;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_TryVarUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('try-var', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;try=ok;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_TryValueUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('try-val', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;P x=// r=R1/NEW/MID;E x=// r=R1/NEW/MID;Q x=// r=R1/NEW/MID;P2 x=// r=R1/NEW/MID;try=ok;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_TryStatement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('try-stmt', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_SecondEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('event2', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;F x=R1/OLD/MID r=R1/NEW/MID;E1 x=R1/OLD/MID r=R1/NEW/MID;P x=R1/OLD/MID r=R1/NEW/MID;E x=R1/OLD/MID r=R1/NEW/MID;Q x=R1/OLD/MID r=R1/NEW/MID;P2 x=R1/OLD/MID r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Get_CodeunitEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunGet('cu-event', Observer);
        Observer.Expect('log', 'T x=R1/OLD/MID r=R1/NEW/MID;CE x=R1/OLD/MID r=R1/NEW/MID;CQ x=R1/OLD/MID r=R1/NEW/MID;T2 x=R1/OLD/MID r=R1/NEW/MID;');
        Observer.Expect('rec', 'R1/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('direct', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;P x=R2/OLD/MID r=R2/NEW/MID;E x=R2/OLD/MID r=R2/NEW/MID;Q x=R2/OLD/MID r=R2/NEW/MID;P2 x=R2/OLD/MID r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_CodeunitVar()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('cu-var', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;P x=R2/OLD/MID r=R2/NEW/MID;E x=R2/OLD/MID r=R2/NEW/MID;Q x=R2/OLD/MID r=R2/NEW/MID;P2 x=R2/OLD/MID r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_CodeunitValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('cu-val', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;P x=// r=R2/NEW/MID;E x=// r=R2/NEW/MID;Q x=// r=R2/NEW/MID;P2 x=// r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_CodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('run', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;U x=R2/OLD/MID r=R2/NEW/MID;P x=R2/OLD/MID r=R2/NEW/MID;E x=R2/OLD/MID r=R2/NEW/MID;Q x=R2/OLD/MID r=R2/NEW/MID;P2 x=R2/OLD/MID r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_TryVarUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('try-var', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;P x=R2/OLD/MID r=R2/NEW/MID;E x=R2/OLD/MID r=R2/NEW/MID;Q x=R2/OLD/MID r=R2/NEW/MID;P2 x=R2/OLD/MID r=R2/NEW/MID;try=ok;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_TryValueUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('try-val', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;P x=// r=R2/NEW/MID;E x=// r=R2/NEW/MID;Q x=// r=R2/NEW/MID;P2 x=// r=R2/NEW/MID;try=ok;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_TryStatement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('try-stmt', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;P x=R2/OLD/MID r=R2/NEW/MID;E x=R2/OLD/MID r=R2/NEW/MID;Q x=R2/OLD/MID r=R2/NEW/MID;P2 x=R2/OLD/MID r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_SecondEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('event2', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;F x=R2/OLD/MID r=R2/NEW/MID;E1 x=R2/OLD/MID r=R2/NEW/MID;P x=R2/OLD/MID r=R2/NEW/MID;E x=R2/OLD/MID r=R2/NEW/MID;Q x=R2/OLD/MID r=R2/NEW/MID;P2 x=R2/OLD/MID r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Fresh_CodeunitEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunFresh('cu-event', Observer);
        Observer.Expect('log', 'T x=R2/OLD/MID r=R2/NEW/MID;CE x=R2/OLD/MID r=R2/NEW/MID;CQ x=R2/OLD/MID r=R2/NEW/MID;T2 x=R2/OLD/MID r=R2/NEW/MID;');
        Observer.Expect('rec', 'R2/NEW/MID');
        Observer.Verify();
    end;
}
