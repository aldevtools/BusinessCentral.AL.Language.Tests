// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81930..81936 (XRC Own Row, XRC Own Row Ext, XRC Own Log, XRC Own Subs,
//   XRC Own Subs Single, XRC Own Help, XRC Own Tests)
// local object: the cells commit, and the table extension fields, their subscribers and the table procedure that read xRec are under
//   test. The shape is the one of XRecOwnHistoryStates.al (corpus PR 2170) with the two writes that file did not measure.
// Probe (al-runner issue 6924, runner PR 10433 and issue 10733): the xRec an OnAfterValidateEvent subscriber and the table
//   procedure it calls read after Validate(Field, Value), for the three field kinds of XRecRouteMatrix (a table extension field without
//   OnValidate trigger, one with its own OnValidate trigger, a base field without trigger), on a record whose own history is
//   - a Commit between the Insert and the Validate (plain; followed by a Get; with another variable changing the stored row after the
//     Commit; a committed row of another variable read with Get; temporary);
//   - a Modify of the record itself before the Validate (Modify and Modify(true); Modify then Commit; Commit then Modify; after a Get of a
//     row another variable stored; temporary).
//   The control is the Insert into an empty table. Every cell assigns Name := 'mid' after the state and then validates one field, so the
//   buffer at the call (Name mid) differs from the stored row (Name n0, m1, n8 or n9). Each cell observes, per reader ('A' the
//   subscriber, 'X' the table procedure it calls), xRec and Rec as Val/Name/Plain/"Ext Plain"/"Ext Trig" (Code fields read upper case).
//   The stale-buffer cells (another variable stored Val v8, Name n8) and the Modify cells (Name m1) also observe 'Stored': the row read
//   back with a fresh variable after the Validate (in the temporary cell a variable that shares the temporary table through Copy).
// Result (BC 27.5, 28.5 and 29.0 identical, all 36 cells): in every state the subscriber and the table procedure read xRec = the
//   variable's own buffer at the call (Name mid, the validated field still at its old value), and Rec = the same buffer with the new
//   value. Neither a Commit nor a Modify of the record itself changes it: after Insert and Commit (also followed by a Get, and with
//   another variable changing the stored row to Val v8, Name n8, so the variable is stale) xRec is V0/mid, not the stored row; after
//   Modify or Modify(true) (also with a Commit before or after it, and temporary) xRec is mid, not the modified row (Name m1); after
//   a Get of a row another variable stored (committed, or followed by Name m1 and a Modify) xRec is that row as read (V9)
//   with Name mid.
// Stored (BC 27.5, 28.5 and 29.0 identical, all 21 cells): the row read back with a fresh variable after the Validate is the row as
//   stored before the Validate (Val v8, Name n8 in the stale-buffer cells; Name m1 in the Modify cells, V9 after the Get; the same
//   for the temporary table), never the buffer the Validate changed and never the xRec (Name mid): Validate does not write the row.
// BC versions: 27.5, 28.5, 29.0
table 81930 "XRC Own Row"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Val; Code[20]) { }
        field(3; Name; Text[30]) { }
        field(4; Plain; Code[20]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }

    procedure ReadX()
    var
        Log: Codeunit "XRC Own Log";
    begin
        Log.Put('X x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
    end;
}

tableextension 81931 "XRC Own Row Ext" extends "XRC Own Row"
{
    fields
    {
        field(81930; "Ext Plain"; Code[20]) { }
        field(81931; "Ext Trig"; Code[20])
        {
            trigger OnValidate()
            begin
            end;
        }
    }
}

// The log the subscribers and the table procedure write to: SingleInstance, so every test resets it before the Validate.
codeunit 81932 "XRC Own Log"
{
    SingleInstance = true;

    var
        Got: Text;

    procedure Reset()
    begin
        Got := '';
    end;

    procedure Put(Value: Text)
    begin
        Got += Value + ';';
    end;

    procedure Value(): Text
    begin
        exit(Got);
    end;

    procedure Fmt(Row: Record "XRC Own Row"): Text
    begin
        exit(Row.Val + '/' + Row.Name + '/' + Row.Plain + '/' + Row."Ext Plain" + '/' + Row."Ext Trig");
    end;
}

// The subscriber forms of XRecRouteMatrix: three parameters in a codeunit that is not SingleInstance (the table extension fields),
// (var Rec; var xRec) in a SingleInstance codeunit (the base field).
codeunit 81933 "XRC Own Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XRC Own Row", 'OnAfterValidateEvent', 'Ext Plain', false, false)]
    local procedure AfterExtPlain(var Rec: Record "XRC Own Row"; var xRec: Record "XRC Own Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRC Own Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRC Own Row", 'OnAfterValidateEvent', 'Ext Trig', false, false)]
    local procedure AfterExtTrig(var Rec: Record "XRC Own Row"; var xRec: Record "XRC Own Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRC Own Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

codeunit 81934 "XRC Own Subs Single"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRC Own Row", 'OnAfterValidateEvent', 'Plain', false, false)]
    local procedure AfterPlain(var Rec: Record "XRC Own Row"; var xRec: Record "XRC Own Row")
    var
        Log: Codeunit "XRC Own Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

codeunit 81935 "XRC Own Help"
{
    // Empties the database table.
    procedure Clean()
    var
        R: Record "XRC Own Row";
    begin
        R.DeleteAll();
    end;

    // The buffer of the cells: key K, Val v0, Name n0, Plain p0, Ext Plain e0, Ext Trig t0.
    procedure Fill(var R: Record "XRC Own Row"; K: Code[20])
    begin
        R.Init();
        R."Code" := K;
        R.Val := 'v0';
        R.Name := 'n0';
        R.Plain := 'p0';
        R."Ext Plain" := 'e0';
        R."Ext Trig" := 't0';
    end;

    // A row with other values: key K, Val v9, Name n9, Plain p9, Ext Plain e9, Ext Trig t9.
    procedure Stored(var R: Record "XRC Own Row"; K: Code[20])
    begin
        R.Init();
        R."Code" := K;
        R.Val := 'v9';
        R.Name := 'n9';
        R.Plain := 'p9';
        R."Ext Plain" := 'e9';
        R."Ext Trig" := 't9';
    end;
}

codeunit 81936 "XRC Own Tests"
{
    Subtype = Test;

    var
        H: Codeunit "XRC Own Help";
        Log: Codeunit "XRC Own Log";

    // Kind 1: the table extension field without trigger, 2: with its own trigger, 3: the base field without trigger.
    local procedure ValidateTwoArguments(var R: Record "XRC Own Row"; Kind: Integer)
    begin
        case Kind of
            1:
                R.Validate("Ext Plain", 'e1');
            2:
                R.Validate("Ext Trig", 't1');
            3:
                R.Validate(Plain, 'p1');
        end;
    end;

    // Turns the log 'A x=<xRec> r=<Rec>;X x=<xRec> r=<Rec>;' into observations A xRec, A Rec, X xRec, X Rec in the order logged.
    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Entry: Text;
        Entries: List of [Text];
        Parts: List of [Text];
    begin
        Entries := Log.Value().Split(';');
        foreach Entry in Entries do
            if Entry <> '' then begin
                Parts := Entry.Split(' ');
                Observer.Observe(Parts.Get(1) + ' xRec', CopyStr(Parts.Get(2), 3));
                Observer.Observe(Parts.Get(1) + ' Rec', CopyStr(Parts.Get(3), 3));
            end;
    end;

    // control: Insert into an empty table, then Validate (the shape of corpus PR 2170).

    [Test]
    procedure Db_ExtPlain_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Verify();
    end;

    // Commit: Insert, Commit, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Verify();
    end;

    // Commit: Insert, Commit, Get of the same row by the variable, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertCommitThenGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Get('A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertCommitThenGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Get('A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertCommitThenGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Get('A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Verify();
    end;

    // Commit: Insert, Commit, another variable changes the stored row (Val v8, Name n8), then Validate on the stale variable.

    [Test]
    procedure Db_ExtPlain_InsertCommitThenOtherVariableModifies()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        C.Get('A');
        C.Val := 'v8';
        C.Name := 'n8';
        C.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('Stored', 'V8/n8/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertCommitThenOtherVariableModifies()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        C.Get('A');
        C.Val := 'v8';
        C.Name := 'n8';
        C.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('Stored', 'V8/n8/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertCommitThenOtherVariableModifies()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        C.Get('A');
        C.Val := 'v8';
        C.Name := 'n8';
        C.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('Stored', 'V8/n8/P0/E0/T0');
        Observer.Verify();
    end;

    // Commit: another variable inserted row A with other values (v9/n9/p9/e9/t9) and committed, the variable reads it with Get, then Validate.

    [Test]
    procedure Db_ExtPlain_CommittedRowThenGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        Commit();
        R.Get('A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('A Rec', 'V9/mid/P9/E1/T9');
        Observer.Expect('X xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('X Rec', 'V9/mid/P9/E1/T9');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_CommittedRowThenGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        Commit();
        R.Get('A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('A Rec', 'V9/mid/P9/E9/T1');
        Observer.Expect('X xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('X Rec', 'V9/mid/P9/E9/T1');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_CommittedRowThenGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        Commit();
        R.Get('A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('A Rec', 'V9/mid/P1/E9/T9');
        Observer.Expect('X xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('X Rec', 'V9/mid/P1/E9/T9');
        Observer.Verify();
    end;

    // Modify: Insert, Name m1, Modify of the record itself, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    // Modify: Insert, Name m1, Modify(true) of the record itself, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify(true);
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify(true);
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify(true);
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    // Modify and Commit: Insert, Name m1, Modify, Commit, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertModifyThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify();
        Commit();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertModifyThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify();
        Commit();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertModifyThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'm1';
        R.Modify();
        Commit();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    // Commit and Modify: Insert, Commit, Name m1, Modify, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertCommitThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_InsertCommitThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_InsertCommitThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        Commit();
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    // Modify: another variable inserted row A with other values (v9/n9/p9/e9/t9), the variable reads it with Get, Name m1, Modify, then Validate.

    [Test]
    procedure Db_ExtPlain_GetThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        R.Get('A');
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('A Rec', 'V9/mid/P9/E1/T9');
        Observer.Expect('X xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('X Rec', 'V9/mid/P9/E1/T9');
        Observer.Expect('Stored', 'V9/m1/P9/E9/T9');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_GetThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        R.Get('A');
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('A Rec', 'V9/mid/P9/E9/T1');
        Observer.Expect('X xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('X Rec', 'V9/mid/P9/E9/T1');
        Observer.Expect('Stored', 'V9/m1/P9/E9/T9');
        Observer.Verify();
    end;

    [Test]
    procedure Db_Plain_GetThenModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRC Own Row";
        C: Record "XRC Own Row";
        S: Record "XRC Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        R.Get('A');
        R.Name := 'm1';
        R.Modify();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        ObserveLog(Observer);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('A Rec', 'V9/mid/P1/E9/T9');
        Observer.Expect('X xRec', 'V9/mid/P9/E9/T9');
        Observer.Expect('X Rec', 'V9/mid/P1/E9/T9');
        Observer.Expect('Stored', 'V9/m1/P9/E9/T9');
        Observer.Verify();
    end;

    // Modify, temporary: Insert, Name m1, Modify, then Validate.

    [Test]
    procedure Tmp_ExtPlain_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRC Own Row" temporary;
        S: Record "XRC Own Row" temporary;
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        T.Name := 'm1';
        T.Modify();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 1);
        ObserveLog(Observer);
        S.Copy(T, true);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRC Own Row" temporary;
        S: Record "XRC Own Row" temporary;
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        T.Name := 'm1';
        T.Modify();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 2);
        ObserveLog(Observer);
        S.Copy(T, true);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Plain_InsertThenModify()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRC Own Row" temporary;
        S: Record "XRC Own Row" temporary;
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        T.Name := 'm1';
        T.Modify();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 3);
        ObserveLog(Observer);
        S.Copy(T, true);
        S.Get('A');
        Observer.Observe('Stored', Log.Fmt(S));
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('Stored', 'V0/m1/P0/E0/T0');
        Observer.Verify();
    end;

    // Commit, temporary: Insert, Commit, then Validate.

    [Test]
    procedure Tmp_ExtPlain_InsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRC Own Row" temporary;
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        Commit();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 1);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E1/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E1/T0');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_InsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRC Own Row" temporary;
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        Commit();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 2);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P0/E0/T1');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P0/E0/T1');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_Plain_InsertThenCommit()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRC Own Row" temporary;
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        Commit();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 3);
        ObserveLog(Observer);
        Observer.Expect('A xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('A Rec', 'V0/mid/P1/E0/T0');
        Observer.Expect('X xRec', 'V0/mid/P0/E0/T0');
        Observer.Expect('X Rec', 'V0/mid/P1/E0/T0');
        Observer.Verify();
    end;
}
