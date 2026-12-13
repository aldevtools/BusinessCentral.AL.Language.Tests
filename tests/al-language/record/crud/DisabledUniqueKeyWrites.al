// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-unique-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-enabled-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73673 "LT DKU Off Row" and 73674 "LT DKU On Row", helper codeunit 73674 "LT DKU
//   Writer"; test codeunit 73673
// local object: the unique key of each table is what the tests measure.
// Probe: does a key with Unique = true and Enabled = false refuse a duplicate? The two tables differ in one property: key
//   UniqueKey (Uniq) has Enabled = false in table 73673 and is enabled in table 73674, the control.
//   Observe round: every test ends with Observer.Finish(), so the CI run reports the readings (OBSERVE messages) and the tests fail
//   on purpose; the assertions follow.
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

    local procedure ObserveWrites(Prefix: Text; KeyEnabled: Boolean; IsModify: Boolean; Temporary: Boolean)
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveWrite(Observer, Prefix + '_result', KeyEnabled, IsModify, Temporary, true);
        ObserveWrite(Observer, Prefix + '_statement', KeyEnabled, IsModify, Temporary, false);
        Observer.Finish();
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
    begin
        Initialize();
        ObserveWrites('offins', false, false, false);
    end;

    // The unique key is disabled: Insert of a duplicate, temporary rows.
    [Test]
    procedure DisabledKey_Insert_Temporary()
    begin
        Initialize();
        ObserveWrites('offinstemp', false, false, true);
    end;

    // The unique key is disabled: Modify of a duplicate, stored rows.
    [Test]
    procedure DisabledKey_Modify_Stored()
    begin
        Initialize();
        ObserveWrites('offmod', false, true, false);
    end;

    // The unique key is disabled: Modify of a duplicate, temporary rows.
    [Test]
    procedure DisabledKey_Modify_Temporary()
    begin
        Initialize();
        ObserveWrites('offmodtemp', false, true, true);
    end;

    // Control: the unique key is enabled: Insert of a duplicate, stored rows.
    [Test]
    procedure EnabledKey_Insert_Stored()
    begin
        Initialize();
        ObserveWrites('onins', true, false, false);
    end;

    // Control: the unique key is enabled: Insert of a duplicate, temporary rows.
    [Test]
    procedure EnabledKey_Insert_Temporary()
    begin
        Initialize();
        ObserveWrites('oninstemp', true, false, true);
    end;

    // Control: the unique key is enabled: Modify of a duplicate, stored rows.
    [Test]
    procedure EnabledKey_Modify_Stored()
    begin
        Initialize();
        ObserveWrites('onmod', true, true, false);
    end;

    // Control: the unique key is enabled: Modify of a duplicate, temporary rows.
    [Test]
    procedure EnabledKey_Modify_Temporary()
    begin
        Initialize();
        ObserveWrites('onmodtemp', true, true, true);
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
