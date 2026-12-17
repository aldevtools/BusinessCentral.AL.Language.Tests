// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 81830..81837 (XRS Own Row, XRS Own Row Ext, XRS Own Log, XRS Own Subs,
//   XRS Own Subs Single, XRS Own Other, XRS Own Help, XRS Own Tests)
// local object: the cells commit, and the table extension fields, their subscribers and the table procedure that read xRec are under
//   test. The shape is a record whose only own write is one Insert, with other writes before or after it, validated once.
// Probe (al-runner issue 6924, follow-up 10733 of runner PR 10433): the xRec an OnAfterValidateEvent subscriber and the table
//   procedure it calls read after Validate(Field, Value), for the three field kinds of XRecRouteMatrix (a table extension field
//   without OnValidate trigger, one with its own OnValidate trigger, a base field without trigger), on a record whose own history is
//   one Insert that other writes surround:
//   - (a) Insert into an empty table, then a write to another table (database record: an Insert or a Modify of the other
//     table; temporary record: an Insert into a database table or into another temporary table);
//   - (b) Insert after a row another variable inserted, committed and not committed;
//   - (c) DeleteAll of a table with rows, then Insert (database: rows of the variable itself, rows committed by another variable;
//     temporary);
//   - neighbors: a row inserted and deleted before the Insert (database and temporary); a variable never read or written over an
//     empty table, a table with another row, and a table with a row at its key.
//   The controls are the Insert into an empty table, database and temporary. Every cell assigns Name := 'mid' after the state and
//   then validates one field. Each cell observes, per reader ('A' the subscriber, 'X' the table procedure it calls), xRec and Rec as
//   Val/Name/Plain/"Ext Plain"/"Ext Trig" (Code fields read upper case).
// Result (BC 27.5, 28.5 and 29.0 identical, all 48 cells): in every state the subscriber and the table procedure read xRec = the
//   record as it was just before the Validate (Val V0, Name mid, the validated field still at its old value), and Rec = the same
//   record with the new value. No state of (a), (b), (c) or the neighbors changes it: a write to another table, a committed or
//   uncommitted row of another variable, a DeleteAll before the Insert, a deleted neighbor row, and a variable never read or written
//   (even over a stored row at its key with other values) all give xRec = the variable's own buffer at the call.
// Not measured: a Commit between the Insert and the Validate; a Modify of the record itself before the Validate.
// BC versions: 27.5, 28.5, 29.0
table 81830 "XRS Own Row"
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
        Log: Codeunit "XRS Own Log";
    begin
        Log.Put('X x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
    end;
}

tableextension 81831 "XRS Own Row Ext" extends "XRS Own Row"
{
    fields
    {
        field(81830; "Ext Plain"; Code[20]) { }
        field(81831; "Ext Trig"; Code[20])
        {
            trigger OnValidate()
            begin
            end;
        }
    }
}

codeunit 81832 "XRS Own Log"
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

    procedure Fmt(Row: Record "XRS Own Row"): Text
    begin
        exit(Row.Val + '/' + Row.Name + '/' + Row.Plain + '/' + Row."Ext Plain" + '/' + Row."Ext Trig");
    end;
}

// The subscriber forms of XRecRouteMatrix: three parameters in a codeunit that is not SingleInstance (the table extension fields),
// (var Rec; var xRec) in a SingleInstance codeunit (the base field).
codeunit 81833 "XRS Own Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XRS Own Row", 'OnAfterValidateEvent', 'Ext Plain', false, false)]
    local procedure AfterExtPlain(var Rec: Record "XRS Own Row"; var xRec: Record "XRS Own Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRS Own Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XRS Own Row", 'OnAfterValidateEvent', 'Ext Trig', false, false)]
    local procedure AfterExtTrig(var Rec: Record "XRS Own Row"; var xRec: Record "XRS Own Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XRS Own Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

codeunit 81834 "XRS Own Subs Single"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Table, Database::"XRS Own Row", 'OnAfterValidateEvent', 'Plain', false, false)]
    local procedure AfterPlain(var Rec: Record "XRS Own Row"; var xRec: Record "XRS Own Row")
    var
        Log: Codeunit "XRS Own Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

// Another table, written between the Insert and the Validate in the (a) cells.
table 81835 "XRS Own Other"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Note; Text[30]) { }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 81836 "XRS Own Help"
{
    // Empties both database tables.
    procedure Clean()
    var
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        R.DeleteAll();
        O.DeleteAll();
    end;

    // The buffer of the cells: key K, Val v0, Name n0, Plain p0, Ext Plain e0, Ext Trig t0.
    procedure Fill(var R: Record "XRS Own Row"; K: Code[20])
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
    procedure Stored(var R: Record "XRS Own Row"; K: Code[20])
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

codeunit 81837 "XRS Own Tests"
{
    Subtype = Test;

    var
        H: Codeunit "XRS Own Help";
        Log: Codeunit "XRS Own Log";

    // Kind 1: the table extension field without trigger, 2: with its own trigger, 3: the base field without trigger.
    local procedure ValidateTwoArguments(var R: Record "XRS Own Row"; Kind: Integer)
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

    // control: Insert into an empty table, then Validate. XRecOwnHistoryCommitModify.al (codeunit 81936) repeats this shape as the
    //   reference row of its own grid; this file holds the matrix of states, that file cites it.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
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
        R: Record "XRS Own Row";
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
        R: Record "XRS Own Row";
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

    // (a) Insert into an empty table, then an Insert into another (database) table, then Validate.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_InsertThenOtherTableWrite()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        O."Code" := 'O1';
        O.Insert();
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
    procedure Db_ExtTrig_InsertThenOtherTableWrite()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        O."Code" := 'O1';
        O.Insert();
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
    procedure Db_Plain_InsertThenOtherTableWrite()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        O."Code" := 'O1';
        O.Insert();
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

    // (a) Insert into an empty table, then a Modify of a row of another table, then Validate.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_InsertThenOtherTableModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        H.Clean();
        O."Code" := 'O1';
        O.Insert();
        H.Fill(R, 'A');
        R.Insert();
        O.Note := 'n';
        O.Modify();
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
    procedure Db_ExtTrig_InsertThenOtherTableModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        H.Clean();
        O."Code" := 'O1';
        O.Insert();
        H.Fill(R, 'A');
        R.Insert();
        O.Note := 'n';
        O.Modify();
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
    procedure Db_Plain_InsertThenOtherTableModify()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        O: Record "XRS Own Other";
    begin
        H.Clean();
        O."Code" := 'O1';
        O.Insert();
        H.Fill(R, 'A');
        R.Insert();
        O.Note := 'n';
        O.Modify();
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

    // (b) another variable inserted row C and it was committed, then Insert of row A.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_InsertAfterCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        Commit();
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
    procedure Db_ExtTrig_InsertAfterCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        Commit();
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
    procedure Db_Plain_InsertAfterCommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        Commit();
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

    // (b) neighbor: another variable inserted row C in the same transaction, then Insert of row A.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_InsertAfterUncommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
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
    procedure Db_ExtTrig_InsertAfterUncommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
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
    procedure Db_Plain_InsertAfterUncommittedRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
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

    // another variable inserted row C and deleted it, then Insert of row A into the empty table.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_InsertAfterOtherRowInsertedAndDeleted()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        C.Delete();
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
    procedure Db_ExtTrig_InsertAfterOtherRowInsertedAndDeleted()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        C.Delete();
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
    procedure Db_Plain_InsertAfterOtherRowInsertedAndDeleted()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        C.Delete();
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

    // (c) database: the variable inserted row C, DeleteAll, then Insert of row A.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_DeleteAllWithRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'C');
        R.Insert();
        R.DeleteAll();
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
    procedure Db_ExtTrig_DeleteAllWithRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'C');
        R.Insert();
        R.DeleteAll();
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
    procedure Db_Plain_DeleteAllWithRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'C');
        R.Insert();
        R.DeleteAll();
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

    // (c) database: rows C and D committed by another variable, DeleteAll on the variable, then Insert of row A.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Db_ExtPlain_DeleteAllOfCommittedRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(C, 'D');
        C.Insert();
        Commit();
        R.DeleteAll();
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
    procedure Db_ExtTrig_DeleteAllOfCommittedRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(C, 'D');
        C.Insert();
        Commit();
        R.DeleteAll();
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
    procedure Db_Plain_DeleteAllOfCommittedRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(C, 'D');
        C.Insert();
        Commit();
        R.DeleteAll();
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

    // control: temporary, Insert into the empty table, then Validate.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Tmp_ExtPlain_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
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
    procedure Tmp_ExtTrig_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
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
    procedure Tmp_Plain_InsertIntoEmpty()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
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

    // (a) temporary: Insert, then an Insert into a database table, then Validate.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Tmp_ExtPlain_InsertThenDatabaseWrite()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
        O: Record "XRS Own Other";
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        O."Code" := 'O1';
        O.Insert();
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
    procedure Tmp_ExtTrig_InsertThenDatabaseWrite()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
        O: Record "XRS Own Other";
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        O."Code" := 'O1';
        O.Insert();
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
    procedure Tmp_Plain_InsertThenDatabaseWrite()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
        O: Record "XRS Own Other";
    begin
        H.Clean();
        H.Fill(T, 'A');
        T.Insert();
        O."Code" := 'O1';
        O.Insert();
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

    // (a) temporary: Insert, then an Insert into another temporary table, then Validate.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Tmp_ExtPlain_InsertThenOtherTemporaryWrite()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
        TmpO: Record "XRS Own Other" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
        TmpO."Code" := 'O1';
        TmpO.Insert();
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
    procedure Tmp_ExtTrig_InsertThenOtherTemporaryWrite()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
        TmpO: Record "XRS Own Other" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
        TmpO."Code" := 'O1';
        TmpO.Insert();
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
    procedure Tmp_Plain_InsertThenOtherTemporaryWrite()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
        TmpO: Record "XRS Own Other" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
        TmpO."Code" := 'O1';
        TmpO.Insert();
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

    // temporary: row C inserted and deleted, then Insert of row A into the empty table.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Tmp_ExtPlain_InsertAfterOwnRowInsertedAndDeleted()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'C');
        T.Insert();
        T.Delete();
        H.Fill(T, 'A');
        T.Insert();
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
    procedure Tmp_ExtTrig_InsertAfterOwnRowInsertedAndDeleted()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'C');
        T.Insert();
        T.Delete();
        H.Fill(T, 'A');
        T.Insert();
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
    procedure Tmp_Plain_InsertAfterOwnRowInsertedAndDeleted()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'C');
        T.Insert();
        T.Delete();
        H.Fill(T, 'A');
        T.Insert();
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

    // (c) temporary: rows C and D, DeleteAll, then Insert of row A.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Tmp_ExtPlain_DeleteAllWithRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'C');
        T.Insert();
        H.Fill(T, 'D');
        T.Insert();
        T.DeleteAll();
        H.Fill(T, 'A');
        T.Insert();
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
    procedure Tmp_ExtTrig_DeleteAllWithRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'C');
        T.Insert();
        H.Fill(T, 'D');
        T.Insert();
        T.DeleteAll();
        H.Fill(T, 'A');
        T.Insert();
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
    procedure Tmp_Plain_DeleteAllWithRowsThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'C');
        T.Insert();
        H.Fill(T, 'D');
        T.Insert();
        T.DeleteAll();
        H.Fill(T, 'A');
        T.Insert();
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

    // never read or written variable, the table is empty.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Fresh_ExtPlain_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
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
    procedure Fresh_ExtTrig_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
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
    procedure Fresh_Plain_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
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

    // never read or written variable, the table holds row C.
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Fresh_ExtPlain_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(R, 'A');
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
    procedure Fresh_ExtTrig_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(R, 'A');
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
    procedure Fresh_Plain_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(R, 'A');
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

    // never read or written variable, the table holds a row at its key A with other values (v9/n9/p9/e9/t9).
    // CLAIM: xRec in the field triggers (A and X) is the variable's own buffer at the Validate call, for all three field kinds.

    [Test]
    procedure Fresh_ExtPlain_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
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
    procedure Fresh_ExtTrig_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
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
    procedure Fresh_Plain_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XRS Own Row";
        C: Record "XRS Own Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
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
}
