// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: none; own objects 81830..81837 (XRS Own Row, XRS Own Row Ext, XRS Own Log, XRS Own Subs, XRS Own Subs Single,
//   XRS Own Other, XRS Own Help, XRS Own Tests)
// local object: the cells commit, and the table extension fields, their subscribers and the table procedure that read xRec are under
//   test.
// Probe (al-runner issue 6924, follow-up 10733 of runner PR 10433): the xRec an OnAfterValidateEvent subscriber and the table
//   procedure it calls read after Validate(Field, Value), for the three field kinds of XRecRouteMatrix (a table extension field
//   without OnValidate trigger, one with its own OnValidate trigger, a base field without trigger), on a record whose own history is
//   one Insert that other writes surround:
//   - (a) Insert into an empty table, then a write to another table (Insert, Modify; database and temporary records);
//   - (b) Insert after a row another variable inserted, committed and not committed;
//   - (c) DeleteAll of a table with rows, then Insert (database: rows of the variable itself, rows committed by another variable;
//     temporary);
//   - neighbors: a row inserted and deleted before the Insert (database and temporary); a variable never read or written over an
//     empty table, a table with another row, and a table with a row at its key.
//   The controls are the Insert into an empty table, database and temporary. Every cell assigns Name := 'mid' after the state and
//   then validates one field. Each cell logs 'A' the subscriber and 'X' the table procedure as x=<xRec> r=<Rec>, a record as
//   Val/Name/Plain/"Ext Plain"/"Ext Trig" (Code fields read upper case).
// Facts: see the Expect lines.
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
    var
        Log: Codeunit "XRS Own Log";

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

    procedure Expect(Want: Text)
    begin
        if Log.Value() <> Want then
            Error('xRec read %1, expected %2', Log.Value(), Want);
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

    // control: Insert into an empty table, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertIntoEmpty()
    var
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_InsertIntoEmpty()
    var
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_InsertIntoEmpty()
    var
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Insert();
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (a) Insert into an empty table, then an Insert into another (database) table, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertThenOtherTableWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_InsertThenOtherTableWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_InsertThenOtherTableWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (a) Insert into an empty table, then a Modify of a row of another table, then Validate.

    [Test]
    procedure Db_ExtPlain_InsertThenOtherTableModify()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_InsertThenOtherTableModify()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_InsertThenOtherTableModify()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (b) another variable inserted row C and it was committed, then Insert of row A.

    [Test]
    procedure Db_ExtPlain_InsertAfterCommittedRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_InsertAfterCommittedRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_InsertAfterCommittedRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (b) neighbor: another variable inserted row C in the same transaction, then Insert of row A.

    [Test]
    procedure Db_ExtPlain_InsertAfterUncommittedRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_InsertAfterUncommittedRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_InsertAfterUncommittedRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // another variable inserted row C and deleted it, then Insert of row A into the empty table.

    [Test]
    procedure Db_ExtPlain_InsertAfterOtherRowInsertedAndDeleted()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_InsertAfterOtherRowInsertedAndDeleted()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_InsertAfterOtherRowInsertedAndDeleted()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (c) database: the variable inserted row C, DeleteAll, then Insert of row A.

    [Test]
    procedure Db_ExtPlain_DeleteAllWithRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_DeleteAllWithRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_DeleteAllWithRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (c) database: rows C and D committed by another variable, DeleteAll on the variable, then Insert of row A.

    [Test]
    procedure Db_ExtPlain_DeleteAllOfCommittedRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Db_ExtTrig_DeleteAllOfCommittedRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Db_Plain_DeleteAllOfCommittedRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // control: temporary, Insert into the empty table, then Validate.

    [Test]
    procedure Tmp_ExtPlain_InsertIntoEmpty()
    var
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Tmp_ExtTrig_InsertIntoEmpty()
    var
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Tmp_Plain_InsertIntoEmpty()
    var
        T: Record "XRS Own Row" temporary;
    begin
        H.Fill(T, 'A');
        T.Insert();
        T.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(T, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (a) temporary: Insert, then an Insert into a database table, then Validate.

    [Test]
    procedure Tmp_ExtPlain_InsertThenDatabaseWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Tmp_ExtTrig_InsertThenDatabaseWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Tmp_Plain_InsertThenDatabaseWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (a) temporary: Insert, then an Insert into another temporary table, then Validate.

    [Test]
    procedure Tmp_ExtPlain_InsertThenOtherTemporaryWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Tmp_ExtTrig_InsertThenOtherTemporaryWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Tmp_Plain_InsertThenOtherTemporaryWrite()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // temporary: row C inserted and deleted, then Insert of row A into the empty table.

    [Test]
    procedure Tmp_ExtPlain_InsertAfterOwnRowInsertedAndDeleted()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Tmp_ExtTrig_InsertAfterOwnRowInsertedAndDeleted()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Tmp_Plain_InsertAfterOwnRowInsertedAndDeleted()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // (c) temporary: rows C and D, DeleteAll, then Insert of row A.

    [Test]
    procedure Tmp_ExtPlain_DeleteAllWithRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Tmp_ExtTrig_DeleteAllWithRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Tmp_Plain_DeleteAllWithRowsThenInsert()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // never read or written variable, the table is empty.

    [Test]
    procedure Fresh_ExtPlain_EmptyTable()
    var
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 1);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Fresh_ExtTrig_EmptyTable()
    var
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 2);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Fresh_Plain_EmptyTable()
    var
        R: Record "XRS Own Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        R.Name := 'mid';
        Log.Reset();
        ValidateTwoArguments(R, 3);
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // never read or written variable, the table holds row C.

    [Test]
    procedure Fresh_ExtPlain_TableWithOtherRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Fresh_ExtTrig_TableWithOtherRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Fresh_Plain_TableWithOtherRow()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;

    // never read or written variable, the table holds a row at its key A with other values (v9/n9/p9/e9/t9).

    [Test]
    procedure Fresh_ExtPlain_TableWithRowAtItsKey()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E1/T0;');
    end;

    [Test]
    procedure Fresh_ExtTrig_TableWithRowAtItsKey()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;X x=V0/mid/P0/E0/T0 r=V0/mid/P0/E0/T1;');
    end;

    [Test]
    procedure Fresh_Plain_TableWithRowAtItsKey()
    var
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
        H.Expect('A x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;X x=V0/mid/P0/E0/T0 r=V0/mid/P1/E0/T0;');
    end;
}
