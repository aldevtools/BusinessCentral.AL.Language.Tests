// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73490 "LT FVR Row" (FvcTemporalIntoNumberPlaces.al, field 5 DateF is the Date field); test
//   codeunit 73494
// Probe (AL Runner issue 9264, review of AL Runner pull request 10355): FR.Value(X) and FR.Value := X with X an Integer of 1 on the Date
//   field, where the RecordRef does not come from a fresh RecordRef.Open. FvcTemporalIntoNumberPlaces.al (codeunit 73493) measures the
//   same calls only on a fresh RecordRef.Open(Table). This file measures the other record states that reach the same FieldRef:
//     control        RR.Open(Table), nothing written (the 73493 cell, repeated so each run has a known reading)
//     gettable_new   RR.GetTable(Row), Row a local Record never used (no Init, Insert, Get or assignment)
//     gettable_var   RR.GetTable(V), V a Variant holding that never-used Row
//     gettable_init  RR.GetTable(Row) after Row.Init()
//     gettable_set   RR.GetTable(Row) after Row.IntT := 7, not inserted
//     inserted       Row.Insert() (Id 1), then RR.GetTable(Row)
//     fetched        Row.Insert() (Id 1), Row.Get(1) into another Record, then RR.GetTable of that Record
//     otherfield     RR.Open(Table), field 2 (IntT) written through a FieldRef first
//     samefield      RR.Open(Table), the Date field written with 2026-01-15 through the FieldRef first
//   Each call runs in a TryFunction whose result is used, and records <cell>_<call>_try (the returned Boolean), <cell>_<call> as
//   "ok: <Format(field, 0, 9)>" or "E: <GetLastErrorText> | <GetLastErrorCode>", and <cell>_<call>_after (Format(field, 0, 9) after the
//   call). Each call builds its record state anew in the locals of one procedure (Cell), so a GetTable cell's Row is declared there and
//   untouched before GetTable. Writes (Insert, DeleteAll) run outside the TryFunction; every test starts with DeleteAll and every cell
//   ends with one.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages); the assertions follow.
// BC versions: 27, 28, 29 by CI
codeunit 73494 "LT FVR Date RecState Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryInt(var FR: FieldRef; Call: Text; X: Integer)
    begin
        case Call of
            'value':
                FR.Value(X);
            'assign':
                FR.Value := X;
        end;
    end;

    // FR.Value(1) and FR.Value := 1 on the Date field, each call on a record state built anew by Cell.
    local procedure Cells(var Observer: Codeunit "Probe Observer"; State: Text)
    var
        Call: Text;
    begin
        foreach Call in Calls() do
            Cell(Observer, State, Call);
    end;

    // Builds the record state State in this procedure's own locals, then runs Call on the Date field (5) through a used TryFunction.
    local procedure Cell(var Observer: Codeunit "Probe Observer"; State: Text; Call: Text)
    var
        Row: Record "LT FVR Row";
        Fetched: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        V: Variant;
        Ok: Boolean;
    begin
        case State of
            'control':
                RR.Open(Database::"LT FVR Row");
            'gettable_new':
                RR.GetTable(Row);
            'gettable_var':
                begin
                    V := Row;
                    RR.GetTable(V);
                end;
            'gettable_init':
                begin
                    Row.Init();
                    RR.GetTable(Row);
                end;
            'gettable_set':
                begin
                    Row.IntT := 7;
                    RR.GetTable(Row);
                end;
            'inserted':
                begin
                    Row.DeleteAll();
                    Row.Id := 1;
                    Row.Insert();
                    RR.GetTable(Row);
                end;
            'fetched':
                begin
                    Row.DeleteAll();
                    Row.Id := 1;
                    Row.Insert();
                    Fetched.Get(1);
                    RR.GetTable(Fetched);
                end;
            'otherfield':
                begin
                    RR.Open(Database::"LT FVR Row");
                    Other := RR.Field(2);
                    Other.Value := 7;
                end;
            'samefield':
                begin
                    RR.Open(Database::"LT FVR Row");
                    Other := RR.Field(5);
                    Other.Value := 20260115D;
                end;
        end;
        FR := RR.Field(5);
        ClearLastError();
        Ok := TryInt(FR, Call, 1);
        Observer.Observe(State + '_' + Call + '_try', Format(Ok));
        Observer.Observe(State + '_' + Call, Outcome(FR, Ok));
        Observer.Observe(State + '_' + Call + '_after', Format(FR.Value, 0, 9));
        Row.DeleteAll();
    end;

    local procedure Outcome(var FR: FieldRef; Ok: Boolean): Text
    var
        T: Text;
    begin
        if Ok then
            exit('ok: ' + Format(FR.Value, 0, 9));
        T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(T);
    end;

    local procedure Calls() Result: List of [Text]
    begin
        Result.Add('value');
        Result.Add('assign');
    end;

    // RR.Open(Table), nothing written: the 73493 cell, repeated as the known reading.
    [Test]
    procedure Control_FreshOpen()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'control');
        Observer.Finish();
    end;

    // RR.GetTable(Row), Row a never-used local Record.
    [Test]
    procedure GetTable_NeverUsedRecord()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'gettable_new');
        Observer.Finish();
    end;

    // RR.GetTable(V), V a Variant holding a never-used Row.
    [Test]
    procedure GetTable_VariantNeverUsedRecord()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'gettable_var');
        Observer.Finish();
    end;

    // RR.GetTable(Row) after Row.Init().
    [Test]
    procedure GetTable_AfterInit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'gettable_init');
        Observer.Finish();
    end;

    // RR.GetTable(Row) after Row.IntT := 7, not inserted.
    [Test]
    procedure GetTable_OtherFieldAssigned()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'gettable_set');
        Observer.Finish();
    end;

    // Row.Insert(), then RR.GetTable(Row).
    [Test]
    procedure GetTable_AfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'inserted');
        Observer.Finish();
    end;

    // Row.Insert(), Fetched.Get(1), then RR.GetTable(Fetched).
    [Test]
    procedure GetTable_AfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'fetched');
        Observer.Finish();
    end;

    // RR.Open(Table), field 2 written through a FieldRef first.
    [Test]
    procedure Open_OtherFieldWritten()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'otherfield');
        Observer.Finish();
    end;

    // RR.Open(Table), the Date field written with 2026-01-15 first.
    [Test]
    procedure Open_DateFieldWrittenFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
        Cells(Observer, 'samefield');
        Observer.Finish();
    end;
}
