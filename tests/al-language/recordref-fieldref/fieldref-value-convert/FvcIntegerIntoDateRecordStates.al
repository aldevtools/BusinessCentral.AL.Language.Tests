// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 73490 "LT FVR Row" (FvcTemporalIntoNumberPlaces.al, field 5 DateF is the Date field); test
//   codeunit 73494
// Probe (AL Runner issue 9264, review of AL Runner pull request 10355): FR.Value(X) and FR.Value := X with X an Integer of 1 on the Date
//   field, on the record states listed below. FvcTemporalIntoNumberPlaces.al (codeunit 73493) measures the same calls on a fresh
//   RecordRef.Open(Table) only. This file measures exactly these states, each before FR := RR.Field(5) and the write:
//   First round (merged with corpus pull request 1979):
//     control        RR.Open(Table), nothing written (the 73493 cell, repeated so each run has a known reading)
//     gettable_new   RR.GetTable(Row), Row a local Record never used (no Init, Insert, Get or assignment)
//     gettable_var   RR.GetTable(V), V a Variant holding that never-used Row
//     gettable_init  RR.GetTable(Row) after Row.Init()
//     gettable_set   RR.GetTable(Row) after Row.IntT := 7, not inserted
//     inserted       Row.Insert() (Id 1), then RR.GetTable(Row)
//     fetched        Row.Insert() (Id 1), Row.Get(1) into another Record, then RR.GetTable of that Record
//     otherfield     RR.Open(Table), field 2 (IntT) written through a FieldRef first
//     samefield      RR.Open(Table), the Date field written with 2026-01-15 through the FieldRef first
//   Second round (the RecordRef's own states):
//     rr_findfirst   a row stored (Id 1, IntT 7), RR.Open(Table), then RR.FindFirst()
//     rr_getrecid    a row stored (Id 1, IntT 7), RR.Open(Table), then RR.Get(the row's RecordId)
//     rr_init        RR.Open(Table), then RR.Init()
//     rr_fieldinsert RR.Open(Table), field 1 (Id) set to 1 through a FieldRef, then RR.Insert()
//     rr_temporary   RR.Open(Table, true), a temporary RecordRef
//     stored_date    a row stored with DateF 2026-01-15 (Id 1), fetched with Get, then RR.GetTable of the fetched Record
//   Not measured: FR.Validate; values other than 1, BigInteger, Decimal or Variant input in these states (codeunit 73493 measures them
//     on a fresh Open only); the Time and DateTime fields; RR.FindSet, RR.Next, RR.SetRecFilter or filters before the write; a
//     temporary Record passed to GetTable.
//   Each call runs in a TryFunction whose result is used, and records <cell>_<call>_try (the returned Boolean), <cell>_<call> as
//   "ok: <Format(field, 0, 9)>" or "E: <GetLastErrorText> | <GetLastErrorCode>", and <cell>_<call>_after (Format(field, 0, 9) after the
//   call); <call> is value for FR.Value(1) and assign for FR.Value := 1. The second-round cells also record <cell>_<call>_state, read
//   right before FR := RR.Field(5): fields 1, 2 and 5 of the RecordRef and RR.Count(). Each call builds its record state anew in the
//   locals of one procedure (Cell for the first round, RecordRefCell for the second), so a GetTable cell's Row is declared
//   there and untouched before GetTable. Writes (Insert, DeleteAll) run outside the TryFunction; every test starts with Initialize()
//   (DeleteAll of the table) and every cell ends with a DeleteAll.
//   Results of the first round, measured by CI run 47521472447 on 27.5, 28.5 and 29.0, and of the second round, measured by CI run
//   48346606832 on the same versions; all asserted verbatim. The record state does not matter. In every state above, both FR.Value(1)
//   and FR.Value := 1 fail and the TryFunction returns false (No):
//     BC 28.5 and 29.0: 'The format of the Date '1' does not match your device's date settings.\\Make sure that the day, month, and year
//       are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format
//       'yyyy-mm-dd'.' (Evaluate:Conversion), the same as on a fresh RecordRef.Open (codeunit 73493)
//     BC 27.5 (#else): 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime.' (Conversion)
//   The failed write leaves the field unchanged on every version: blank ('') in every state except samefield and stored_date, which keep
//   2026-01-15.
//   The _state readings of the second round, the same on every version: rr_findfirst and rr_getrecid 'id=1 intt=7 date= count=1';
//   rr_init and rr_temporary 'id=0 intt=0 date= count=0'; rr_fieldinsert 'id=1 intt=0 date= count=1'; stored_date
//   'id=1 intt=0 date=2026-01-15 count=1'.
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

    // Every test's first line: the table starts empty.
    local procedure Initialize()
    var
        Row: Record "LT FVR Row";
    begin
        Row.DeleteAll();
    end;

    // The RecordRef's own states (second round). Builds State in this procedure's own locals, records <State>_<Call>_state (fields 1, 2
    // and 5 of the RecordRef and its Count) right before FR := RR.Field(5) and the write, then runs Call through the used TryFunction.
    local procedure RecordRefCell(var Observer: Codeunit "Probe Observer"; State: Text; Call: Text)
    var
        Row: Record "LT FVR Row";
        Fetched: Record "LT FVR Row";
        RR: RecordRef;
        FR: FieldRef;
        Other: FieldRef;
        Id: RecordId;
        Ok: Boolean;
    begin
        case State of
            'rr_findfirst':
                begin
                    Row.Id := 1;
                    Row.IntT := 7;
                    Row.Insert();
                    RR.Open(Database::"LT FVR Row");
                    RR.FindFirst();
                end;
            'rr_getrecid':
                begin
                    Row.Id := 1;
                    Row.IntT := 7;
                    Row.Insert();
                    Id := Row.RecordId();
                    RR.Open(Database::"LT FVR Row");
                    RR.Get(Id);
                end;
            'rr_init':
                begin
                    RR.Open(Database::"LT FVR Row");
                    RR.Init();
                end;
            'rr_fieldinsert':
                begin
                    RR.Open(Database::"LT FVR Row");
                    Other := RR.Field(1);
                    Other.Value := 1;
                    RR.Insert();
                end;
            'rr_temporary':
                RR.Open(Database::"LT FVR Row", true);
            'stored_date':
                begin
                    Row.Id := 1;
                    Row.DateF := 20260115D;
                    Row.Insert();
                    Fetched.Get(1);
                    RR.GetTable(Fetched);
                end;
        end;
        Observer.Observe(State + '_' + Call + '_state', 'id=' + Format(RR.Field(1).Value, 0, 9) + ' intt=' + Format(RR.Field(2).Value, 0, 9) +
            ' date=' + Format(RR.Field(5).Value, 0, 9) + ' count=' + Format(RR.Count()));
        FR := RR.Field(5);
        ClearLastError();
        Ok := TryInt(FR, Call, 1);
        Observer.Observe(State + '_' + Call + '_try', Format(Ok));
        Observer.Observe(State + '_' + Call, Outcome(FR, Ok));
        Observer.Observe(State + '_' + Call + '_after', Format(FR.Value, 0, 9));
        Initialize();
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
    begin
        Initialize();
        Cells(Observer, 'control');
        Observer.Expect('control_value_try', 'No');
#if BC28PLUS
        Observer.Expect('control_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('control_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('control_value_after', '');
        Observer.Expect('control_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('control_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('control_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('control_assign_after', '');
        Observer.Verify();
    end;

    // RR.GetTable(Row), Row a never-used local Record.
    [Test]
    procedure GetTable_NeverUsedRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'gettable_new');
        Observer.Expect('gettable_new_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_new_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_new_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_new_value_after', '');
        Observer.Expect('gettable_new_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_new_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_new_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_new_assign_after', '');
        Observer.Verify();
    end;

    // RR.GetTable(V), V a Variant holding a never-used Row.
    [Test]
    procedure GetTable_VariantNeverUsedRecord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'gettable_var');
        Observer.Expect('gettable_var_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_var_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_var_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_var_value_after', '');
        Observer.Expect('gettable_var_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_var_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_var_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_var_assign_after', '');
        Observer.Verify();
    end;

    // RR.GetTable(Row) after Row.Init().
    [Test]
    procedure GetTable_AfterInit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'gettable_init');
        Observer.Expect('gettable_init_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_init_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_init_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_init_value_after', '');
        Observer.Expect('gettable_init_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_init_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_init_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_init_assign_after', '');
        Observer.Verify();
    end;

    // RR.GetTable(Row) after Row.IntT := 7, not inserted.
    [Test]
    procedure GetTable_OtherFieldAssigned()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'gettable_set');
        Observer.Expect('gettable_set_value_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_set_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_set_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_set_value_after', '');
        Observer.Expect('gettable_set_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('gettable_set_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('gettable_set_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('gettable_set_assign_after', '');
        Observer.Verify();
    end;

    // Row.Insert(), then RR.GetTable(Row).
    [Test]
    procedure GetTable_AfterInsert()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'inserted');
        Observer.Expect('inserted_value_try', 'No');
#if BC28PLUS
        Observer.Expect('inserted_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('inserted_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('inserted_value_after', '');
        Observer.Expect('inserted_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('inserted_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('inserted_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('inserted_assign_after', '');
        Observer.Verify();
    end;

    // Row.Insert(), Fetched.Get(1), then RR.GetTable(Fetched).
    [Test]
    procedure GetTable_AfterGet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'fetched');
        Observer.Expect('fetched_value_try', 'No');
#if BC28PLUS
        Observer.Expect('fetched_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('fetched_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('fetched_value_after', '');
        Observer.Expect('fetched_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('fetched_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('fetched_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('fetched_assign_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), field 2 written through a FieldRef first.
    [Test]
    procedure Open_OtherFieldWritten()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'otherfield');
        Observer.Expect('otherfield_value_try', 'No');
#if BC28PLUS
        Observer.Expect('otherfield_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('otherfield_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('otherfield_value_after', '');
        Observer.Expect('otherfield_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('otherfield_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('otherfield_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('otherfield_assign_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), the Date field written with 2026-01-15 first.
    [Test]
    procedure Open_DateFieldWrittenFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Cells(Observer, 'samefield');
        Observer.Expect('samefield_value_try', 'No');
#if BC28PLUS
        Observer.Expect('samefield_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('samefield_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('samefield_value_after', '2026-01-15');
        Observer.Expect('samefield_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('samefield_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 47521472447 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('samefield_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('samefield_assign_after', '2026-01-15');
        Observer.Verify();
    end;

    // RR.Open(Table), then RR.FindFirst() on a stored row (Id 1, IntT 7). FR.Value(1).
    [Test]
    procedure RROpen_FindFirst_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_findfirst', 'value');
        Observer.Expect('rr_findfirst_value_state', 'id=1 intt=7 date= count=1');
        Observer.Expect('rr_findfirst_value_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_findfirst_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_findfirst_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_findfirst_value_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), then RR.FindFirst() on a stored row (Id 1, IntT 7). FR.Value := 1.
    [Test]
    procedure RROpen_FindFirst_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_findfirst', 'assign');
        Observer.Expect('rr_findfirst_assign_state', 'id=1 intt=7 date= count=1');
        Observer.Expect('rr_findfirst_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_findfirst_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_findfirst_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_findfirst_assign_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), then RR.Get(RecordId) of a stored row (Id 1, IntT 7). FR.Value(1).
    [Test]
    procedure RROpen_GetRecordId_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_getrecid', 'value');
        Observer.Expect('rr_getrecid_value_state', 'id=1 intt=7 date= count=1');
        Observer.Expect('rr_getrecid_value_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_getrecid_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_getrecid_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_getrecid_value_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), then RR.Get(RecordId) of a stored row (Id 1, IntT 7). FR.Value := 1.
    [Test]
    procedure RROpen_GetRecordId_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_getrecid', 'assign');
        Observer.Expect('rr_getrecid_assign_state', 'id=1 intt=7 date= count=1');
        Observer.Expect('rr_getrecid_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_getrecid_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_getrecid_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_getrecid_assign_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), then RR.Init(). FR.Value(1).
    [Test]
    procedure RROpen_Init_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_init', 'value');
        Observer.Expect('rr_init_value_state', 'id=0 intt=0 date= count=0');
        Observer.Expect('rr_init_value_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_init_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_init_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_init_value_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), then RR.Init(). FR.Value := 1.
    [Test]
    procedure RROpen_Init_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_init', 'assign');
        Observer.Expect('rr_init_assign_state', 'id=0 intt=0 date= count=0');
        Observer.Expect('rr_init_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_init_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_init_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_init_assign_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), the Id (field 1) set to 1 through a FieldRef, then RR.Insert(). FR.Value(1).
    [Test]
    procedure RROpen_FieldRefIdInsert_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_fieldinsert', 'value');
        Observer.Expect('rr_fieldinsert_value_state', 'id=1 intt=0 date= count=1');
        Observer.Expect('rr_fieldinsert_value_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_fieldinsert_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_fieldinsert_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_fieldinsert_value_after', '');
        Observer.Verify();
    end;

    // RR.Open(Table), the Id (field 1) set to 1 through a FieldRef, then RR.Insert(). FR.Value := 1.
    [Test]
    procedure RROpen_FieldRefIdInsert_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_fieldinsert', 'assign');
        Observer.Expect('rr_fieldinsert_assign_state', 'id=1 intt=0 date= count=1');
        Observer.Expect('rr_fieldinsert_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_fieldinsert_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_fieldinsert_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_fieldinsert_assign_after', '');
        Observer.Verify();
    end;

    // A temporary RecordRef: RR.Open(Table, true). FR.Value(1).
    [Test]
    procedure RROpen_Temporary_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_temporary', 'value');
        Observer.Expect('rr_temporary_value_state', 'id=0 intt=0 date= count=0');
        Observer.Expect('rr_temporary_value_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_temporary_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_temporary_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_temporary_value_after', '');
        Observer.Verify();
    end;

    // A temporary RecordRef: RR.Open(Table, true). FR.Value := 1.
    [Test]
    procedure RROpen_Temporary_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'rr_temporary', 'assign');
        Observer.Expect('rr_temporary_assign_state', 'id=0 intt=0 date= count=0');
        Observer.Expect('rr_temporary_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('rr_temporary_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('rr_temporary_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('rr_temporary_assign_after', '');
        Observer.Verify();
    end;

    // A row stored with DateF 2026-01-15, fetched with Get, then RR.GetTable. FR.Value(1).
    [Test]
    procedure GetTable_StoredDate_Value()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'stored_date', 'value');
        Observer.Expect('stored_date_value_state', 'id=1 intt=0 date=2026-01-15 count=1');
        Observer.Expect('stored_date_value_try', 'No');
#if BC28PLUS
        Observer.Expect('stored_date_value', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('stored_date_value', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('stored_date_value_after', '2026-01-15');
        Observer.Verify();
    end;

    // A row stored with DateF 2026-01-15, fetched with Get, then RR.GetTable. FR.Value := 1.
    [Test]
    procedure GetTable_StoredDate_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RecordRefCell(Observer, 'stored_date', 'assign');
        Observer.Expect('stored_date_assign_state', 'id=1 intt=0 date=2026-01-15 count=1');
        Observer.Expect('stored_date_assign_try', 'No');
#if BC28PLUS
        Observer.Expect('stored_date_assign', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else // BC 27.5 gives another result, measured by this PR's CI run 48346606832 on 27.5 (every 27.5 leg agrees)
        Observer.Expect('stored_date_assign', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('stored_date_assign_after', '2026-01-15');
        Observer.Verify();
    end;
}
