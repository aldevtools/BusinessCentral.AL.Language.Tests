// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer; table "REC CalcFields Blob Row" of LTBACFLib.Codeunit.al
// BC versions: 27.5+
//
// Area: a temporary record inserted with an empty Blob, a value put into the Blob in hand, then another value in the primary key and a
//   write, Clear or Insert under it (al-runner issue 11730). Cells: 3 kinds of primary key x 4 ways to fill the Blob x 13 steps after the
//   key change. Each cell gives the Blob in hand as text[Length], then the row of the first key and the row of the second key after Get
//   and CalcFields; '-' is a Blob without a value, 'none' no row.
// Facts: the value that came in before the key change is in the first row, and no later step changes that row, also not a write or a
//   Clear after the first key is set again. An Insert right after the key change stores no value. The kind of key makes no difference.
// Skipped: Validate of the key field (measured with the Integer key: the same), a record of a database table (CalcFieldsNoRowStreams.al).
codeunit 96323 "REC Blob Key Change Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CleanUp: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Empty_NewKey_FirstRowStaysEmpty()
    // Primary key of one Integer field. Between the Insert and the key change: no value. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'nothing', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '- | - | none');
        Observer.Expect('insert', '- | - | -');
        Observer.Expect('clear', '- | - | none');
        Observer.Expect('clear, insert', '- | - | -');
        Observer.Expect('write', 'Y[1] | - | none');
        Observer.Expect('write, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('assign', 'Y[1] | - | none');
        Observer.Expect('assign, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | - | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Empty_EmptyText_FirstRowStaysEmpty()
    // Primary key of one Integer field. Between the Insert and the key change: no value. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'nothing', 'write an empty text');
        Observer.Expect('write an empty text', '- | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Empty_FirstKeyAgain_FirstRowStaysEmpty()
    // Primary key of one Integer field. Between the Insert and the key change: no value. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'nothing', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | - | none');
        Observer.Expect('first key again, clear', '- | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Written_NewKey_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: a value written through an OutStream. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'written', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Written_EmptyText_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: a value written through an OutStream. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'written', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Written_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: a value written through an OutStream. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'written', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Assigned_NewKey_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: a value assigned from another record. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'assigned', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Assigned_EmptyText_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: a value assigned from another record. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'assigned', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_Assigned_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: a value assigned from another record. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'assigned', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_ClearedWritten_NewKey_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: the field cleared, then a value written. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'cleared', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_ClearedWritten_EmptyText_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: the field cleared, then a value written. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'cleared', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_IntegerKey_ClearedWritten_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of one Integer field. Between the Insert and the key change: the field cleared, then a value written. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        IntegerKeyCells(Observer, 'cleared', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Empty_NewKey_FirstRowStaysEmpty()
    // Primary key of one Text field. Between the Insert and the key change: no value. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'nothing', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '- | - | none');
        Observer.Expect('insert', '- | - | -');
        Observer.Expect('clear', '- | - | none');
        Observer.Expect('clear, insert', '- | - | -');
        Observer.Expect('write', 'Y[1] | - | none');
        Observer.Expect('write, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('assign', 'Y[1] | - | none');
        Observer.Expect('assign, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | - | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Empty_EmptyText_FirstRowStaysEmpty()
    // Primary key of one Text field. Between the Insert and the key change: no value. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'nothing', 'write an empty text');
        Observer.Expect('write an empty text', '- | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Empty_FirstKeyAgain_FirstRowStaysEmpty()
    // Primary key of one Text field. Between the Insert and the key change: no value. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'nothing', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | - | none');
        Observer.Expect('first key again, clear', '- | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Written_NewKey_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: a value written through an OutStream. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'written', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Written_EmptyText_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: a value written through an OutStream. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'written', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Written_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: a value written through an OutStream. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'written', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Assigned_NewKey_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: a value assigned from another record. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'assigned', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Assigned_EmptyText_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: a value assigned from another record. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'assigned', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_Assigned_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: a value assigned from another record. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'assigned', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_ClearedWritten_NewKey_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: the field cleared, then a value written. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'cleared', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_ClearedWritten_EmptyText_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: the field cleared, then a value written. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'cleared', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_TextKey_ClearedWritten_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of one Text field. Between the Insert and the key change: the field cleared, then a value written. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        TextKeyCells(Observer, 'cleared', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Empty_NewKey_FirstRowStaysEmpty()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: no value. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'nothing', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '- | - | none');
        Observer.Expect('insert', '- | - | -');
        Observer.Expect('clear', '- | - | none');
        Observer.Expect('clear, insert', '- | - | -');
        Observer.Expect('write', 'Y[1] | - | none');
        Observer.Expect('write, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('assign', 'Y[1] | - | none');
        Observer.Expect('assign, insert', 'Y[1] | - | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | - | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Empty_EmptyText_FirstRowStaysEmpty()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: no value. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'nothing', 'write an empty text');
        Observer.Expect('write an empty text', '- | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Empty_FirstKeyAgain_FirstRowStaysEmpty()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: no value. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'nothing', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | - | none');
        Observer.Expect('first key again, clear', '- | - | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Written_NewKey_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: a value written through an OutStream. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'written', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Written_EmptyText_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: a value written through an OutStream. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'written', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Written_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: a value written through an OutStream. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'written', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Assigned_NewKey_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: a value assigned from another record. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'assigned', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Assigned_EmptyText_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: a value assigned from another record. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'assigned', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_Assigned_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: a value assigned from another record. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'assigned', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_ClearedWritten_NewKey_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: the field cleared, then a value written. After it: the steps under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'cleared', 'nothing|insert|clear|clear, insert|write|write, insert|clear, write, insert|assign|assign, insert|CalcFields, write, insert');
        Observer.Expect('nothing', '[1] | X[1] | none');
        Observer.Expect('insert', '[1] | X[1] | -');
        Observer.Expect('clear', '- | X[1] | none');
        Observer.Expect('clear, insert', '- | X[1] | -');
        Observer.Expect('write', 'Y[1] | X[1] | none');
        Observer.Expect('write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('clear, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('assign', 'Y[1] | X[1] | none');
        Observer.Expect('assign, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Expect('CalcFields, write, insert', 'Y[1] | X[1] | Y[1]');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_ClearedWritten_EmptyText_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: the field cleared, then a value written. After it: an empty text written under the new key.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'cleared', 'write an empty text');
        Observer.Expect('write an empty text', '- | X[1] | none');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_KeyChanged_CodeIntegerKey_ClearedWritten_FirstKeyAgain_FirstRowKeepsValue()
    // Primary key of a Code and an Integer field, the Code field changes. Between the Insert and the key change: the field cleared, then a value written. After it: the first key set again, then a write or a Clear.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CleanUp.Initialize();
        CodeIntegerKeyCells(Observer, 'cleared', 'first key again, write|first key again, clear');
        Observer.Expect('first key again, write', 'Y[1] | X[1] | none');
        Observer.Expect('first key again, clear', '- | X[1] | none');
        Observer.Verify();
    end;

    local procedure IntegerKeyCells(var Observer: Codeunit "Probe Observer"; Fill: Text; Steps: Text)
    var
        Row: Record "REC CalcFields Blob Row" temporary;
        Step: Text;
        InHand: Text;
        First: Text;
    begin
        foreach Step in Steps.Split('|') do begin
            IntegerKeyCell(Row, Fill, Step);
            InHand := ValueOf(Row);
            First := RowValue(Row, 1);
            Observer.Observe(Step, InHand + ' | ' + First + ' | ' + RowValue(Row, 2));
        end;
    end;

    local procedure IntegerKeyCell(var Row: Record "REC CalcFields Blob Row" temporary; Fill: Text; Step: Text)
    var
        Other: Record "REC CalcFields Blob Row" temporary;
    begin
        Row.DeleteAll();
        Clear(Row);
        Row.Key1 := 1;
        Row.Insert();
        case Fill of
            'written':
                Write(Row, 'X');
            'assigned':
                begin
                    Write(Other, 'X');
                    Row.Content := Other.Content;
                    Clear(Other);
                end;
            'cleared':
                begin
                    Clear(Row.Content);
                    Write(Row, 'X');
                end;
        end;
        Row.Key1 := 2;
        case Step of
            'insert':
                Row.Insert();
            'clear':
                Clear(Row.Content);
            'clear, insert':
                begin
                    Clear(Row.Content);
                    Row.Insert();
                end;
            'write':
                Write(Row, 'Y');
            'write, insert':
                begin
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'clear, write, insert':
                begin
                    Clear(Row.Content);
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'assign':
                begin
                    Write(Other, 'Y');
                    Row.Content := Other.Content;
                end;
            'assign, insert':
                begin
                    Write(Other, 'Y');
                    Row.Content := Other.Content;
                    Row.Insert();
                end;
            'CalcFields, write, insert':
                begin
                    Row.CalcFields(Content);
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'write an empty text':
                Write(Row, '');
            'first key again, write':
                begin
                    Row.Key1 := 1;
                    Write(Row, 'Y');
                end;
            'first key again, clear':
                begin
                    Row.Key1 := 1;
                    Clear(Row.Content);
                end;
        end;
    end;

    local procedure Write(var Row: Record "REC CalcFields Blob Row" temporary; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Content.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure RowValue(var Row: Record "REC CalcFields Blob Row" temporary; KeyValue: Integer): Text
    begin
        if not Row.Get(KeyValue) then
            exit('none');
        Row.CalcFields(Content);
        exit(ValueOf(Row));
    end;

    local procedure ValueOf(var Row: Record "REC CalcFields Blob Row" temporary): Text
    var
        IS: InStream;
        Value: Text;
    begin
        if not Row.Content.HasValue() then
            exit('-');
        Row.Content.CreateInStream(IS);
        IS.ReadText(Value);
        exit(StrSubstNo('%1[%2]', Value, Row.Content.Length()));
    end;

    local procedure TextKeyCells(var Observer: Codeunit "Probe Observer"; Fill: Text; Steps: Text)
    var
        Row: Record "REC Blob Text Key Row" temporary;
        Step: Text;
        InHand: Text;
        First: Text;
    begin
        foreach Step in Steps.Split('|') do begin
            TextKeyCell(Row, Fill, Step);
            InHand := ValueOf(Row);
            First := RowValue(Row, 'A');
            Observer.Observe(Step, InHand + ' | ' + First + ' | ' + RowValue(Row, 'B'));
        end;
    end;

    local procedure TextKeyCell(var Row: Record "REC Blob Text Key Row" temporary; Fill: Text; Step: Text)
    var
        Other: Record "REC Blob Text Key Row" temporary;
    begin
        Row.DeleteAll();
        Clear(Row);
        Row.Key1 := 'A';
        Row.Insert();
        case Fill of
            'written':
                Write(Row, 'X');
            'assigned':
                begin
                    Write(Other, 'X');
                    Row.Content := Other.Content;
                    Clear(Other);
                end;
            'cleared':
                begin
                    Clear(Row.Content);
                    Write(Row, 'X');
                end;
        end;
        Row.Key1 := 'B';
        case Step of
            'insert':
                Row.Insert();
            'clear':
                Clear(Row.Content);
            'clear, insert':
                begin
                    Clear(Row.Content);
                    Row.Insert();
                end;
            'write':
                Write(Row, 'Y');
            'write, insert':
                begin
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'clear, write, insert':
                begin
                    Clear(Row.Content);
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'assign':
                begin
                    Write(Other, 'Y');
                    Row.Content := Other.Content;
                end;
            'assign, insert':
                begin
                    Write(Other, 'Y');
                    Row.Content := Other.Content;
                    Row.Insert();
                end;
            'CalcFields, write, insert':
                begin
                    Row.CalcFields(Content);
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'write an empty text':
                Write(Row, '');
            'first key again, write':
                begin
                    Row.Key1 := 'A';
                    Write(Row, 'Y');
                end;
            'first key again, clear':
                begin
                    Row.Key1 := 'A';
                    Clear(Row.Content);
                end;
        end;
    end;

    local procedure Write(var Row: Record "REC Blob Text Key Row" temporary; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Content.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure RowValue(var Row: Record "REC Blob Text Key Row" temporary; KeyValue: Text[10]): Text
    begin
        if not Row.Get(KeyValue) then
            exit('none');
        Row.CalcFields(Content);
        exit(ValueOf(Row));
    end;

    local procedure ValueOf(var Row: Record "REC Blob Text Key Row" temporary): Text
    var
        IS: InStream;
        Value: Text;
    begin
        if not Row.Content.HasValue() then
            exit('-');
        Row.Content.CreateInStream(IS);
        IS.ReadText(Value);
        exit(StrSubstNo('%1[%2]', Value, Row.Content.Length()));
    end;

    local procedure CodeIntegerKeyCells(var Observer: Codeunit "Probe Observer"; Fill: Text; Steps: Text)
    var
        Row: Record "REC Blob Two Keys Row" temporary;
        Step: Text;
        InHand: Text;
        First: Text;
    begin
        foreach Step in Steps.Split('|') do begin
            CodeIntegerKeyCell(Row, Fill, Step);
            InHand := ValueOf(Row);
            First := RowValue(Row, 'A');
            Observer.Observe(Step, InHand + ' | ' + First + ' | ' + RowValue(Row, 'B'));
        end;
    end;

    local procedure CodeIntegerKeyCell(var Row: Record "REC Blob Two Keys Row" temporary; Fill: Text; Step: Text)
    var
        Other: Record "REC Blob Two Keys Row" temporary;
    begin
        Row.DeleteAll();
        Clear(Row);
        Row.Key1 := 'A';
        Row.Insert();
        case Fill of
            'written':
                Write(Row, 'X');
            'assigned':
                begin
                    Write(Other, 'X');
                    Row.Content := Other.Content;
                    Clear(Other);
                end;
            'cleared':
                begin
                    Clear(Row.Content);
                    Write(Row, 'X');
                end;
        end;
        Row.Key1 := 'B';
        case Step of
            'insert':
                Row.Insert();
            'clear':
                Clear(Row.Content);
            'clear, insert':
                begin
                    Clear(Row.Content);
                    Row.Insert();
                end;
            'write':
                Write(Row, 'Y');
            'write, insert':
                begin
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'clear, write, insert':
                begin
                    Clear(Row.Content);
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'assign':
                begin
                    Write(Other, 'Y');
                    Row.Content := Other.Content;
                end;
            'assign, insert':
                begin
                    Write(Other, 'Y');
                    Row.Content := Other.Content;
                    Row.Insert();
                end;
            'CalcFields, write, insert':
                begin
                    Row.CalcFields(Content);
                    Write(Row, 'Y');
                    Row.Insert();
                end;
            'write an empty text':
                Write(Row, '');
            'first key again, write':
                begin
                    Row.Key1 := 'A';
                    Write(Row, 'Y');
                end;
            'first key again, clear':
                begin
                    Row.Key1 := 'A';
                    Clear(Row.Content);
                end;
        end;
    end;

    local procedure Write(var Row: Record "REC Blob Two Keys Row" temporary; Value: Text)
    var
        OS: OutStream;
    begin
        Row.Content.CreateOutStream(OS);
        OS.WriteText(Value);
    end;

    local procedure RowValue(var Row: Record "REC Blob Two Keys Row" temporary; KeyValue: Code[10]): Text
    begin
        if not Row.Get(KeyValue) then
            exit('none');
        Row.CalcFields(Content);
        exit(ValueOf(Row));
    end;

    local procedure ValueOf(var Row: Record "REC Blob Two Keys Row" temporary): Text
    var
        IS: InStream;
        Value: Text;
    begin
        if not Row.Content.HasValue() then
            exit('-');
        Row.Content.CreateInStream(IS);
        IS.ReadText(Value);
        exit(StrSubstNo('%1[%2]', Value, Row.Content.Length()));
    end;
}

// local object: the kind of the primary key is under test
table 96324 "REC Blob Text Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Text[10]) { }
        field(2; Content; Blob) { }
    }
    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

// local object: the kind of the primary key is under test
table 96325 "REC Blob Two Keys Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Code[10]) { }
        field(2; Key2; Integer) { }
        field(3; Content; Blob) { }
    }
    keys
    {
        key(PK; Key1, Key2) { Clustered = true; }
    }
}
