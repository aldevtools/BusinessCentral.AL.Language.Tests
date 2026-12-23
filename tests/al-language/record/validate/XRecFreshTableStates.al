// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 87900..87905 (XFT Row, XFT Row Ext, XFT Log, XFT Subs, XFT Help,
//   XFT Tests)
// local object: the table extension fields, their subscribers and triggers, and the table procedure that read xRec are under test.
//   The shape is a record variable that never read or wrote a row: it assigns a key (KeyOnly: no Init, only the key; Full: Init and
//   every field) and calls Validate on a table extension field.
// Probe (al-runner issue 6924, runner PR 10433, fresh variable): the xRec and Rec the OnBeforeValidateEvent subscriber (B), the OnValidate
//   trigger of the extension field (T, only "Ext Trig" has one), the OnAfterValidateEvent subscriber (A) and the table procedure
//   ReadX that A calls (X) read after Validate(Field, Value) of a variable that never read or wrote a row, over these states of the
//   table, for a database variable and a temporary variable:
//   - database: the table is empty, it holds another row (key C), it holds a row at the variable's key A inserted through another
//     variable (other values), it holds that row inserted by the variable itself passed by value (the callee's Insert on a copy);
//   - temporary: the table is empty, another temporary variable of the table holds a row at key A, the database table holds a row at
//     key A, the variable passed by value to a procedure that inserts a row at key A, the same variable inserted another row (key C)
//     before it was re-filled (this one wrote, it is the neighbor of the never written ones).
//   Each cell observes, per reader, xRec and Rec as Code:Val/Name/Plain/"Ext Plain"/"Ext Trig" (Code fields read upper case).
// Result (BC 27.5, 28.5 and 29.0 identical, all 36 cells): in every state the subscriber before (B), the OnValidate trigger (T), the
//   subscriber after (A) and the table procedure it calls (X) read xRec = the variable's own buffer as it was just before the Validate
//   (Full cells: all fields at their values and the key; KeyOnly cells: the key A and every other field empty) and Rec = the same
//   buffer with the new value. Nothing stored changes it: an empty table, a table with another row, a row at the key A with other
//   values (inserted through another variable, by a value parameter of the variable itself, or in the database under a temporary
//   variable), a row at key A in another temporary variable. The temporary variable that inserted another row before (key C)
//   keeps its buffer too (KeyOnly: the key is A, the other fields are those of the row C buffer).
// BC versions: 27.5, 28.5, 29.0
table 87900 "XFT Row"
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
        Log: Codeunit "XFT Log";
    begin
        Log.Put('X x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
    end;
}

tableextension 87901 "XFT Row Ext" extends "XFT Row"
{
    fields
    {
        field(87900; "Ext Plain"; Code[20]) { }
        field(87901; "Ext Trig"; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "XFT Log";
            begin
                Log.Put('T x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
            end;
        }
    }
}

codeunit 87902 "XFT Log"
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

    procedure Fmt(Row: Record "XFT Row"): Text
    begin
        exit(Row."Code" + ':' + Row.Val + '/' + Row.Name + '/' + Row.Plain + '/' + Row."Ext Plain" + '/' + Row."Ext Trig");
    end;
}

// The subscriber form of the Fresh cells of XRecOwnHistoryStates: three parameters in a codeunit that is not SingleInstance. B is the
// OnBeforeValidateEvent, A the OnAfterValidateEvent; the table procedure ReadX (X) is called from A.
codeunit 87903 "XFT Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XFT Row", 'OnBeforeValidateEvent', 'Ext Plain', false, false)]
    local procedure BeforeExtPlain(var Rec: Record "XFT Row"; var xRec: Record "XFT Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XFT Log";
    begin
        Log.Put('B x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XFT Row", 'OnAfterValidateEvent', 'Ext Plain', false, false)]
    local procedure AfterExtPlain(var Rec: Record "XFT Row"; var xRec: Record "XFT Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XFT Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;

    [EventSubscriber(ObjectType::Table, Database::"XFT Row", 'OnBeforeValidateEvent', 'Ext Trig', false, false)]
    local procedure BeforeExtTrig(var Rec: Record "XFT Row"; var xRec: Record "XFT Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XFT Log";
    begin
        Log.Put('B x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XFT Row", 'OnAfterValidateEvent', 'Ext Trig', false, false)]
    local procedure AfterExtTrig(var Rec: Record "XFT Row"; var xRec: Record "XFT Row"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XFT Log";
    begin
        Log.Put('A x=' + Log.Fmt(xRec) + ' r=' + Log.Fmt(Rec));
        Rec.ReadX();
    end;
}

codeunit 87904 "XFT Help"
{
    procedure Clean()
    var
        R: Record "XFT Row";
    begin
        R.DeleteAll();
    end;

    // The buffer of the Full cells: key K, Val v0, Name n0, Plain p0, Ext Plain e0, Ext Trig t0.
    procedure Fill(var R: Record "XFT Row"; K: Code[20])
    begin
        R.Init();
        R."Code" := K;
        R.Val := 'v0';
        R.Name := 'n0';
        R.Plain := 'p0';
        R."Ext Plain" := 'e0';
        R."Ext Trig" := 't0';
    end;

    // The buffer of the KeyOnly cells: no Init, only the key.
    procedure FillKey(var R: Record "XFT Row"; K: Code[20])
    begin
        R."Code" := K;
    end;

    // A row with other values: key K, Val v9, Name n9, Plain p9, Ext Plain e9, Ext Trig t9.
    procedure Stored(var R: Record "XFT Row"; K: Code[20])
    begin
        R.Init();
        R."Code" := K;
        R.Val := 'v9';
        R.Name := 'n9';
        R.Plain := 'p9';
        R."Ext Plain" := 'e9';
        R."Ext Trig" := 't9';
    end;

    // A value parameter is a copy: the Insert is the callee's, the caller's variable keeps no history of it.
    procedure InsertByValue(R: Record "XFT Row"; K: Code[20])
    begin
        Stored(R, K);
        R.Insert();
    end;
}

codeunit 87905 "XFT Tests"
{
    Subtype = Test;

    var
        H: Codeunit "XFT Help";
        Log: Codeunit "XFT Log";

    // Every log entry "<reader> x=<xRec> r=<Rec>" becomes the facts "<reader><n> xRec" and "<reader><n> Rec" (n counts the entries of
    // the reader).
    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Entry: Text;
        Entries: List of [Text];
        Parts: List of [Text];
        Seen: Dictionary of [Text, Integer];
        N: Integer;
    begin
        Entries := Log.Value().Split(';');
        foreach Entry in Entries do
            if Entry <> '' then begin
                Parts := Entry.Split(' ');
                N := 0;
                if Seen.ContainsKey(Parts.Get(1)) then
                    N := Seen.Get(Parts.Get(1));
                N += 1;
                Seen.Set(Parts.Get(1), N);
                Observer.Observe(Parts.Get(1) + Format(N) + ' xRec', CopyStr(Parts.Get(2), 3));
                Observer.Observe(Parts.Get(1) + Format(N) + ' Rec', CopyStr(Parts.Get(3), 3));
            end;
        Observer.Observe('entries', Format(Entries.Count() - 1));
    end;

    [Test]
    procedure Db_ExtPlain_Full_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_Full_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_KeyOnly_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_KeyOnly_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_Full_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_Full_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_KeyOnly_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_KeyOnly_TableWithOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Fill(C, 'C');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_Full_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_Full_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_KeyOnly_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_KeyOnly_TableWithRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_Full_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_Full_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtPlain_KeyOnly_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Db_ExtTrig_KeyOnly_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row";
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_Full_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_Full_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_KeyOnly_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_KeyOnly_EmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_Full_OtherTempVariableHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row" temporary;
    begin
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_Full_OtherTempVariableHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row" temporary;
    begin
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_KeyOnly_OtherTempVariableHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row" temporary;
    begin
        H.Stored(C, 'A');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_KeyOnly_OtherTempVariableHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row" temporary;
    begin
        H.Stored(C, 'A');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_Full_DatabaseHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_Full_DatabaseHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_KeyOnly_DatabaseHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_KeyOnly_DatabaseHoldsRowAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        C: Record "XFT Row";
    begin
        H.Clean();
        H.Stored(C, 'A');
        C.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_Full_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_Full_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_KeyOnly_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:///E1/');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:///E1/');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:///E1/');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_KeyOnly_ByValueInsertAtItsKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Clean();
        H.InsertByValue(R, 'A');
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:////');
        Observer.Expect('B1 Rec', 'A:////T1');
        Observer.Expect('T1 xRec', 'A:////');
        Observer.Expect('T1 Rec', 'A:////T1');
        Observer.Expect('A1 xRec', 'A:////');
        Observer.Expect('A1 Rec', 'A:////T1');
        Observer.Expect('X1 xRec', 'A:////');
        Observer.Expect('X1 Rec', 'A:////T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ByValueInsertLandsInDatabase()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
        D: Record "XFT Row";
    begin
        H.Clean();
        Observer.Observe('db count before', Format(D.Count()));
        H.InsertByValue(R, 'A');
        Observer.Observe('db count after', Format(D.Count()));
        Observer.Observe('temp count', Format(R.Count()));
        Observer.Expect('db count before', '0');
        Observer.Expect('db count after', '1');
        Observer.Expect('temp count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_Full_SameVariableInsertedOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Fill(R, 'C');
        R.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_Full_SameVariableInsertedOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Fill(R, 'C');
        R.Insert();
        H.Fill(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtPlain_KeyOnly_SameVariableInsertedOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Fill(R, 'C');
        R.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Plain", 'e1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E1/T0');
        Observer.Expect('entries', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Tmp_ExtTrig_KeyOnly_SameVariableInsertedOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "XFT Row" temporary;
    begin
        H.Fill(R, 'C');
        R.Insert();
        H.FillKey(R, 'A');
        Log.Reset();
        R.Validate("Ext Trig", 't1');
        ObserveLog(Observer);
        Observer.Expect('B1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('B1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('T1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('T1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('A1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('A1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('X1 xRec', 'A:V0/n0/P0/E0/T0');
        Observer.Expect('X1 Rec', 'A:V0/n0/P0/E0/T1');
        Observer.Expect('entries', '4');
        Observer.Verify();
    end;
}
