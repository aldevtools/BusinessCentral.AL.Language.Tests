// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); own tables 84919 to 84922, own table extensions 84924 and 84925; test codeunit 84926
// Probe (al-runner issue 6924): TempBlobEmptyInsertShare.al in this folder measures temporary rows inserted while their one Blob field is empty, after which
//   the same record variable moves to a new key, writes its Blob and inserts again. Here the table has a second Blob field: of the table itself or of a
//   table extension, live or with ObsoleteState = Removed (AL code cannot read that one). 1, 2 and 8 empty rows; with and without Clear; without the
//   second Insert; the second Blob written alone, together with Data, or on the earlier row.
//   Value format: the rows in key order, each followed by a comma; 'none' = no row; 'nohv' = HasValue false after CalcFields; 'hv:<text>' = the text
//   read from the Blob; on the tables where the second field is live '<Data>/<Other>'.
// Results: the same on every version below. The rule of that file holds on these tables too: each row keeps its own Blobs.
// BC versions: 27.5, 28.5, 29.0

// local object: the second Blob field of the table is what is measured
table 84919 "STR TwoBlob Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
        field(3; Other; Blob) { }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

// local object: the second Blob field of the table is what is measured
table 84920 "STR TwoBlob Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
        field(3; Other; Blob) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

// local object: the second Blob field of the table is what is measured
table 84921 "STR TwoBlob Ext Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

tableextension 84924 "STR TwoBlob Ext Live Fld" extends "STR TwoBlob Ext Live"
{
    fields
    {
        field(84924; Other; Blob) { DataClassification = SystemMetadata; }
    }
}

// local object: the second Blob field of the table is what is measured
table 84922 "STR TwoBlob Ext Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Key1) { Clustered = true; }
    }
}

tableextension 84925 "STR TwoBlob Ext Removed Fld" extends "STR TwoBlob Ext Removed"
{
    fields
    {
        field(84925; Other; Blob) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; DataClassification = SystemMetadata; }
    }
}

codeunit 84926 "STR TwoBlob Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Blob_Insert_Live_EmptyRow_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field stays empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EmptyRow_NextKeyWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field stays empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_TwoEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_TwoEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EightEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EmptyRow_ClearEveryInsert_RowsHold()
    // CLAIM: the Excel Buffer order, with Clear(Data) before every Insert, on a temporary table with a second Blob field: each row keeps its own Blob.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 3 do begin
            R.Key1 := i;
            Clear(R.Data);
            R.Insert();
        end;
        R.Key1 := 4;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        R.Key1 := 5;
        Clear(R.Data);
        R.Insert();
        for i := 1 to 5 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,nohv/nohv,hv:X/nohv,nohv/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EmptyRow_NextKeyClearWrite_NoInsert_RowHolds()
    // CLAIM: a row inserted with empty Blobs stays empty when the variable writes Data under a new key and does not insert.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,none,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CreateOutStream_Live_EmptyRow_SameKeyWrite_GetReads()
    // CLAIM: control: with no key change, Get reads back what was written into Data after the Insert.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        WriteData(R, 'X');
        for i := 1 to 1 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EmptyRow_NextKeyWriteOther_RowsHold()
    // CLAIM: an empty row stays empty when the same variable moves to a new key and writes the second Blob field only.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteOther(R, 'Y');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/hv:Y,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_EmptyRow_NextKeyWriteBoth_RowsHold()
    // CLAIM: an empty row stays empty when the same variable moves to a new key and writes both Blob fields.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteData(R, 'X');
        WriteOther(R, 'Y');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,hv:X/hv:Y,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Live_OtherFilled_NextKeyWriteData_RowsHold()
    // CLAIM: a row with only the second Blob filled keeps it, and its Data stays empty, when the same variable moves to a new key, clears both and writes Data.
    var
        R: Record "STR TwoBlob Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.Key1 := 1;
        WriteOther(R, 'Y');
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Clear(R.Other);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/hv:Y,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_EmptyRow_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed stays empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_EmptyRow_NextKeyWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed stays empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_TwoEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_TwoEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_EightEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_EmptyRow_ClearEveryInsert_RowsHold()
    // CLAIM: the Excel Buffer order, with Clear(Data) before every Insert, on a temporary table with a second Blob field with ObsoleteState = Removed: each row keeps its own Blob.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 3 do begin
            R.Key1 := i;
            Clear(R.Data);
            R.Insert();
        end;
        R.Key1 := 4;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        R.Key1 := 5;
        Clear(R.Data);
        R.Insert();
        for i := 1 to 5 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,hv:X,nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_Removed_EmptyRow_NextKeyClearWrite_NoInsert_RowHolds()
    // CLAIM: a row inserted with empty Blobs stays empty when the variable writes Data under a new key and does not insert.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,none,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CreateOutStream_Removed_EmptyRow_SameKeyWrite_GetReads()
    // CLAIM: control: with no key change, Get reads back what was written into Data after the Insert.
    var
        R: Record "STR TwoBlob Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        WriteData(R, 'X');
        for i := 1 to 1 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EmptyRow_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field from a table extension stays empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EmptyRow_NextKeyWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field from a table extension stays empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_TwoEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field from a table extension stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_TwoEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field from a table extension stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field from a table extension stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EightEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field from a table extension stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,nohv/nohv,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EmptyRow_ClearEveryInsert_RowsHold()
    // CLAIM: the Excel Buffer order, with Clear(Data) before every Insert, on a temporary table with a second Blob field from a table extension: each row keeps its own Blob.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 3 do begin
            R.Key1 := i;
            Clear(R.Data);
            R.Insert();
        end;
        R.Key1 := 4;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        R.Key1 := 5;
        Clear(R.Data);
        R.Insert();
        for i := 1 to 5 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/nohv,nohv/nohv,hv:X/nohv,nohv/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EmptyRow_NextKeyClearWrite_NoInsert_RowHolds()
    // CLAIM: a row inserted with empty Blobs stays empty when the variable writes Data under a new key and does not insert.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,none,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CreateOutStream_ExtLive_EmptyRow_SameKeyWrite_GetReads()
    // CLAIM: control: with no key change, Get reads back what was written into Data after the Insert.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        WriteData(R, 'X');
        for i := 1 to 1 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EmptyRow_NextKeyWriteOther_RowsHold()
    // CLAIM: an empty row stays empty when the same variable moves to a new key and writes the second Blob field only.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteOther(R, 'Y');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,nohv/hv:Y,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_EmptyRow_NextKeyWriteBoth_RowsHold()
    // CLAIM: an empty row stays empty when the same variable moves to a new key and writes both Blob fields.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteData(R, 'X');
        WriteOther(R, 'Y');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/nohv,hv:X/hv:Y,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtLive_OtherFilled_NextKeyWriteData_RowsHold()
    // CLAIM: a row with only the second Blob filled keeps it, and its Data stays empty, when the same variable moves to a new key, clears both and writes Data.
    var
        R: Record "STR TwoBlob Ext Live" temporary;
        i: Integer;
        Rows: Text;
    begin
        R.Key1 := 1;
        WriteOther(R, 'Y');
        R.Insert();
        R.Key1 := 2;
        Clear(R.Data);
        Clear(R.Other);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv/hv:Y,hv:X/nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_EmptyRow_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed from a table extension stays empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_EmptyRow_NextKeyWriteInsert_RowsHold()
    // CLAIM: 1 row inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed from a table extension stays empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_TwoEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed from a table extension stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_TwoEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 2 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed from a table extension stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 2 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 3;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 3 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_EightEmptyRows_NextKeyClearWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed from a table extension stay empty when the same variable moves to a new key, clears and writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_EightEmptyRows_NextKeyWriteInsert_RowsHold()
    // CLAIM: 8 rows inserted with empty Blobs in a temporary table with a second Blob field with ObsoleteState = Removed from a table extension stay empty when the same variable moves to a new key, writes Data and inserts.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 8 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 9;
        WriteData(R, 'X');
        R.Insert();
        for i := 1 to 9 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,nohv,nohv,nohv,nohv,nohv,hv:X,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_EmptyRow_ClearEveryInsert_RowsHold()
    // CLAIM: the Excel Buffer order, with Clear(Data) before every Insert, on a temporary table with a second Blob field with ObsoleteState = Removed from a table extension: each row keeps its own Blob.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 3 do begin
            R.Key1 := i;
            Clear(R.Data);
            R.Insert();
        end;
        R.Key1 := 4;
        Clear(R.Data);
        WriteData(R, 'X');
        R.Insert();
        R.Key1 := 5;
        Clear(R.Data);
        R.Insert();
        for i := 1 to 5 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,nohv,nohv,hv:X,nohv,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_Insert_ExtRemoved_EmptyRow_NextKeyClearWrite_NoInsert_RowHolds()
    // CLAIM: a row inserted with empty Blobs stays empty when the variable writes Data under a new key and does not insert.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        R.Key1 := 2;
        Clear(R.Data);
        WriteData(R, 'X');
        for i := 1 to 2 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'nohv,none,');
        Observer.Verify();
    end;

    [Test]
    procedure Blob_CreateOutStream_ExtRemoved_EmptyRow_SameKeyWrite_GetReads()
    // CLAIM: control: with no key change, Get reads back what was written into Data after the Insert.
    var
        R: Record "STR TwoBlob Ext Removed" temporary;
        i: Integer;
        Rows: Text;
    begin
        for i := 1 to 1 do begin
            R.Key1 := i;
            R.Insert();
        end;
        WriteData(R, 'X');
        for i := 1 to 1 do
            Rows += Row(R, i) + ',';
        Observer.Observe('rows', Rows);
        Observer.Expect('rows', 'hv:X,');
        Observer.Verify();
    end;

    local procedure WriteData(var R: Record "STR TwoBlob Live" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    local procedure WriteOther(var R: Record "STR TwoBlob Live" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Other.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    // 'none' without a row, else the facts of Data, '/' and the facts of Other: 'nohv' when it has no value, 'hv:<text>' when it has.
    local procedure Row(var R: Record "STR TwoBlob Live" temporary; K: Integer) Facts: Text
    var
        I: InStream;
        T: Text;
    begin
        if not R.Get(K) then
            exit('none');
        R.CalcFields(Data, Other);
        Facts := 'nohv';
        if R.Data.HasValue() then begin
            R.Data.CreateInStream(I, TextEncoding::UTF8);
            I.ReadText(T);
            Facts := 'hv:' + T;
        end;
        if not R.Other.HasValue() then
            exit(Facts + '/nohv');
        R.Other.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
        Facts += '/hv:' + T;
    end;

    local procedure WriteData(var R: Record "STR TwoBlob Removed" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    // 'none' without a row, else the facts of Data: 'nohv' when it has no value, 'hv:<text>' when it has.
    local procedure Row(var R: Record "STR TwoBlob Removed" temporary; K: Integer) Facts: Text
    var
        I: InStream;
        T: Text;
    begin
        if not R.Get(K) then
            exit('none');
        R.CalcFields(Data);
        Facts := 'nohv';
        if R.Data.HasValue() then begin
            R.Data.CreateInStream(I, TextEncoding::UTF8);
            I.ReadText(T);
            Facts := 'hv:' + T;
        end;
    end;

    local procedure WriteData(var R: Record "STR TwoBlob Ext Live" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    local procedure WriteOther(var R: Record "STR TwoBlob Ext Live" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Other.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    // 'none' without a row, else the facts of Data, '/' and the facts of Other: 'nohv' when it has no value, 'hv:<text>' when it has.
    local procedure Row(var R: Record "STR TwoBlob Ext Live" temporary; K: Integer) Facts: Text
    var
        I: InStream;
        T: Text;
    begin
        if not R.Get(K) then
            exit('none');
        R.CalcFields(Data, Other);
        Facts := 'nohv';
        if R.Data.HasValue() then begin
            R.Data.CreateInStream(I, TextEncoding::UTF8);
            I.ReadText(T);
            Facts := 'hv:' + T;
        end;
        if not R.Other.HasValue() then
            exit(Facts + '/nohv');
        R.Other.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
        Facts += '/hv:' + T;
    end;

    local procedure WriteData(var R: Record "STR TwoBlob Ext Removed" temporary; T: Text)
    var
        O: OutStream;
    begin
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText(T);
    end;

    // 'none' without a row, else the facts of Data: 'nohv' when it has no value, 'hv:<text>' when it has.
    local procedure Row(var R: Record "STR TwoBlob Ext Removed" temporary; K: Integer) Facts: Text
    var
        I: InStream;
        T: Text;
    begin
        if not R.Get(K) then
            exit('none');
        R.CalcFields(Data);
        Facts := 'nohv';
        if R.Data.HasValue() then begin
            R.Data.CreateInStream(I, TextEncoding::UTF8);
            I.ReadText(T);
            Facts := 'hv:' + T;
        end;
    end;
}
