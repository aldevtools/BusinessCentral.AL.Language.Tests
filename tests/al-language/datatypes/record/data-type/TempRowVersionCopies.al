// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76920 to 76922 and 76928 to 76930, page 76923, test codeunits 76924 to 76927 and 76931
// local object: the temporary records, their copies and the reads of SystemRowVersion are what is under test.
// Probe (al-runner, pin bump group "contradicts", part A): SystemRowVersion of a TEMPORARY record after every way a row reaches the
//   record. Two start states: a fresh row (Init, then written in the temporary table) and a row copied from a database row (it holds
//   that row's SystemRowVersion). Shapes: := from a temporary and from a database record, Copy with and without ShareTable, a shared
//   Copy then Get, TransferFields from a database record, a temporary record and another table, RecordRef GetTable then SetTable,
//   a var parameter bound to the field, a copy into a database record; the writes Insert(true), Insert(false), the Boolean form,
//   Modify(true), Modify(false), Rename, Validate then Modify, ModifyAll, DeleteAll then Insert, a second Insert after a key change,
//   RecordRef.Modify; the readers TestField, FieldError, Format of a FieldRef, a page control, a filtered find, CalcSums, a filtered
//   DeleteAll and ModifyAll, a page filter and SetCurrentKey. Table "TRV Row" has no SQLTimestamp field; "TRV Stamp Row" has one.
//   Codeunit 76927 adds the reader forms: TestField with a value and with an ErrorInfo, FieldError with a text and with an ErrorInfo,
//   FieldRef.TestField and FieldRef.FieldError, TestField and FieldError of a database record that got a temporary buffer by :=,
//   filtered FindSet/Next, Find('-'), Find('+')/Next(-1), FindLast, DeleteAll(true) and ModifyAll(..., true) with a filter on
//   SystemRowVersion (table "TRV Trig Row" logs Rec and xRec in OnModify and OnDelete), and FieldRef.CalcSum. Codeunit 76931 adds a var
//   parameter bound to the field (read, then later reads; a write through it), the readers after Init of a buffer that held a database
//   row, and a declared key on SystemRowVersion ("TRV Key Row"). Error texts write the database row's version as <db>.
//   A database row's version differs per run: values are written as zero, as "db" (equal to the database row's SystemRowVersion),
//   or as a relation to it.
// Probe: written against BC 27.5, 28.5 and 29.0 (BC on Linux, the corpus CI leg setup); every literal asserted below is what BC produced.
// Facts (27, 28 and 29 alike):
//   - A temporary record never stamps a row: SystemRowVersion (and an SQLTimestamp field) is whatever the buffer held before the
//     write. A fresh row reads 0 after every write; a buffer that holds a database row's version keeps it through Insert (all forms),
//     Modify (all forms), Validate then Modify, Rename, ModifyAll, DeleteAll or Delete then Insert, a second Insert after a key change
//     and RecordRef.Modify and Insert, and Get returns it.
//   - Init and Reset keep the version (and the SQLTimestamp field); Clear sets it to 0.
//   - :=, Copy (with and without ShareTable), TransferFields between records of the same table, RecordRef GetTable then SetTable and
//     a var or value parameter carry the source buffer's version, 0 or not, temporary or database source. Copy without ShareTable
//     copies no rows. TransferFields from another table gives 0. A database record that gets a temporary buffer by := holds its
//     version until Insert, which stamps a new one (above the earlier database row's).
//   - Readers see the held value: TestField of 0 fails with "timestamp must have a value ...", FieldError says "timestamp must not
//     be 0 ...", Format of a FieldRef and a page control give 0 or the held value, filters and SetCurrentKey on SystemRowVersion
//     (record, DeleteAll, ModifyAll, page filter) treat fresh rows as 0. CalcSums of SystemRowVersion is an error.
//   - TestField(SystemRowVersion, 0) passes for a fresh row and fails for a db copy ("timestamp must be equal to '0'  in TRV Row:
//     Id=D1. Current value is '<db>'."); the ErrorInfo forms give the same texts, its Message is not used. FieldError of a db copy
//     says "timestamp must not be <db> ..."; FieldError with an ErrorInfo uses its Message as the text. FieldRef.TestField and
//     FieldRef.FieldError give the Record texts. A database record that got a temporary buffer by := reads the held value (0 fails
//     TestField, a db copy passes). FieldRef.CalcSum gives the CalcSums error.
//   - Init keeps the held version, so a row inserted after Init of a buffer that held a db copy holds the db version: filtered
//     FindSet, Find, FindLast and a key on SystemRowVersion all compare these held values; equal values sort in primary key order.
//     DeleteAll(true) and ModifyAll(..., true) run the triggers on the temporary rows the filter selects; Rec and xRec read the held
//     value. A var parameter bound to the field reads the held value and leaves it; a write through it sets the field (Modify keeps it).
// BC versions: 27, 28, 29

table 76920 "TRV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Note; Text[30])
        {
            trigger OnValidate()
            begin
                Other := 'validated';
            end;
        }
        field(3; Amount; Decimal) { }
        field(4; Other; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76921 "TRV Stamp Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Note; Text[30]) { }
        field(3; Stamp; BigInteger) { SQLTimestamp = true; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 76922 "TRV Other Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Note; Text[30]) { }
        field(3; Amount; Decimal) { }
        field(4; Other; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 76923 "TRV Temp List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "TRV Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(RowVersion; Rec.SystemRowVersion) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Db: Record "TRV Row";
    begin
        Rec.Init();
        Rec.Id := 'A';
        Rec.Insert();
        if Db.Get('D1') then begin
            Rec := Db;
            Rec.Insert();
        end;
    end;
}

table 76928 "TRV Trig Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Record "TRV Trig Log";
    begin
        Log.Init();
        Log.Line := 'M ' + Rec.Id + ' rec=' + Format(Rec.SystemRowVersion) + ' xrec=' + Format(xRec.SystemRowVersion) + ' temp=' + Format(Rec.IsTemporary());
        Log.Insert();
    end;

    trigger OnDelete()
    var
        Log: Record "TRV Trig Log";
    begin
        Log.Init();
        Log.Line := 'D ' + Rec.Id + ' rec=' + Format(Rec.SystemRowVersion) + ' temp=' + Format(Rec.IsTemporary());
        Log.Insert();
    end;
}

table 76929 "TRV Trig Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Entry; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }

    keys
    {
        key(PK; Entry) { Clustered = true; }
    }
}

table 76930 "TRV Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(RV; SystemRowVersion) { }
    }
}

codeunit 76924 "TRV Copy Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rel(V: BigInteger; DbV: BigInteger): Text
    begin
        if V = 0 then
            exit('zero');
        if V = DbV then
            exit('db');
        if V > DbV then
            exit('above db');
        if V > 0 then
            exit('positive below db');
        exit('negative');
    end;

    local procedure MakeDb(var Db: Record "TRV Row"): BigInteger
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Note := 'db';
        Db.Insert();
        Db.Get('D1');
        exit(Db.SystemRowVersion);
    end;

    local procedure ReadVar(var V: BigInteger): BigInteger
    begin
        exit(V);
    end;

    local procedure ReadValue(V: BigInteger): BigInteger
    begin
        exit(V);
    end;

    [Test]
    procedure Assign_TempToTemp_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
    begin
        T.Init();
        T.Id := 'T1';
        T.Insert();
        U := T;
        Observer.Observe('assigned', Rel(U.SystemRowVersion, 0));
        U.Insert();
        Observer.Observe('assigned then insert', Rel(U.SystemRowVersion, 0));
        U.Get('T1');
        Observer.Observe('assigned insert get', Rel(U.SystemRowVersion, 0));
        Observer.Observe('source after', Rel(T.SystemRowVersion, 0));
        Observer.Expect('assigned', 'zero');
        Observer.Expect('assigned then insert', 'zero');
        Observer.Expect('assigned insert get', 'zero');
        Observer.Expect('source after', 'zero');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_DbToTemp()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Observer.Observe('db', Rel(DbV, 0));
        U := Db;
        Observer.Observe('assigned', Rel(U.SystemRowVersion, DbV));
        U.Insert();
        Observer.Observe('inserted', Rel(U.SystemRowVersion, DbV));
        U.Get('D1');
        Observer.Observe('get', Rel(U.SystemRowVersion, DbV));
        U.Note := 'x';
        U.Modify();
        Observer.Observe('modified', Rel(U.SystemRowVersion, DbV));
        U.Get('D1');
        Observer.Observe('modified get', Rel(U.SystemRowVersion, DbV));
        Observer.Expect('db', 'above db');
        Observer.Expect('assigned', 'db');
        Observer.Expect('inserted', 'db');
        Observer.Expect('get', 'db');
        Observer.Expect('modified', 'db');
        Observer.Expect('modified get', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempToTemp_FromDb()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T := Db;
        T.Insert();
        U := T;
        Observer.Observe('assigned', Rel(U.SystemRowVersion, DbV));
        U.Insert();
        Observer.Observe('assigned then insert', Rel(U.SystemRowVersion, DbV));
        U.Get('D1');
        Observer.Observe('assigned insert get', Rel(U.SystemRowVersion, DbV));
        T.Get('D1');
        U := T;
        Observer.Observe('assigned after get', Rel(U.SystemRowVersion, DbV));
        Observer.Expect('assigned', 'db');
        Observer.Expect('assigned then insert', 'db');
        Observer.Expect('assigned insert get', 'db');
        Observer.Expect('assigned after get', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_NoShare()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T.Init();
        T.Id := 'T1';
        T.Insert();
        U.Copy(T);
        Observer.Observe('copy of fresh', Rel(U.SystemRowVersion, DbV));
        Observer.Observe('copy count', Format(U.Count()));
        T := Db;
        T.Insert();
        Clear(U);
        U.Copy(T);
        Observer.Observe('copy of db row', Rel(U.SystemRowVersion, DbV));
        Observer.Observe('copy of db row count', Format(U.Count()));
        Observer.Expect('copy of fresh', 'zero');
        Observer.Expect('copy count', '0');
        Observer.Expect('copy of db row', 'db');
        Observer.Expect('copy of db row count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_Share_Get()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T.Init();
        T.Id := 'T1';
        T.Insert();
        U.Copy(T, true);
        Observer.Observe('shared copy of fresh', Rel(U.SystemRowVersion, DbV));
        T := Db;
        T.Insert();
        U.Get('T1');
        Observer.Observe('shared get fresh', Rel(U.SystemRowVersion, DbV));
        U.Get('D1');
        Observer.Observe('shared get from db', Rel(U.SystemRowVersion, DbV));
        U.Note := 'y';
        U.Modify();
        T.Get('D1');
        Observer.Observe('shared modify, source get', Rel(T.SystemRowVersion, DbV));
        T.Get('T1');
        U.Copy(T, true);
        Observer.Observe('shared copy positioned on fresh', Rel(U.SystemRowVersion, DbV));
        Observer.Expect('shared copy of fresh', 'zero');
        Observer.Expect('shared get fresh', 'zero');
        Observer.Expect('shared get from db', 'db');
        Observer.Expect('shared modify, source get', 'db');
        Observer.Expect('shared copy positioned on fresh', 'zero');
        Observer.Verify();
    end;

    // Init after the buffer held a database row's version, and a row inserted from that buffer.
    [Test]
    procedure Init_AfterDbCopy()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
        S: Record "TRV Stamp Row";
        TS: Record "TRV Stamp Row" temporary;
        DbV: BigInteger;
        SV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T := Db;
        T.Init();
        Observer.Observe('init after assign', Rel(T.SystemRowVersion, DbV) + ' key ' + T.Id);
        T.Id := 'N1';
        T.Insert();
        Observer.Observe('init insert', Rel(T.SystemRowVersion, DbV));
        T.Get('N1');
        Observer.Observe('init insert get', Rel(T.SystemRowVersion, DbV));
        U := T;
        U.Init();
        U.Id := 'N2';
        U.Insert();
        U.Get('N2');
        Observer.Observe('assign init insert get', Rel(U.SystemRowVersion, DbV));
        Clear(T);
        Observer.Observe('clear', Rel(T.SystemRowVersion, DbV));
        T := Db;
        T.Reset();
        Observer.Observe('reset', Rel(T.SystemRowVersion, DbV));
        S.DeleteAll();
        S.Init();
        S.Id := 'S1';
        S.Insert();
        S.Get('S1');
        SV := S.SystemRowVersion;
        TS := S;
        TS.Init();
        Observer.Observe('stamp table init: stamp', Rel(TS.Stamp, SV));
        Observer.Observe('stamp table init: rowversion', Rel(TS.SystemRowVersion, SV));
        TS.Id := 'S2';
        TS.Insert();
        TS.Get('S2');
        Observer.Observe('stamp table init insert get', Rel(TS.Stamp, SV) + ' / ' + Rel(TS.SystemRowVersion, SV));
        Observer.Expect('init after assign', 'db key D1');
        Observer.Expect('init insert', 'db');
        Observer.Expect('init insert get', 'db');
        Observer.Expect('assign init insert get', 'db');
        Observer.Expect('clear', 'zero');
        Observer.Expect('reset', 'db');
        Observer.Expect('stamp table init: stamp', 'db');
        Observer.Expect('stamp table init: rowversion', 'db');
        Observer.Expect('stamp table init insert get', 'db / db');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_DbToTemp_NoShare()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        U.Copy(Db);
        Observer.Observe('copy', Rel(U.SystemRowVersion, DbV));
        Observer.Observe('is temporary', Format(U.IsTemporary()));
        Observer.Observe('count', Format(U.Count()));
        Observer.Expect('copy', 'db');
        Observer.Expect('is temporary', 'Yes');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_FromDb()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        U.Init();
        U.TransferFields(Db);
        Observer.Observe('transferred', Rel(U.SystemRowVersion, DbV));
        U.Insert();
        Observer.Observe('inserted', Rel(U.SystemRowVersion, DbV));
        U.Get('D1');
        Observer.Observe('get', Rel(U.SystemRowVersion, DbV));
        U.Init();
        U.Id := 'U2';
        U.TransferFields(Db, false);
        Observer.Observe('transferred no key', Rel(U.SystemRowVersion, DbV) + ' ' + U.Id);
        Observer.Expect('transferred', 'db');
        Observer.Expect('inserted', 'db');
        Observer.Expect('get', 'db');
        Observer.Expect('transferred no key', 'db U2');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_FromTemp()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T.Init();
        T.Id := 'T1';
        T.Insert();
        U.Init();
        U.TransferFields(T);
        Observer.Observe('from fresh', Rel(U.SystemRowVersion, DbV));
        U.Insert();
        Observer.Observe('from fresh inserted', Rel(U.SystemRowVersion, DbV));
        T := Db;
        T.Insert();
        U.Init();
        U.TransferFields(T);
        Observer.Observe('from db copy', Rel(U.SystemRowVersion, DbV));
        U.Insert();
        U.Get('D1');
        Observer.Observe('from db copy get', Rel(U.SystemRowVersion, DbV));
        Observer.Expect('from fresh', 'zero');
        Observer.Expect('from fresh inserted', 'zero');
        Observer.Expect('from db copy', 'db');
        Observer.Expect('from db copy get', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure TransferFields_FromOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Other: Record "TRV Other Row";
        TempOther: Record "TRV Other Row" temporary;
        U: Record "TRV Row" temporary;
        OtherV: BigInteger;
    begin
        Other.DeleteAll();
        Other.Init();
        Other.Id := 'O1';
        Other.Insert();
        Other.Get('O1');
        OtherV := Other.SystemRowVersion;
        U.Init();
        U.TransferFields(Other);
        Observer.Observe('from other db', Rel(U.SystemRowVersion, OtherV));
        U.Insert();
        U.Get('O1');
        Observer.Observe('from other db get', Rel(U.SystemRowVersion, OtherV));
        TempOther := Other;
        TempOther.Insert();
        U.Init();
        U.TransferFields(TempOther);
        Observer.Observe('from other temp holding db version', Rel(U.SystemRowVersion, OtherV));
        Observer.Expect('from other db', 'zero');
        Observer.Expect('from other db get', 'zero');
        Observer.Expect('from other temp holding db version', 'zero');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetTableSetTable()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        U: Record "TRV Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T.Init();
        T.Id := 'T1';
        T.Insert();
        RecRef.GetTable(T);
        RecRef.SetTable(U);
        Observer.Observe('settable from fresh temp', Rel(U.SystemRowVersion, DbV));
        Observer.Observe('settable from fresh temp, U temporary', Format(U.IsTemporary()));
        RecRef.Close();
        RecRef.GetTable(Db);
        RecRef.SetTable(U);
        Observer.Observe('settable from db', Rel(U.SystemRowVersion, DbV));
        RecRef.Close();
        T := Db;
        T.Insert();
        RecRef.GetTable(T);
        RecRef.SetTable(U);
        Observer.Observe('settable from temp holding db version', Rel(U.SystemRowVersion, DbV));
        Observer.Expect('settable from fresh temp', 'zero');
        Observer.Expect('settable from fresh temp, U temporary', 'Yes');
        Observer.Expect('settable from db', 'db');
        Observer.Expect('settable from temp holding db version', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_BoundToField()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T.Init();
        T.Id := 'T1';
        T.Insert();
        Observer.Observe('var fresh', Rel(ReadVar(T.SystemRowVersion), DbV));
        Observer.Observe('value fresh', Rel(ReadValue(T.SystemRowVersion), DbV));
        T := Db;
        T.Insert();
        Observer.Observe('var db copy', Rel(ReadVar(T.SystemRowVersion), DbV));
        Observer.Observe('value db copy', Rel(ReadValue(T.SystemRowVersion), DbV));
        Observer.Observe('var db', Rel(ReadVar(Db.SystemRowVersion), DbV));
        Observer.Expect('var fresh', 'zero');
        Observer.Expect('value fresh', 'zero');
        Observer.Expect('var db copy', 'db');
        Observer.Expect('value db copy', 'db');
        Observer.Expect('var db', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure Assign_TempToDb()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        D2: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T.Init();
        T.Id := 'T1';
        T.Insert();
        D2 := T;
        Observer.Observe('db var from fresh temp', Rel(D2.SystemRowVersion, DbV));
        D2.Insert();
        Observer.Observe('db var from fresh temp inserted', Rel(D2.SystemRowVersion, DbV));
        T := Db;
        T.Insert();
        T.Note := 'changed';
        T.Modify();
        Clear(D2);
        D2 := T;
        Observer.Observe('db var from temp holding db version', Rel(D2.SystemRowVersion, DbV));
        Observer.Expect('db var from fresh temp', 'zero');
        Observer.Expect('db var from fresh temp inserted', 'above db');
        Observer.Expect('db var from temp holding db version', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure Stamp_Copies()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Stamp Row";
        T: Record "TRV Stamp Row" temporary;
        U: Record "TRV Stamp Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        Db.Get('D1');
        DbV := Db.SystemRowVersion;
        Observer.Observe('db stamp', Rel(Db.Stamp, DbV));
        T.Init();
        T.Id := 'T1';
        T.Insert();
        U := T;
        Observer.Observe('assign fresh: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('assign fresh: rowversion', Rel(U.SystemRowVersion, DbV));
        T := Db;
        T.Insert();
        U := T;
        Observer.Observe('assign db copy: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('assign db copy: rowversion', Rel(U.SystemRowVersion, DbV));
        Clear(U);
        U.Copy(T);
        Observer.Observe('copy: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('copy: rowversion', Rel(U.SystemRowVersion, DbV));
        Clear(U);
        U.Copy(T, true);
        U.Get('D1');
        Observer.Observe('shared get: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('shared get: rowversion', Rel(U.SystemRowVersion, DbV));
        U.Get('T1');
        Observer.Observe('shared get fresh: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('shared get fresh: rowversion', Rel(U.SystemRowVersion, DbV));
        Clear(U);
        U.Init();
        U.TransferFields(T);
        Observer.Observe('transferfields from temp: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('transferfields from temp: rowversion', Rel(U.SystemRowVersion, DbV));
        Clear(U);
        RecRef.GetTable(T);
        RecRef.SetTable(U);
        Observer.Observe('settable: stamp', Rel(U.Stamp, DbV));
        Observer.Observe('settable: rowversion', Rel(U.SystemRowVersion, DbV));
        Observer.Observe('var param stamp', Rel(ReadVar(T.Stamp), DbV));
        Observer.Observe('var param rowversion', Rel(ReadVar(T.SystemRowVersion), DbV));
        Observer.Expect('db stamp', 'db');
        Observer.Expect('assign fresh: stamp', 'zero');
        Observer.Expect('assign fresh: rowversion', 'zero');
        Observer.Expect('assign db copy: stamp', 'db');
        Observer.Expect('assign db copy: rowversion', 'db');
        Observer.Expect('copy: stamp', 'db');
        Observer.Expect('copy: rowversion', 'db');
        Observer.Expect('shared get: stamp', 'db');
        Observer.Expect('shared get: rowversion', 'db');
        Observer.Expect('shared get fresh: stamp', 'zero');
        Observer.Expect('shared get fresh: rowversion', 'zero');
        Observer.Expect('transferfields from temp: stamp', 'db');
        Observer.Expect('transferfields from temp: rowversion', 'db');
        Observer.Expect('settable: stamp', 'db');
        Observer.Expect('settable: rowversion', 'db');
        Observer.Expect('var param stamp', 'db');
        Observer.Expect('var param rowversion', 'db');
        Observer.Verify();
    end;
}

codeunit 76925 "TRV Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rel(V: BigInteger; DbV: BigInteger): Text
    begin
        if V = 0 then
            exit('zero');
        if V = DbV then
            exit('db');
        if V > DbV then
            exit('above db');
        if V > 0 then
            exit('positive below db');
        exit('negative');
    end;

    local procedure MakeDb(var Db: Record "TRV Row"): BigInteger
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Note := 'db';
        Db.Insert();
        Db.Get('D1');
        exit(Db.SystemRowVersion);
    end;

    local procedure Fresh(var T: Record "TRV Row" temporary; NewId: Code[20])
    begin
        T.Init();
        T.Id := NewId;
    end;

    [Test]
    procedure Insert_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Fresh(T, 'A');
        T.Insert(true);
        Observer.Observe('fresh insert(true)', Rel(T.SystemRowVersion, DbV));
        Fresh(T, 'B');
        T.Insert(false);
        Observer.Observe('fresh insert(false)', Rel(T.SystemRowVersion, DbV));
        Fresh(T, 'C');
        if T.Insert() then;
        Observer.Observe('fresh boolean insert', Rel(T.SystemRowVersion, DbV));
        T.DeleteAll();
        T := Db;
        T.Insert(true);
        Observer.Observe('db copy insert(true)', Rel(T.SystemRowVersion, DbV));
        T.Get('D1');
        Observer.Observe('db copy insert(true) get', Rel(T.SystemRowVersion, DbV));
        T.DeleteAll();
        T := Db;
        T.Insert(false);
        Observer.Observe('db copy insert(false)', Rel(T.SystemRowVersion, DbV));
        T.DeleteAll();
        T := Db;
        if T.Insert() then;
        Observer.Observe('db copy boolean insert', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('fresh insert(true)', 'zero');
        Observer.Expect('fresh insert(false)', 'zero');
        Observer.Expect('fresh boolean insert', 'zero');
        Observer.Expect('db copy insert(true)', 'db');
        Observer.Expect('db copy insert(true) get', 'db');
        Observer.Expect('db copy insert(false)', 'db');
        Observer.Expect('db copy boolean insert', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Fresh(T, 'A');
        T.Insert();
        T.Note := 'm1';
        T.Modify(true);
        Observer.Observe('fresh modify(true)', Rel(T.SystemRowVersion, DbV));
        T.Note := 'm2';
        T.Modify(false);
        Observer.Observe('fresh modify(false)', Rel(T.SystemRowVersion, DbV));
        T.Validate(Note, 'v');
        T.Modify();
        Observer.Observe('fresh validate modify', Rel(T.SystemRowVersion, DbV) + ' ' + T.Other);
        T := Db;
        T.Insert();
        T.Note := 'm1';
        T.Modify(true);
        Observer.Observe('db copy modify(true)', Rel(T.SystemRowVersion, DbV));
        T.Get('D1');
        Observer.Observe('db copy modify(true) get', Rel(T.SystemRowVersion, DbV));
        T.Note := 'm2';
        T.Modify(false);
        Observer.Observe('db copy modify(false)', Rel(T.SystemRowVersion, DbV));
        T.Validate(Note, 'v');
        T.Modify();
        T.Get('D1');
        Observer.Observe('db copy validate modify get', Rel(T.SystemRowVersion, DbV) + ' ' + T.Other);
        if T.Modify() then;
        Observer.Observe('db copy boolean modify', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('fresh modify(true)', 'zero');
        Observer.Expect('fresh modify(false)', 'zero');
        Observer.Expect('fresh validate modify', 'zero validated');
        Observer.Expect('db copy modify(true)', 'db');
        Observer.Expect('db copy modify(true) get', 'db');
        Observer.Expect('db copy modify(false)', 'db');
        Observer.Expect('db copy validate modify get', 'db validated');
        Observer.Expect('db copy boolean modify', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Fresh(T, 'A');
        T.Insert();
        T.Rename('A2');
        Observer.Observe('fresh rename', Rel(T.SystemRowVersion, DbV));
        T := Db;
        T.Insert();
        T.Rename('D2');
        Observer.Observe('db copy rename', Rel(T.SystemRowVersion, DbV));
        T.Get('D2');
        Observer.Observe('db copy rename get', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('fresh rename', 'zero');
        Observer.Expect('db copy rename', 'db');
        Observer.Expect('db copy rename get', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_Forms()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Fresh(T, 'A');
        T.Insert();
        T := Db;
        T.Insert();
        T.ModifyAll(Note, 'all');
        T.Get('A');
        Observer.Observe('modifyall fresh row', Rel(T.SystemRowVersion, DbV) + ' ' + T.Note);
        T.Get('D1');
        Observer.Observe('modifyall db copy row', Rel(T.SystemRowVersion, DbV) + ' ' + T.Note);
        T.ModifyAll(Note, 'all2', true);
        T.Get('A');
        Observer.Observe('modifyall(true) fresh row', Rel(T.SystemRowVersion, DbV) + ' ' + T.Note);
        T.Get('D1');
        Observer.Observe('modifyall(true) db copy row', Rel(T.SystemRowVersion, DbV) + ' ' + T.Note);
        Observer.Expect('modifyall fresh row', 'zero all');
        Observer.Expect('modifyall db copy row', 'db all');
        Observer.Expect('modifyall(true) fresh row', 'zero all2');
        Observer.Expect('modifyall(true) db copy row', 'db all2');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_ThenInsert()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Fresh(T, 'A');
        T.Insert();
        T.DeleteAll();
        T.Insert();
        Observer.Observe('fresh deleteall insert', Rel(T.SystemRowVersion, DbV));
        T.DeleteAll();
        T := Db;
        T.Insert();
        T.DeleteAll();
        Observer.Observe('db copy after deleteall', Rel(T.SystemRowVersion, DbV));
        T.Insert();
        Observer.Observe('db copy deleteall insert', Rel(T.SystemRowVersion, DbV));
        T.Get('D1');
        Observer.Observe('db copy deleteall insert get', Rel(T.SystemRowVersion, DbV));
        T.Delete();
        T.Insert();
        Observer.Observe('db copy delete insert', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('fresh deleteall insert', 'zero');
        Observer.Expect('db copy after deleteall', 'db');
        Observer.Expect('db copy deleteall insert', 'db');
        Observer.Expect('db copy deleteall insert get', 'db');
        Observer.Expect('db copy delete insert', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure SecondInsert_NewKey()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        Fresh(T, 'A');
        T.Insert();
        T.Id := 'B';
        Observer.Observe('fresh before second insert', Rel(T.SystemRowVersion, DbV));
        T.Insert();
        Observer.Observe('fresh second insert', Rel(T.SystemRowVersion, DbV));
        T := Db;
        T.Insert();
        T.Id := 'D2';
        Observer.Observe('db copy before second insert', Rel(T.SystemRowVersion, DbV));
        T.Insert();
        Observer.Observe('db copy second insert', Rel(T.SystemRowVersion, DbV));
        T.Get('D2');
        Observer.Observe('db copy second insert get', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('fresh before second insert', 'zero');
        Observer.Expect('fresh second insert', 'zero');
        Observer.Expect('db copy before second insert', 'db');
        Observer.Expect('db copy second insert', 'db');
        Observer.Expect('db copy second insert get', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_Writes()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        DbV := MakeDb(Db);
        T := Db;
        T.Insert();
        RecRef.GetTable(T);
        Observer.Observe('recordref of db copy, field', Rel(RecRef.Field(T.FieldNo(SystemRowVersion)).Value, DbV));
        RecRef.Field(2).Value := 'rr';
        RecRef.Modify();
        Observer.Observe('recordref modify, field', Rel(RecRef.Field(T.FieldNo(SystemRowVersion)).Value, DbV));
        T.Get('D1');
        Observer.Observe('recordref modify, record get', Rel(T.SystemRowVersion, DbV) + ' ' + T.Note);
        RecRef.Field(1).Value := 'R2';
        RecRef.Insert();
        Observer.Observe('recordref insert, field', Rel(RecRef.Field(T.FieldNo(SystemRowVersion)).Value, DbV));
        RecRef.Close();
        RecRef.Open(Database::"TRV Row", true);
        RecRef.Field(1).Value := 'R3';
        RecRef.Insert();
        Observer.Observe('recordref open temp insert, field', Rel(RecRef.Field(T.FieldNo(SystemRowVersion)).Value, DbV));
        Observer.Expect('recordref of db copy, field', 'db');
        Observer.Expect('recordref modify, field', 'db');
        Observer.Expect('recordref modify, record get', 'db rr');
        Observer.Expect('recordref insert, field', 'db');
        Observer.Expect('recordref open temp insert, field', 'zero');
        Observer.Verify();
    end;

    [Test]
    procedure Stamp_Writes()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Stamp Row";
        T: Record "TRV Stamp Row" temporary;
        DbV: BigInteger;
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        Db.Get('D1');
        DbV := Db.SystemRowVersion;
        T := Db;
        T.Insert(true);
        Observer.Observe('insert(true)', Rel(T.Stamp, DbV) + ' / ' + Rel(T.SystemRowVersion, DbV));
        T.Note := 'a';
        T.Modify(true);
        Observer.Observe('modify(true)', Rel(T.Stamp, DbV) + ' / ' + Rel(T.SystemRowVersion, DbV));
        T.Rename('D2');
        Observer.Observe('rename', Rel(T.Stamp, DbV) + ' / ' + Rel(T.SystemRowVersion, DbV));
        T.ModifyAll(Note, 'b');
        T.Get('D2');
        Observer.Observe('modifyall get', Rel(T.Stamp, DbV) + ' / ' + Rel(T.SystemRowVersion, DbV));
        T.DeleteAll();
        T.Insert();
        Observer.Observe('deleteall insert', Rel(T.Stamp, DbV) + ' / ' + Rel(T.SystemRowVersion, DbV));
        T.Id := 'D3';
        T.Insert();
        Observer.Observe('second insert', Rel(T.Stamp, DbV) + ' / ' + Rel(T.SystemRowVersion, DbV));
        Observer.Expect('insert(true)', 'db / db');
        Observer.Expect('modify(true)', 'db / db');
        Observer.Expect('rename', 'db / db');
        Observer.Expect('modifyall get', 'db / db');
        Observer.Expect('deleteall insert', 'db / db');
        Observer.Expect('second insert', 'db / db');
        Observer.Verify();
    end;
}

codeunit 76926 "TRV Reader Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rel(V: BigInteger; DbV: BigInteger): Text
    begin
        if V = 0 then
            exit('zero');
        if V = DbV then
            exit('db');
        if V > DbV then
            exit('above db');
        if V > 0 then
            exit('positive below db');
        exit('negative');
    end;

    // Fills T with a fresh row A and a copy of the database row D1; returns D1's SystemRowVersion.
    local procedure Fill(var T: Record "TRV Row" temporary): BigInteger
    var
        Db: Record "TRV Row";
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Note := 'db';
        Db.Insert();
        Db.Get('D1');
        T.Init();
        T.Id := 'A';
        T.Insert();
        T := Db;
        T.Insert();
        exit(Db.SystemRowVersion);
    end;

    [Test]
    procedure TestField_Fresh()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
    begin
        Fill(T);
        T.Get('A');
        asserterror T.TestField(SystemRowVersion);
        Observer.ObserveError('testfield fresh');
        Observer.Expect('testfield fresh|text', 'timestamp must have a value in TRV Row: Id=A. It cannot be zero or empty.');
        Observer.Expect('testfield fresh|code', 'TestField');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_DbCopy()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
    begin
        Fill(T);
        T.Get('D1');
        T.TestField(SystemRowVersion);
        Observer.Observe('testfield db copy', 'no error');
        Observer.Expect('testfield db copy', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure FieldError_Both()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
    begin
        Fill(T);
        T.Get('A');
        asserterror T.FieldError(SystemRowVersion);
        Observer.ObserveError('fielderror fresh');
        Observer.Expect('fielderror fresh|text', 'timestamp must not be 0 in TRV Row Id=''A''.');
        Observer.Expect('fielderror fresh|code', 'NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure FormatFieldRef()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        RecRef.GetTable(T);
        Observer.Observe('format fieldref fresh', Format(RecRef.Field(T.FieldNo(SystemRowVersion))));
        Observer.Observe('format fieldref value fresh', Format(RecRef.Field(T.FieldNo(SystemRowVersion)).Value));
        RecRef.Get(RecRef.RecordId);
        Observer.Observe('field 0 fresh', Format(RecRef.Field(0).Value));
        T.Get('D1');
        RecRef.GetTable(T);
        Observer.Observe('format fieldref db copy = db', Format(Format(RecRef.Field(T.FieldNo(SystemRowVersion))) = Format(DbV)));
        Observer.Observe('format fieldref db copy zero', Format(Format(RecRef.Field(T.FieldNo(SystemRowVersion))) = '0'));
        RecRef.Close();
        RecRef.Open(Database::"TRV Row", true);
        RecRef.Field(1).Value := 'R1';
        RecRef.Insert();
        Observer.Observe('format fieldref recordref temp insert', Format(RecRef.Field(T.FieldNo(SystemRowVersion))));
        Observer.Expect('format fieldref fresh', '0');
        Observer.Expect('format fieldref value fresh', '0');
        Observer.Expect('field 0 fresh', '0');
        Observer.Expect('format fieldref db copy = db', 'Yes');
        Observer.Expect('format fieldref db copy zero', 'No');
        Observer.Expect('format fieldref recordref temp insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Find()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.SetFilter(SystemRowVersion, '>%1', 0);
        Observer.Observe('filter >0 count', Format(T.Count()));
        if T.FindFirst() then
            Observer.Observe('filter >0 first', T.Id)
        else
            Observer.Observe('filter >0 first', 'none');
        T.SetRange(SystemRowVersion, 0);
        Observer.Observe('filter =0 count', Format(T.Count()));
        if T.FindFirst() then
            Observer.Observe('filter =0 first', T.Id)
        else
            Observer.Observe('filter =0 first', 'none');
        T.SetRange(SystemRowVersion, DbV);
        Observer.Observe('filter =db count', Format(T.Count()));
        Observer.Observe('filter =db isempty', Format(T.IsEmpty()));
        Observer.Expect('filter >0 count', '1');
        Observer.Expect('filter >0 first', 'D1');
        Observer.Expect('filter =0 count', '1');
        Observer.Expect('filter =0 first', 'A');
        Observer.Expect('filter =db count', '1');
        Observer.Expect('filter =db isempty', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CalcSums_RowVersion()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        asserterror T.CalcSums(SystemRowVersion);
        Observer.ObserveError('calcsums both rows');
        T.SetRange(Id, 'A');
        asserterror T.CalcSums(SystemRowVersion);
        Observer.ObserveError('calcsums fresh row');
        T.Get('D1');
        Observer.Observe('row after calcsums', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('calcsums both rows|text', 'Cannot calculate a sum of the values in the timestamp field in the TRV Row table because one or more values are not normal numeric fields.');
        Observer.Expect('calcsums both rows|code', 'DB:Ok');
        Observer.Expect('calcsums fresh row|text', 'Cannot calculate a sum of the values in the timestamp field in the TRV Row table because one or more values are not normal numeric fields.');
        Observer.Expect('calcsums fresh row|code', 'DB:Ok');
        Observer.Expect('row after calcsums', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
    begin
        Fill(T);
        T.SetFilter(SystemRowVersion, '>%1', 0);
        T.DeleteAll();
        T.Reset();
        Observer.Observe('left after deleteall >0', Format(T.Count()));
        if T.FindFirst() then
            Observer.Observe('left first', T.Id);
        Observer.Expect('left after deleteall >0', '1');
        Observer.Expect('left first', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_Filtered()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
    begin
        Fill(T);
        T.SetRange(SystemRowVersion, 0);
        T.ModifyAll(Note, 'zero');
        T.Reset();
        T.Get('A');
        Observer.Observe('fresh row note', T.Note);
        T.Get('D1');
        Observer.Observe('db copy row note', T.Note);
        Observer.Expect('fresh row note', 'zero');
        Observer.Expect('db copy row note', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure SetCurrentKey_Order()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        Order: Text;
    begin
        Fill(T);
        T.Init();
        T.Id := '0';
        T.Insert();
        T.SetCurrentKey(SystemRowVersion);
        if T.FindSet() then
            repeat
                Order += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('ascending', Order);
        T.Ascending(false);
        Order := '';
        if T.FindSet() then
            repeat
                Order += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('descending', Order);
        Observer.Expect('ascending', 'A 0 D1 ');
        Observer.Expect('descending', 'D1 0 A ');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Control()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        P: TestPage "TRV Temp List";
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        Db.Get('D1');
        P.OpenView();
        P.First();
        Observer.Observe('first row', P.Id.Value);
        Observer.Observe('first row control', P.RowVersion.Value);
        P.Next();
        Observer.Observe('second row', P.Id.Value);
        Observer.Observe('second row control = format db', Format(P.RowVersion.Value = Format(Db.SystemRowVersion)));
        Observer.Observe('second row control zero', Format(P.RowVersion.Value = '0'));
        P.Close();
        Observer.Expect('first row', 'A');
        Observer.Expect('first row control', '0');
        Observer.Expect('second row', 'D1');
        Observer.Expect('second row control = format db', 'Yes');
        Observer.Expect('second row control zero', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Filter()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        P: TestPage "TRV Temp List";
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        P.OpenView();
        P.Filter.SetFilter(SystemRowVersion, '>0');
        if P.First() then
            Observer.Observe('filter >0 first', P.Id.Value)
        else
            Observer.Observe('filter >0 first', 'none');
        Observer.Observe('filter >0 next', Format(P.Next()));
        P.Filter.SetFilter(SystemRowVersion, '0');
        if P.First() then
            Observer.Observe('filter 0 first', P.Id.Value)
        else
            Observer.Observe('filter 0 first', 'none');
        Observer.Observe('filter 0 next', Format(P.Next()));
        P.Close();
        Observer.Expect('filter >0 first', 'D1');
        Observer.Expect('filter >0 next', 'No');
        Observer.Expect('filter 0 first', 'A');
        Observer.Expect('filter 0 next', 'No');
        Observer.Verify();
    end;
}

codeunit 76927 "TRV Shown Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Fills T with a fresh row A and a copy of the database row D1; returns D1's SystemRowVersion.
    local procedure Fill(var T: Record "TRV Row" temporary): BigInteger
    var
        Db: Record "TRV Row";
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Note := 'db';
        Db.Insert();
        Db.Get('D1');
        T.Init();
        T.Id := 'A';
        T.Insert();
        T := Db;
        T.Insert();
        exit(Db.SystemRowVersion);
    end;

    // The last error with the database row's version written as <db>, then its code; 'no error' when Ok.
    local procedure Outcome(Ok: Boolean; DbV: BigInteger): Text
    var
        Txt: Text;
    begin
        if Ok then
            exit('no error');
        Txt := GetLastErrorText();
        Txt := Txt.Replace(Format(DbV), '<db>');
        Txt := Txt.Replace(Format(DbV, 0, 9), '<db>');
        Txt := Txt + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(Txt);
    end;

    [TryFunction]
    local procedure TryTestField(var T: Record "TRV Row" temporary)
    begin
        T.TestField(SystemRowVersion);
    end;

    [TryFunction]
    local procedure TryTestFieldValue(var T: Record "TRV Row" temporary; V: BigInteger)
    begin
        T.TestField(SystemRowVersion, V);
    end;

    [TryFunction]
    local procedure TryTestFieldInfo(var T: Record "TRV Row" temporary; Msg: Text)
    var
        Info: ErrorInfo;
    begin
        Info := ErrorInfo.Create();
        if Msg <> '' then
            Info.Message := Msg;
        T.TestField(SystemRowVersion, Info);
    end;

    [TryFunction]
    local procedure TryTestFieldValueInfo(var T: Record "TRV Row" temporary; V: BigInteger; Msg: Text)
    var
        Info: ErrorInfo;
    begin
        Info := ErrorInfo.Create();
        if Msg <> '' then
            Info.Message := Msg;
        T.TestField(SystemRowVersion, V, Info);
    end;

    [TryFunction]
    local procedure TryFieldError(var T: Record "TRV Row" temporary)
    begin
        T.FieldError(SystemRowVersion);
    end;

    [TryFunction]
    local procedure TryFieldErrorText(var T: Record "TRV Row" temporary; Msg: Text)
    begin
        T.FieldError(SystemRowVersion, Msg);
    end;

    [TryFunction]
    local procedure TryFieldErrorInfo(var T: Record "TRV Row" temporary; Msg: Text)
    var
        Info: ErrorInfo;
    begin
        Info := ErrorInfo.Create();
        if Msg <> '' then
            Info.Message := Msg;
        T.FieldError(SystemRowVersion, Info);
    end;

    [TryFunction]
    local procedure TryRefTestField(FRef: FieldRef)
    begin
        FRef.TestField();
    end;

    [TryFunction]
    local procedure TryRefTestFieldValue(FRef: FieldRef; V: BigInteger)
    begin
        FRef.TestField(V);
    end;

    [TryFunction]
    local procedure TryRefFieldError(FRef: FieldRef)
    begin
        FRef.FieldError();
    end;

    [TryFunction]
    local procedure TryRefFieldErrorText(FRef: FieldRef; Msg: Text)
    begin
        FRef.FieldError(Msg);
    end;

    [TryFunction]
    local procedure TryRefCalcSum(FRef: FieldRef)
    begin
        FRef.CalcSum();
    end;

    [TryFunction]
    local procedure TryDbTestField(var D: Record "TRV Row")
    begin
        D.TestField(SystemRowVersion);
    end;

    [TryFunction]
    local procedure TryDbFieldError(var D: Record "TRV Row")
    begin
        D.FieldError(SystemRowVersion);
    end;

    [Test]
    procedure TestField_WithValue()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        Observer.Observe('fresh value 0', Outcome(TryTestFieldValue(T, 0), DbV));
        Observer.Observe('fresh value db', Outcome(TryTestFieldValue(T, DbV), DbV));
        T.Get('D1');
        Observer.Observe('db copy value 0', Outcome(TryTestFieldValue(T, 0), DbV));
        Observer.Observe('db copy value db', Outcome(TryTestFieldValue(T, DbV), DbV));
        Observer.Expect('fresh value 0', 'no error');
        Observer.Expect('fresh value db', 'timestamp must be equal to ''<db>''  in TRV Row: Id=A. Current value is ''0''. | TestField');
        Observer.Expect('db copy value 0', 'timestamp must be equal to ''0''  in TRV Row: Id=D1. Current value is ''<db>''. | TestField');
        Observer.Expect('db copy value db', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure TestField_ErrorInfo()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        Observer.Observe('fresh info empty', Outcome(TryTestFieldInfo(T, ''), DbV));
        Observer.Observe('fresh info message', Outcome(TryTestFieldInfo(T, 'own message'), DbV));
        Observer.Observe('fresh value 0 info empty', Outcome(TryTestFieldValueInfo(T, 0, ''), DbV));
        Observer.Observe('fresh value db info empty', Outcome(TryTestFieldValueInfo(T, DbV, ''), DbV));
        Observer.Observe('fresh value db info message', Outcome(TryTestFieldValueInfo(T, DbV, 'own message'), DbV));
        T.Get('D1');
        Observer.Observe('db copy info empty', Outcome(TryTestFieldInfo(T, ''), DbV));
        Observer.Observe('db copy value 0 info empty', Outcome(TryTestFieldValueInfo(T, 0, ''), DbV));
        Observer.Observe('db copy value db info empty', Outcome(TryTestFieldValueInfo(T, DbV, ''), DbV));
        Observer.Expect('fresh info empty', 'timestamp must have a value in TRV Row: Id=A. It cannot be zero or empty. | TestField');
        Observer.Expect('fresh info message', 'timestamp must have a value in TRV Row: Id=A. It cannot be zero or empty. | TestField');
        Observer.Expect('fresh value 0 info empty', 'no error');
        Observer.Expect('fresh value db info empty', 'timestamp must be equal to ''<db>''  in TRV Row: Id=A. Current value is ''0''. | TestField');
        Observer.Expect('fresh value db info message', 'timestamp must be equal to ''<db>''  in TRV Row: Id=A. Current value is ''0''. | TestField');
        Observer.Expect('db copy info empty', 'no error');
        Observer.Expect('db copy value 0 info empty', 'timestamp must be equal to ''0''  in TRV Row: Id=D1. Current value is ''<db>''. | TestField');
        Observer.Expect('db copy value db info empty', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure FieldError_DbCopy()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('D1');
        Observer.Observe('db copy', Outcome(TryFieldError(T), DbV));
        Observer.Observe('db copy text', Outcome(TryFieldErrorText(T, 'is wrong'), DbV));
        Observer.Observe('db copy empty text', Outcome(TryFieldErrorText(T, ''), DbV));
        T.Get('A');
        Observer.Observe('fresh text', Outcome(TryFieldErrorText(T, 'is wrong'), DbV));
        Observer.Observe('fresh empty text', Outcome(TryFieldErrorText(T, ''), DbV));
        Observer.Expect('db copy', 'timestamp must not be <db> in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('db copy text', 'timestamp is wrong in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('db copy empty text', 'timestamp must not be <db> in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('fresh text', 'timestamp is wrong in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('fresh empty text', 'timestamp must not be 0 in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure FieldError_ErrorInfo()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        Observer.Observe('fresh info empty', Outcome(TryFieldErrorInfo(T, ''), DbV));
        Observer.Observe('fresh info message', Outcome(TryFieldErrorInfo(T, 'own message'), DbV));
        T.Get('D1');
        Observer.Observe('db copy info empty', Outcome(TryFieldErrorInfo(T, ''), DbV));
        Observer.Observe('db copy info message', Outcome(TryFieldErrorInfo(T, 'own message'), DbV));
        Observer.Expect('fresh info empty', 'timestamp must not be 0 in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('fresh info message', 'timestamp own message in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('db copy info empty', 'timestamp must not be <db> in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('db copy info message', 'timestamp own message in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_TestField()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        RecRef.GetTable(T);
        Observer.Observe('fresh', Outcome(TryRefTestField(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        Observer.Observe('fresh value 0', Outcome(TryRefTestFieldValue(RecRef.Field(T.FieldNo(SystemRowVersion)), 0), DbV));
        Observer.Observe('fresh value db', Outcome(TryRefTestFieldValue(RecRef.Field(T.FieldNo(SystemRowVersion)), DbV), DbV));
        T.Get('D1');
        RecRef.GetTable(T);
        Observer.Observe('db copy', Outcome(TryRefTestField(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        Observer.Observe('db copy value 0', Outcome(TryRefTestFieldValue(RecRef.Field(T.FieldNo(SystemRowVersion)), 0), DbV));
        Observer.Observe('db copy value db', Outcome(TryRefTestFieldValue(RecRef.Field(T.FieldNo(SystemRowVersion)), DbV), DbV));
        RecRef.Get(RecRef.RecordId);
        Observer.Observe('db copy after recordref get', Outcome(TryRefTestField(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        Observer.Expect('fresh', 'timestamp must have a value in TRV Row: Id=A. It cannot be zero or empty. | TestField');
        Observer.Expect('fresh value 0', 'no error');
        Observer.Expect('fresh value db', 'timestamp must be equal to ''<db>''  in TRV Row: Id=A. Current value is ''0''. | TestField');
        Observer.Expect('db copy', 'no error');
        Observer.Expect('db copy value 0', 'timestamp must be equal to ''0''  in TRV Row: Id=D1. Current value is ''<db>''. | TestField');
        Observer.Expect('db copy value db', 'no error');
        Observer.Expect('db copy after recordref get', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_FieldError()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        RecRef.GetTable(T);
        Observer.Observe('fresh', Outcome(TryRefFieldError(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        Observer.Observe('fresh text', Outcome(TryRefFieldErrorText(RecRef.Field(T.FieldNo(SystemRowVersion)), 'is wrong'), DbV));
        T.Get('D1');
        RecRef.GetTable(T);
        Observer.Observe('db copy', Outcome(TryRefFieldError(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        Observer.Observe('db copy text', Outcome(TryRefFieldErrorText(RecRef.Field(T.FieldNo(SystemRowVersion)), 'is wrong'), DbV));
        Observer.Expect('fresh', 'timestamp must not be 0 in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('fresh text', 'timestamp is wrong in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('db copy', 'timestamp must not be <db> in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('db copy text', 'timestamp is wrong in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure DbRecord_TestField_FromTemp()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        D2: Record "TRV Row";
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        T.Get('A');
        D2 := T;
        Observer.Observe('from fresh testfield', Outcome(TryDbTestField(D2), DbV));
        Observer.Observe('from fresh fielderror', Outcome(TryDbFieldError(D2), DbV));
        T.Get('D1');
        D2 := T;
        Observer.Observe('from db copy testfield', Outcome(TryDbTestField(D2), DbV));
        Observer.Observe('from db copy fielderror', Outcome(TryDbFieldError(D2), DbV));
        Observer.Expect('from fresh testfield', 'timestamp must have a value in TRV Row: Id=A. It cannot be zero or empty. | TestField');
        Observer.Expect('from fresh fielderror', 'timestamp must not be 0 in TRV Row Id=''A''. | NCLCSRTS:TableErrorStr');
        Observer.Expect('from db copy testfield', 'no error');
        Observer.Expect('from db copy fielderror', 'timestamp must not be <db> in TRV Row Id=''D1''. | NCLCSRTS:TableErrorStr');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_FindSetNext()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        Ids: Text;
    begin
        Fill(T);
        T.Init();
        T.Id := 'B';
        T.Insert();
        T.SetRange(SystemRowVersion, 0);
        if T.FindSet() then
            repeat
                Ids += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('=0 findset next', Ids);
        Ids := '';
        T.SetFilter(SystemRowVersion, '>%1', 0);
        if T.FindSet() then
            repeat
                Ids += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('>0 findset next', Ids);
        Ids := '';
        T.SetFilter(SystemRowVersion, '<>%1', 0);
        if T.Find('-') then
            repeat
                Ids += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('<>0 find- next', Ids);
        Ids := '';
        T.SetRange(SystemRowVersion, 0);
        if T.Find('+') then
            repeat
                Ids += T.Id + ' ';
            until T.Next(-1) = 0;
        Observer.Observe('=0 find+ next(-1)', Ids);
        T.SetRange(SystemRowVersion);
        T.Get('A');
        T.SetRange(SystemRowVersion, 0);
        Observer.Observe('=0 next from A', Format(T.Next()));
        Observer.Observe('=0 after next', T.Id);
        Observer.Expect('=0 findset next', 'A ');
        Observer.Expect('>0 findset next', 'B D1 ');
        Observer.Expect('<>0 find- next', 'B D1 ');
        Observer.Expect('=0 find+ next(-1)', 'A ');
        Observer.Expect('=0 next from A', '0');
        Observer.Expect('=0 after next', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
    begin
        Fill(T);
        T.Init();
        T.Id := 'E';
        T.Insert();
        T.SetRange(SystemRowVersion, 0);
        if T.FindLast() then
            Observer.Observe('=0 findlast', T.Id)
        else
            Observer.Observe('=0 findlast', 'none');
        T.SetFilter(SystemRowVersion, '>%1', 0);
        if T.FindLast() then
            Observer.Observe('>0 findlast', T.Id)
        else
            Observer.Observe('>0 findlast', 'none');
        T.SetFilter(SystemRowVersion, '<%1', 0);
        if T.FindLast() then
            Observer.Observe('<0 findlast', T.Id)
        else
            Observer.Observe('<0 findlast', 'none');
        Observer.Expect('=0 findlast', 'A');
        Observer.Expect('>0 findlast', 'E');
        Observer.Expect('<0 findlast', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_Filtered_RunTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Trig Row";
        T: Record "TRV Trig Row" temporary;
        Log: Record "TRV Trig Log";
        Lines: Text;
        DbV: BigInteger;
    begin
        Log.DeleteAll();
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        Db.Get('D1');
        DbV := Db.SystemRowVersion;
        T.Init();
        T.Id := 'A';
        T.Insert();
        T := Db;
        T.Insert();
        T.SetFilter(SystemRowVersion, '>%1', 0);
        T.DeleteAll(true);
        T.Reset();
        if T.FindSet() then
            repeat
                Lines += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('left after deleteall(true) >0', Lines);
        Lines := '';
        if Log.FindSet() then
            repeat
                Lines += Log.Line.Replace(Format(DbV), '<db>') + '; ';
            until Log.Next() = 0;
        Observer.Observe('trigger log', Lines);
        Observer.Observe('db row still there', Format(Db.Get('D1')));
        Observer.Expect('left after deleteall(true) >0', 'A ');
        Observer.Expect('trigger log', 'D D1 rec=<db> temp=Yes; ');
        Observer.Expect('db row still there', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_Filtered_RunTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Trig Row";
        T: Record "TRV Trig Row" temporary;
        Log: Record "TRV Trig Log";
        Lines: Text;
        DbV: BigInteger;
    begin
        Log.DeleteAll();
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Note := 'db';
        Db.Insert();
        Db.Get('D1');
        DbV := Db.SystemRowVersion;
        T.Init();
        T.Id := 'A';
        T.Insert();
        T := Db;
        T.Insert();
        T.SetRange(SystemRowVersion, 0);
        T.ModifyAll(Note, 'zero', true);
        T.SetFilter(SystemRowVersion, '>%1', 0);
        T.ModifyAll(Note, 'above', true);
        T.Reset();
        if T.FindSet() then
            repeat
                Lines += T.Id + '=' + T.Note + ' ';
            until T.Next() = 0;
        Observer.Observe('rows after', Lines);
        Lines := '';
        if Log.FindSet() then
            repeat
                Lines += Log.Line.Replace(Format(DbV), '<db>') + '; ';
            until Log.Next() = 0;
        Observer.Observe('trigger log', Lines);
        Observer.Expect('rows after', 'A=zero D1=above ');
        Observer.Expect('trigger log', 'M A rec=0 xrec=0 temp=Yes; M D1 rec=<db> xrec=<db> temp=Yes; ');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRef_CalcSum()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "TRV Row" temporary;
        RecRef: RecordRef;
        DbV: BigInteger;
    begin
        DbV := Fill(T);
        RecRef.GetTable(T);
        Observer.Observe('both rows', Outcome(TryRefCalcSum(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        RecRef.Field(T.FieldNo(Id)).SetRange('A');
        Observer.Observe('fresh row', Outcome(TryRefCalcSum(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        RecRef.Field(T.FieldNo(Id)).SetRange('D1');
        Observer.Observe('db copy row', Outcome(TryRefCalcSum(RecRef.Field(T.FieldNo(SystemRowVersion))), DbV));
        Observer.Observe('recordref temporary', Format(RecRef.IsTemporary()));
        Observer.Expect('both rows', 'Cannot calculate a sum of the values in the timestamp field in the TRV Row table because one or more values are not normal numeric fields. | DB:Ok');
        Observer.Expect('fresh row', 'Cannot calculate a sum of the values in the timestamp field in the TRV Row table because one or more values are not normal numeric fields. | DB:Ok');
        Observer.Expect('db copy row', 'Cannot calculate a sum of the values in the timestamp field in the TRV Row table because one or more values are not normal numeric fields. | DB:Ok');
        Observer.Expect('recordref temporary', 'Yes');
        Observer.Verify();
    end;
}

codeunit 76931 "TRV Held Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rel(V: BigInteger; DbV: BigInteger): Text
    begin
        if V = 0 then
            exit('zero');
        if V = DbV then
            exit('db');
        if V > DbV then
            exit('above db');
        if V > 0 then
            exit('positive below db');
        exit('negative');
    end;

    local procedure MakeDb(): BigInteger
    var
        Db: Record "TRV Row";
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Note := 'db';
        Db.Insert();
        Db.Get('D1');
        exit(Db.SystemRowVersion);
    end;

    local procedure ReadVar(var V: BigInteger): BigInteger
    begin
        exit(V);
    end;

    local procedure WriteVar(var V: BigInteger; NewV: BigInteger)
    begin
        V := NewV;
    end;

    [Test]
    procedure VarParameter_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb();
        Db.Get('D1');
        T := Db;
        T.Insert();
        Observer.Observe('db copy var read', Rel(ReadVar(T.SystemRowVersion), DbV));
        Observer.Observe('db copy after var read', Rel(T.SystemRowVersion, DbV));
        T.Note := 'changed';
        T.Modify();
        Observer.Observe('db copy after modify', Rel(T.SystemRowVersion, DbV));
        T.Get('D1');
        Observer.Observe('db copy get', Rel(T.SystemRowVersion, DbV));
        T.SetRange(SystemRowVersion, DbV);
        Observer.Observe('db copy filter =db count', Format(T.Count()));
        T.Reset();
        T.Init();
        T.Id := 'A';
        Observer.Observe('init after db copy var read', Rel(ReadVar(T.SystemRowVersion), DbV));
        Clear(T);
        T.Id := 'A';
        T.Insert();
        Observer.Observe('fresh var read', Rel(ReadVar(T.SystemRowVersion), DbV));
        Observer.Observe('fresh after var read', Rel(T.SystemRowVersion, DbV));
        T.Modify();
        T.Get('A');
        Observer.Observe('fresh get', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('db copy var read', 'db');
        Observer.Expect('db copy after var read', 'db');
        Observer.Expect('db copy after modify', 'db');
        Observer.Expect('db copy get', 'db');
        Observer.Expect('db copy filter =db count', '1');
        Observer.Expect('init after db copy var read', 'db');
        Observer.Expect('fresh var read', 'zero');
        Observer.Expect('fresh after var read', 'zero');
        Observer.Expect('fresh get', 'zero');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_WriteBack()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb();
        Db.Get('D1');
        T := Db;
        T.Insert();
        WriteVar(T.SystemRowVersion, 5);
        Observer.Observe('db copy after write 5', Format(T.SystemRowVersion));
        T.Modify();
        T.Get('D1');
        Observer.Observe('db copy get after modify', Rel(T.SystemRowVersion, DbV));
        Clear(T);
        T.Id := 'A';
        T.Insert();
        WriteVar(T.SystemRowVersion, 7);
        Observer.Observe('fresh after write 7', Format(T.SystemRowVersion));
        T.Get('A');
        Observer.Observe('fresh get', Rel(T.SystemRowVersion, DbV));
        Observer.Expect('db copy after write 5', '5');
        Observer.Expect('db copy get after modify', 'positive below db');
        Observer.Expect('fresh after write 7', '7');
        Observer.Expect('fresh get', 'zero');
        Observer.Verify();
    end;

    [Test]
    procedure Init_AfterDbCopy_Readers()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Row";
        T: Record "TRV Row" temporary;
        DbV: BigInteger;
    begin
        DbV := MakeDb();
        Db.Get('D1');
        T := Db;
        T.Init();
        T.Id := 'N';
        T.Insert();
        Observer.Observe('init insert', Rel(T.SystemRowVersion, DbV));
        T.SetRange(SystemRowVersion, 0);
        Observer.Observe('filter =0 count', Format(T.Count()));
        T.SetRange(SystemRowVersion, DbV);
        Observer.Observe('filter =db count', Format(T.Count()));
        if T.FindFirst() then
            Observer.Observe('filter =db first', T.Id)
        else
            Observer.Observe('filter =db first', 'none');
        T.Reset();
        T.Get('N');
        T.TestField(SystemRowVersion);
        Observer.Observe('testfield after init', 'no error');
        Observer.Expect('init insert', 'db');
        Observer.Expect('filter =0 count', '0');
        Observer.Expect('filter =db count', '1');
        Observer.Expect('filter =db first', 'N');
        Observer.Expect('testfield after init', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure Key_RowVersion()
    var
        Observer: Codeunit "Probe Observer";
        Db: Record "TRV Key Row";
        T: Record "TRV Key Row" temporary;
        Order: Text;
    begin
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        Db.Get('D1');
        T.Init();
        T.Id := 'Z';
        T.Insert();
        T := Db;
        T.Insert();
        T.Init();
        T.Id := 'B';
        T.Insert();
        T.SetCurrentKey(SystemRowVersion);
        if T.FindSet() then
            repeat
                Order += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('key ascending', Order);
        T.Ascending(false);
        Order := '';
        if T.FindSet() then
            repeat
                Order += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('key descending', Order);
        T.Ascending(true);
        T.SetRange(SystemRowVersion, 0);
        if T.FindFirst() then
            Observer.Observe('key =0 first', T.Id)
        else
            Observer.Observe('key =0 first', 'none');
        if T.FindLast() then
            Observer.Observe('key =0 last', T.Id)
        else
            Observer.Observe('key =0 last', 'none');
        Observer.Observe('key =0 count', Format(T.Count()));
        T.SetFilter(SystemRowVersion, '>%1', 0);
        if T.FindFirst() then
            Observer.Observe('key >0 first', T.Id)
        else
            Observer.Observe('key >0 first', 'none');
        T.Reset();
        T.SetCurrentKey(Id);
        Order := '';
        if T.FindSet() then
            repeat
                Order += T.Id + ' ';
            until T.Next() = 0;
        Observer.Observe('pk order', Order);
        Observer.Expect('key ascending', 'Z B D1 ');
        Observer.Expect('key descending', 'D1 B Z ');
        Observer.Expect('key =0 first', 'Z');
        Observer.Expect('key =0 last', 'Z');
        Observer.Expect('key =0 count', '1');
        Observer.Expect('key >0 first', 'B');
        Observer.Expect('pk order', 'B D1 Z ');
        Observer.Verify();
    end;
}
