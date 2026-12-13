// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73673 "LT DKU Off Row" and 73674 "LT DKU On Row", helper codeunit 73674 "LT DKU
//   Writer"; test codeunit 73673
// local object: the unique key of each table is what the tests measure.
// Probe: does a key with Unique = true and Enabled = false refuse a duplicate? The two tables differ in one property: key
//   UniqueKey (Uniq) has Enabled = false in table 73673 and is enabled in table 73674, the control.
//   Finding: it depends on the rows. Stored rows: BC does not enforce the disabled key; Insert and Modify of a duplicate succeed and
//   the duplicate is in the table. Temporary rows: BC enforces it like an enabled key; with the result used the write returns No, as
//   a statement it raises DB:RecordExists, and the rows stay as they were. The enabled key refuses the duplicate on stored and on
//   temporary rows, with the same text and code.
//   Measured by this pull request's CI run 49148109158 on 27.5, 28.5 and 29.0; the readings are asserted verbatim and the three
//   versions agree on all of them.
//   Nearest tests: InsertDuplicateKeyExcludeFlag.al (codeunit 74862) has the error texts of a statement Insert into an enabled unique
//   key. No test has a disabled one.
//   Cells: the table starts with two rows, 1 (Uniq SAME) and 2 (Uniq OTHER). The primary keys always differ, so only UniqueKey can
//   collide.
//     insert   Insert of row 3 with Uniq SAME
//     modify   Get(2), Uniq := SAME, Modify
//   Each is done twice, on fresh rows: "result" assigns the return value to a Boolean, "statement" does not use it.
//   Tests, and the prefix of their reading keys:
//     DisabledKey_Insert_Stored (offins), DisabledKey_Insert_Temporary (offinstemp), DisabledKey_Modify_Stored (offmod),
//     DisabledKey_Modify_Temporary (offmodtemp), and the controls EnabledKey_Insert_Stored (onins), EnabledKey_Insert_Temporary
//     (oninstemp), EnabledKey_Modify_Stored (onmod), EnabledKey_Modify_Temporary (onmodtemp)
//   Readings, for <prefix>_result and <prefix>_statement:
//     _run      'ok', or |text and |code of the error the write raised
//     _reached  whether the line after the write ran; No with an error in _run means the write itself raised
//     _return   the Boolean the write returned ('unused' for the statement, 'none' when the write raised)
//     _count    the number of rows afterwards
//     _rows     every row afterwards as Id=Uniq/Note
//   The seed rows are committed and the write runs in a guarded Codeunit.Run, so an error rolls back the write only and the rows
//   can be read afterwards. The tables have a Blob field so that BC sends the Insert at the statement and does not buffer it.
//   Not measured: a table without a Blob field (a buffered Insert); Rename; Insert(true) and Modify(true); ModifyAll; a key with two
//   fields; a unique key of a table extension; a duplicate that was stored before the key was disabled; blank values.
// BC versions: 27, 28, 29 by CI
table 73673 "LT DKU Off Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uniq; Code[20]) { }
        field(3; Note; Text[30]) { }
        field(4; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueKey; Uniq) { Enabled = false; Unique = true; }
    }
}

table 73674 "LT DKU On Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Uniq; Code[20]) { }
        field(3; Note; Text[30]) { }
        field(4; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(UniqueKey; Uniq) { Unique = true; }
    }
}

codeunit 73673 "LT DKU Disabled Unique Key"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Every test's first line: both tables start empty.
    local procedure Initialize()
    var
        OffRow: Record "LT DKU Off Row";
        OnRow: Record "LT DKU On Row";
    begin
        OffRow.DeleteAll();
        OnRow.DeleteAll();
    end;

    local procedure ObserveWrites(var Observer: Codeunit "Probe Observer"; Prefix: Text; KeyEnabled: Boolean; IsModify: Boolean; Temporary: Boolean)
    begin
        ObserveWrite(Observer, Prefix + '_result', KeyEnabled, IsModify, Temporary, true);
        ObserveWrite(Observer, Prefix + '_statement', KeyEnabled, IsModify, Temporary, false);
    end;

    local procedure ObserveWrite(var Observer: Codeunit "Probe Observer"; Prefix: Text; KeyEnabled: Boolean; IsModify: Boolean; Temporary: Boolean; UseResult: Boolean)
    var
        Writer: Codeunit "LT DKU Writer";
    begin
        Writer.Prepare(KeyEnabled, IsModify, Temporary, UseResult);
        Commit();
        ClearLastError();
        if Writer.Run() then
            Observer.Observe(Prefix + '_run', 'ok')
        else
            Observer.ObserveError(Prefix + '_run');
        Observer.Observe(Prefix + '_reached', Format(Writer.GetReached()));
        Observer.Observe(Prefix + '_return', Writer.GetReturned());
        Observer.Observe(Prefix + '_count', Format(Writer.RowCount()));
        Observer.Observe(Prefix + '_rows', Writer.Rows());
    end;

    // The unique key is disabled: Insert of a duplicate, stored rows.
    [Test]
    procedure DisabledKey_Insert_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'offins', false, false, false);
        Observer.Expect('offins_result_run', 'ok');
        Observer.Expect('offins_result_reached', 'Yes');
        Observer.Expect('offins_result_return', 'Yes');
        Observer.Expect('offins_result_count', '3');
        Observer.Expect('offins_result_rows', '1=SAME/first;2=OTHER/second;3=SAME/third;');
        Observer.Expect('offins_statement_run', 'ok');
        Observer.Expect('offins_statement_reached', 'Yes');
        Observer.Expect('offins_statement_return', 'unused');
        Observer.Expect('offins_statement_count', '3');
        Observer.Expect('offins_statement_rows', '1=SAME/first;2=OTHER/second;3=SAME/third;');
        Observer.Verify();
    end;

    // The unique key is disabled: Insert of a duplicate, temporary rows.
    [Test]
    procedure DisabledKey_Insert_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'offinstemp', false, false, true);
        Observer.Expect('offinstemp_result_run', 'ok');
        Observer.Expect('offinstemp_result_reached', 'Yes');
        Observer.Expect('offinstemp_result_return', 'No');
        Observer.Expect('offinstemp_result_count', '2');
        Observer.Expect('offinstemp_result_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Expect('offinstemp_statement_run|text', 'There is already a record in table LT DKU Off Row that has the same values in a unique index for the following fields: Uniq=''SAME''');
        Observer.Expect('offinstemp_statement_run|code', 'DB:RecordExists');
        Observer.Expect('offinstemp_statement_reached', 'No');
        Observer.Expect('offinstemp_statement_return', 'none');
        Observer.Expect('offinstemp_statement_count', '2');
        Observer.Expect('offinstemp_statement_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Verify();
    end;

    // The unique key is disabled: Modify of a duplicate, stored rows.
    [Test]
    procedure DisabledKey_Modify_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'offmod', false, true, false);
        Observer.Expect('offmod_result_run', 'ok');
        Observer.Expect('offmod_result_reached', 'Yes');
        Observer.Expect('offmod_result_return', 'Yes');
        Observer.Expect('offmod_result_count', '2');
        Observer.Expect('offmod_result_rows', '1=SAME/first;2=SAME/changed;');
        Observer.Expect('offmod_statement_run', 'ok');
        Observer.Expect('offmod_statement_reached', 'Yes');
        Observer.Expect('offmod_statement_return', 'unused');
        Observer.Expect('offmod_statement_count', '2');
        Observer.Expect('offmod_statement_rows', '1=SAME/first;2=SAME/changed;');
        Observer.Verify();
    end;

    // The unique key is disabled: Modify of a duplicate, temporary rows.
    [Test]
    procedure DisabledKey_Modify_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'offmodtemp', false, true, true);
        Observer.Expect('offmodtemp_result_run', 'ok');
        Observer.Expect('offmodtemp_result_reached', 'Yes');
        Observer.Expect('offmodtemp_result_return', 'No');
        Observer.Expect('offmodtemp_result_count', '2');
        Observer.Expect('offmodtemp_result_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Expect('offmodtemp_statement_run|text', 'There is already a record in table LT DKU Off Row that has the same values in a unique index for the following fields: Uniq=''SAME''');
        Observer.Expect('offmodtemp_statement_run|code', 'DB:RecordExists');
        Observer.Expect('offmodtemp_statement_reached', 'No');
        Observer.Expect('offmodtemp_statement_return', 'none');
        Observer.Expect('offmodtemp_statement_count', '2');
        Observer.Expect('offmodtemp_statement_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Verify();
    end;

    // Control: the unique key is enabled: Insert of a duplicate, stored rows.
    [Test]
    procedure EnabledKey_Insert_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'onins', true, false, false);
        Observer.Expect('onins_result_run', 'ok');
        Observer.Expect('onins_result_reached', 'Yes');
        Observer.Expect('onins_result_return', 'No');
        Observer.Expect('onins_result_count', '2');
        Observer.Expect('onins_result_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Expect('onins_statement_run|text', 'There is already a record in table LT DKU On Row that has the same values in a unique index for the following fields: Uniq=''SAME''');
        Observer.Expect('onins_statement_run|code', 'DB:RecordExists');
        Observer.Expect('onins_statement_reached', 'No');
        Observer.Expect('onins_statement_return', 'none');
        Observer.Expect('onins_statement_count', '2');
        Observer.Expect('onins_statement_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Verify();
    end;

    // Control: the unique key is enabled: Insert of a duplicate, temporary rows.
    [Test]
    procedure EnabledKey_Insert_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'oninstemp', true, false, true);
        Observer.Expect('oninstemp_result_run', 'ok');
        Observer.Expect('oninstemp_result_reached', 'Yes');
        Observer.Expect('oninstemp_result_return', 'No');
        Observer.Expect('oninstemp_result_count', '2');
        Observer.Expect('oninstemp_result_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Expect('oninstemp_statement_run|text', 'There is already a record in table LT DKU On Row that has the same values in a unique index for the following fields: Uniq=''SAME''');
        Observer.Expect('oninstemp_statement_run|code', 'DB:RecordExists');
        Observer.Expect('oninstemp_statement_reached', 'No');
        Observer.Expect('oninstemp_statement_return', 'none');
        Observer.Expect('oninstemp_statement_count', '2');
        Observer.Expect('oninstemp_statement_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Verify();
    end;

    // Control: the unique key is enabled: Modify of a duplicate, stored rows.
    [Test]
    procedure EnabledKey_Modify_Stored()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'onmod', true, true, false);
        Observer.Expect('onmod_result_run', 'ok');
        Observer.Expect('onmod_result_reached', 'Yes');
        Observer.Expect('onmod_result_return', 'No');
        Observer.Expect('onmod_result_count', '2');
        Observer.Expect('onmod_result_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Expect('onmod_statement_run|text', 'There is already a record in table LT DKU On Row that has the same values in a unique index for the following fields: Uniq=''SAME''');
        Observer.Expect('onmod_statement_run|code', 'DB:RecordExists');
        Observer.Expect('onmod_statement_reached', 'No');
        Observer.Expect('onmod_statement_return', 'none');
        Observer.Expect('onmod_statement_count', '2');
        Observer.Expect('onmod_statement_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Verify();
    end;

    // Control: the unique key is enabled: Modify of a duplicate, temporary rows.
    [Test]
    procedure EnabledKey_Modify_Temporary()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        ObserveWrites(Observer, 'onmodtemp', true, true, true);
        Observer.Expect('onmodtemp_result_run', 'ok');
        Observer.Expect('onmodtemp_result_reached', 'Yes');
        Observer.Expect('onmodtemp_result_return', 'No');
        Observer.Expect('onmodtemp_result_count', '2');
        Observer.Expect('onmodtemp_result_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Expect('onmodtemp_statement_run|text', 'There is already a record in table LT DKU On Row that has the same values in a unique index for the following fields: Uniq=''SAME''');
        Observer.Expect('onmodtemp_statement_run|code', 'DB:RecordExists');
        Observer.Expect('onmodtemp_statement_reached', 'No');
        Observer.Expect('onmodtemp_statement_return', 'none');
        Observer.Expect('onmodtemp_statement_count', '2');
        Observer.Expect('onmodtemp_statement_rows', '1=SAME/first;2=OTHER/second;');
        Observer.Verify();
    end;
}

// Plain helper: holds one cell, so that its write runs in a guarded Codeunit.Run and its outcome can be read afterwards.
codeunit 73674 "LT DKU Writer"
{
    var
        OffRow: Record "LT DKU Off Row";
        TempOffRow: Record "LT DKU Off Row" temporary;
        OnRow: Record "LT DKU On Row";
        TempOnRow: Record "LT DKU On Row" temporary;
        KeyIsEnabled: Boolean;
        WriteIsModify: Boolean;
        RowsAreTemporary: Boolean;
        ResultIsUsed: Boolean;
        Reached: Boolean;
        Returned: Text;

    trigger OnRun()
    begin
        case true of
            KeyIsEnabled and RowsAreTemporary:
                WriteOn(TempOnRow);
            KeyIsEnabled:
                WriteOn(OnRow);
            RowsAreTemporary:
                WriteOff(TempOffRow);
            else
                WriteOff(OffRow);
        end;
    end;

    // Sets the cell and fills its rows: 1 and 2, with different values in Uniq.
    procedure Prepare(KeyEnabled: Boolean; IsModify: Boolean; IsTemporary: Boolean; UseResult: Boolean)
    begin
        KeyIsEnabled := KeyEnabled;
        WriteIsModify := IsModify;
        RowsAreTemporary := IsTemporary;
        ResultIsUsed := UseResult;
        Reached := false;
        Returned := 'none';
        case true of
            KeyIsEnabled and RowsAreTemporary:
                SeedOn(TempOnRow);
            KeyIsEnabled:
                SeedOn(OnRow);
            RowsAreTemporary:
                SeedOff(TempOffRow);
            else
                SeedOff(OffRow);
        end;
    end;

    procedure GetReached(): Boolean
    begin
        exit(Reached);
    end;

    procedure GetReturned(): Text
    begin
        exit(Returned);
    end;

    procedure RowCount(): Integer
    begin
        case true of
            KeyIsEnabled and RowsAreTemporary:
                exit(TempOnRow.Count());
            KeyIsEnabled:
                exit(OnRow.Count());
            RowsAreTemporary:
                exit(TempOffRow.Count());
            else
                exit(OffRow.Count());
        end;
    end;

    procedure Rows(): Text
    begin
        case true of
            KeyIsEnabled and RowsAreTemporary:
                exit(RowsOn(TempOnRow));
            KeyIsEnabled:
                exit(RowsOn(OnRow));
            RowsAreTemporary:
                exit(RowsOff(TempOffRow));
            else
                exit(RowsOff(OffRow));
        end;
    end;

    local procedure SeedOff(var Row: Record "LT DKU Off Row")
    begin
        Row.DeleteAll();
        SetOff(Row, 1, 'SAME', 'first');
        Row.Insert();
        SetOff(Row, 2, 'OTHER', 'second');
        Row.Insert();
    end;

    local procedure SetOff(var Row: Record "LT DKU Off Row"; NewId: Integer; NewUniq: Code[20]; NewNote: Text[30])
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Uniq := NewUniq;
        Row.Note := NewNote;
    end;

    // The one write of the cell.
    local procedure WriteOff(var Row: Record "LT DKU Off Row")
    var
        Ok: Boolean;
    begin
        if WriteIsModify then begin
            Row.Get(2);
            Row.Uniq := 'SAME';
            Row.Note := 'changed';
        end else
            SetOff(Row, 3, 'SAME', 'third');
        case true of
            WriteIsModify and ResultIsUsed:
                Ok := Row.Modify();
            WriteIsModify:
                Row.Modify();
            ResultIsUsed:
                Ok := Row.Insert();
            else
                Row.Insert();
        end;
        Reached := true;
        if ResultIsUsed then
            Returned := Format(Ok)
        else
            Returned := 'unused';
    end;

    local procedure RowsOff(var Row: Record "LT DKU Off Row") Result: Text
    begin
        Row.Reset();
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + '=' + Row.Uniq + '/' + Row.Note + ';';
            until Row.Next() = 0;
    end;

    local procedure SeedOn(var Row: Record "LT DKU On Row")
    begin
        Row.DeleteAll();
        SetOn(Row, 1, 'SAME', 'first');
        Row.Insert();
        SetOn(Row, 2, 'OTHER', 'second');
        Row.Insert();
    end;

    local procedure SetOn(var Row: Record "LT DKU On Row"; NewId: Integer; NewUniq: Code[20]; NewNote: Text[30])
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Uniq := NewUniq;
        Row.Note := NewNote;
    end;

    // The one write of the cell.
    local procedure WriteOn(var Row: Record "LT DKU On Row")
    var
        Ok: Boolean;
    begin
        if WriteIsModify then begin
            Row.Get(2);
            Row.Uniq := 'SAME';
            Row.Note := 'changed';
        end else
            SetOn(Row, 3, 'SAME', 'third');
        case true of
            WriteIsModify and ResultIsUsed:
                Ok := Row.Modify();
            WriteIsModify:
                Row.Modify();
            ResultIsUsed:
                Ok := Row.Insert();
            else
                Row.Insert();
        end;
        Reached := true;
        if ResultIsUsed then
            Returned := Format(Ok)
        else
            Returned := 'unused';
    end;

    local procedure RowsOn(var Row: Record "LT DKU On Row") Result: Text
    begin
        Row.Reset();
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + '=' + Row.Uniq + '/' + Row.Note + ';';
            until Row.Next() = 0;
    end;
}
