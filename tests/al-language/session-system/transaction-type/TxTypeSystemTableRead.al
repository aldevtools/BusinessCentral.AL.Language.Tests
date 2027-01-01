// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-currenttransactiontype-method
// Scope: in-scope
// local object: the tests commit, and whether a read starts the transaction after a Commit is under test
// Probe (al-runner pull request 12181): a read of a system table does not start the transaction.
//   One cell: Commit, set a transaction type (Browse, Snapshot, Report or Update), read, set UpdateNoLocks.
//   * After a read of Integer, Date, Field, AllObj or Windows Language the later set takes effect, at every one of the four types.
//   * Control, the app table "LT SysRead Control": after the same reads the later set raises DB:CannotChangeTransactionType at Browse,
//     Snapshot and Report. At Update it raises nothing and the type stays Update.
//   Before each cell a row of the control table is written and committed, so that no cell reads it unchanged since the cell before.
//   Reads per table: Get, FindFirst, FindSet, IsEmpty and Count; FindFirst, FindSet, IsEmpty and Count also under a filter.
// Not measured: Count without a filter on Integer and Date; Find, FindLast, Next and CalcFields; RecordRef reads; other system tables;
//   company-open, login, install and upgrade code; a Get that finds no row.
// Measured on BC 28.5 (Docker, Linux); 27.5 and 29.0 are left to CI.
// BC versions: 27.5+
// Fixtures used: own table 74994 "LT SysRead Control"
table 74994 "LT SysRead Control"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Changes; Integer) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 74994 "LT SysRead Tx Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        CannotChangeTxt: Label 'The transaction type cannot be changed after a transaction has started.\\A transaction starts when the first database operation, such as FIND, NEXT, INSERT, DELETE, MODIFY, SUM, or COUNT, is run.\\The error occurred because the transaction type was changed from %1 to UpdateNoLocks.', Locked = true;

    [Test]
    procedure Integer_Read_Browse()
    begin
        IntegerReads(TransactionType::Browse);
    end;

    [Test]
    procedure Integer_Read_Snapshot()
    begin
        IntegerReads(TransactionType::Snapshot);
    end;

    [Test]
    procedure Integer_Read_Report()
    begin
        IntegerReads(TransactionType::Report);
    end;

    [Test]
    procedure Integer_Read_Update()
    begin
        IntegerReads(TransactionType::Update);
    end;

    [Test]
    procedure Date_Read_Browse()
    begin
        DateReads(TransactionType::Browse);
    end;

    [Test]
    procedure Date_Read_Snapshot()
    begin
        DateReads(TransactionType::Snapshot);
    end;

    [Test]
    procedure Date_Read_Report()
    begin
        DateReads(TransactionType::Report);
    end;

    [Test]
    procedure Date_Read_Update()
    begin
        DateReads(TransactionType::Update);
    end;

    [Test]
    procedure Field_Read_Browse()
    begin
        FieldReads(TransactionType::Browse);
    end;

    [Test]
    procedure Field_Read_Snapshot()
    begin
        FieldReads(TransactionType::Snapshot);
    end;

    [Test]
    procedure Field_Read_Report()
    begin
        FieldReads(TransactionType::Report);
    end;

    [Test]
    procedure Field_Read_Update()
    begin
        FieldReads(TransactionType::Update);
    end;

    [Test]
    procedure AllObj_Read_Browse()
    begin
        AllObjReads(TransactionType::Browse);
    end;

    [Test]
    procedure AllObj_Read_Snapshot()
    begin
        AllObjReads(TransactionType::Snapshot);
    end;

    [Test]
    procedure AllObj_Read_Report()
    begin
        AllObjReads(TransactionType::Report);
    end;

    [Test]
    procedure AllObj_Read_Update()
    begin
        AllObjReads(TransactionType::Update);
    end;

    [Test]
    procedure WinLanguage_Read_Browse()
    begin
        LanguageReads(TransactionType::Browse);
    end;

    [Test]
    procedure WinLanguage_Read_Snapshot()
    begin
        LanguageReads(TransactionType::Snapshot);
    end;

    [Test]
    procedure WinLanguage_Read_Report()
    begin
        LanguageReads(TransactionType::Report);
    end;

    [Test]
    procedure WinLanguage_Read_Update()
    begin
        LanguageReads(TransactionType::Update);
    end;

    [Test]
    procedure AppTable_Read_Browse()
    begin
        AppReads(TransactionType::Browse);
    end;

    [Test]
    procedure AppTable_Read_Snapshot()
    begin
        AppReads(TransactionType::Snapshot);
    end;

    [Test]
    procedure AppTable_Read_Report()
    begin
        AppReads(TransactionType::Report);
    end;

    [Test]
    procedure AppTable_Read_Update()
    begin
        AppReads(TransactionType::Update);
    end;

    local procedure IntegerReads(Type: TransactionType)
    var
        IntegerRec: Record Integer;
    begin
        SetType(Type);
        Assert.IsTrue(IntegerRec.Get(7), 'Get');
        SetTakesEffect('Get');

        SetType(Type);
        Assert.IsTrue(IntegerRec.FindFirst(), 'FindFirst');
        SetTakesEffect('FindFirst');

        SetType(Type);
        Assert.IsTrue(IntegerRec.FindSet(), 'FindSet');
        SetTakesEffect('FindSet');

        SetType(Type);
        Assert.IsFalse(IntegerRec.IsEmpty(), 'IsEmpty');
        SetTakesEffect('IsEmpty');

        IntegerRec.SetRange(Number, 1, 3);

        SetType(Type);
        Assert.IsTrue(IntegerRec.FindFirst(), 'FindFirst filtered');
        SetTakesEffect('FindFirst filtered');

        SetType(Type);
        Assert.IsTrue(IntegerRec.FindSet(), 'FindSet filtered');
        SetTakesEffect('FindSet filtered');

        SetType(Type);
        Assert.IsFalse(IntegerRec.IsEmpty(), 'IsEmpty filtered');
        SetTakesEffect('IsEmpty filtered');

        SetType(Type);
        Assert.AreEqual(3, IntegerRec.Count(), 'Count filtered');
        SetTakesEffect('Count filtered');
    end;

    local procedure DateReads(Type: TransactionType)
    var
        Period: Record Date;
    begin
        SetType(Type);
        Assert.IsTrue(Period.Get(Period."Period Type"::Date, DMY2Date(5, 1, 2024)), 'Get');
        SetTakesEffect('Get');

        SetType(Type);
        Assert.IsTrue(Period.FindFirst(), 'FindFirst');
        SetTakesEffect('FindFirst');

        SetType(Type);
        Assert.IsTrue(Period.FindSet(), 'FindSet');
        SetTakesEffect('FindSet');

        SetType(Type);
        Assert.IsFalse(Period.IsEmpty(), 'IsEmpty');
        SetTakesEffect('IsEmpty');

        Period.SetRange("Period Type", Period."Period Type"::Date);
        Period.SetRange("Period Start", DMY2Date(1, 1, 2024), DMY2Date(3, 1, 2024));

        SetType(Type);
        Assert.IsTrue(Period.FindFirst(), 'FindFirst filtered');
        SetTakesEffect('FindFirst filtered');

        SetType(Type);
        Assert.IsTrue(Period.FindSet(), 'FindSet filtered');
        SetTakesEffect('FindSet filtered');

        SetType(Type);
        Assert.IsFalse(Period.IsEmpty(), 'IsEmpty filtered');
        SetTakesEffect('IsEmpty filtered');

        SetType(Type);
        Assert.AreEqual(3, Period.Count(), 'Count filtered');
        SetTakesEffect('Count filtered');
    end;

    local procedure FieldReads(Type: TransactionType)
    var
        FieldRec: Record Field;
    begin
        SetType(Type);
        Assert.IsTrue(FieldRec.Get(18, 1), 'Get');
        SetTakesEffect('Get');

        SetType(Type);
        Assert.IsTrue(FieldRec.FindFirst(), 'FindFirst');
        SetTakesEffect('FindFirst');

        SetType(Type);
        Assert.IsTrue(FieldRec.FindSet(), 'FindSet');
        SetTakesEffect('FindSet');

        SetType(Type);
        Assert.IsTrue(FieldRec.Count() > 0, 'Count');
        SetTakesEffect('Count');

        SetType(Type);
        Assert.IsFalse(FieldRec.IsEmpty(), 'IsEmpty');
        SetTakesEffect('IsEmpty');

        FieldRec.SetRange(TableNo, 18);
        FieldRec.SetRange("No.", 1, 3);

        SetType(Type);
        Assert.IsTrue(FieldRec.FindFirst(), 'FindFirst filtered');
        SetTakesEffect('FindFirst filtered');

        SetType(Type);
        Assert.IsTrue(FieldRec.FindSet(), 'FindSet filtered');
        SetTakesEffect('FindSet filtered');

        SetType(Type);
        Assert.IsTrue(FieldRec.Count() > 0, 'Count filtered');
        SetTakesEffect('Count filtered');

        SetType(Type);
        Assert.IsFalse(FieldRec.IsEmpty(), 'IsEmpty filtered');
        SetTakesEffect('IsEmpty filtered');
    end;

    local procedure AllObjReads(Type: TransactionType)
    var
        AllObjRec: Record AllObj;
    begin
        SetType(Type);
        Assert.IsTrue(AllObjRec.Get(AllObjRec."Object Type"::Table, 18), 'Get');
        SetTakesEffect('Get');

        SetType(Type);
        Assert.IsTrue(AllObjRec.FindFirst(), 'FindFirst');
        SetTakesEffect('FindFirst');

        SetType(Type);
        Assert.IsTrue(AllObjRec.FindSet(), 'FindSet');
        SetTakesEffect('FindSet');

        SetType(Type);
        Assert.IsTrue(AllObjRec.Count() > 0, 'Count');
        SetTakesEffect('Count');

        SetType(Type);
        Assert.IsFalse(AllObjRec.IsEmpty(), 'IsEmpty');
        SetTakesEffect('IsEmpty');

        AllObjRec.SetRange("Object Type", AllObjRec."Object Type"::Table);
        AllObjRec.SetRange("Object ID", 18, 23);

        SetType(Type);
        Assert.IsTrue(AllObjRec.FindFirst(), 'FindFirst filtered');
        SetTakesEffect('FindFirst filtered');

        SetType(Type);
        Assert.IsTrue(AllObjRec.FindSet(), 'FindSet filtered');
        SetTakesEffect('FindSet filtered');

        SetType(Type);
        Assert.IsTrue(AllObjRec.Count() > 0, 'Count filtered');
        SetTakesEffect('Count filtered');

        SetType(Type);
        Assert.IsFalse(AllObjRec.IsEmpty(), 'IsEmpty filtered');
        SetTakesEffect('IsEmpty filtered');
    end;

    local procedure LanguageReads(Type: TransactionType)
    var
        Language: Record "Windows Language";
    begin
        SetType(Type);
        Assert.IsTrue(Language.Get(1033), 'Get');
        SetTakesEffect('Get');

        SetType(Type);
        Assert.IsTrue(Language.FindFirst(), 'FindFirst');
        SetTakesEffect('FindFirst');

        SetType(Type);
        Assert.IsTrue(Language.FindSet(), 'FindSet');
        SetTakesEffect('FindSet');

        SetType(Type);
        Assert.IsTrue(Language.Count() > 0, 'Count');
        SetTakesEffect('Count');

        SetType(Type);
        Assert.IsFalse(Language.IsEmpty(), 'IsEmpty');
        SetTakesEffect('IsEmpty');

        Language.SetRange("Language ID", 1030, 1033);

        SetType(Type);
        Assert.IsTrue(Language.FindFirst(), 'FindFirst filtered');
        SetTakesEffect('FindFirst filtered');

        SetType(Type);
        Assert.IsTrue(Language.FindSet(), 'FindSet filtered');
        SetTakesEffect('FindSet filtered');

        SetType(Type);
        Assert.IsTrue(Language.Count() > 0, 'Count filtered');
        SetTakesEffect('Count filtered');

        SetType(Type);
        Assert.IsFalse(Language.IsEmpty(), 'IsEmpty filtered');
        SetTakesEffect('IsEmpty filtered');
    end;

    local procedure AppReads(Type: TransactionType)
    var
        Control: Record "LT SysRead Control";
        Filtered: Record "LT SysRead Control";
    begin
        Filtered.SetRange(PK, 1, 3);

        SetType(Type);
        Assert.IsTrue(Control.Get(1), 'Get');
        ReadStartedTheTransaction(Type, 'Get');

        SetType(Type);
        Assert.IsTrue(Control.FindFirst(), 'FindFirst');
        ReadStartedTheTransaction(Type, 'FindFirst');

        SetType(Type);
        Assert.IsTrue(Control.FindSet(), 'FindSet');
        ReadStartedTheTransaction(Type, 'FindSet');

        SetType(Type);
        Assert.AreEqual(1, Control.Count(), 'Count');
        ReadStartedTheTransaction(Type, 'Count');

        SetType(Type);
        Assert.IsFalse(Control.IsEmpty(), 'IsEmpty');
        ReadStartedTheTransaction(Type, 'IsEmpty');

        SetType(Type);
        Assert.IsTrue(Filtered.FindFirst(), 'FindFirst filtered');
        ReadStartedTheTransaction(Type, 'FindFirst filtered');

        SetType(Type);
        Assert.IsTrue(Filtered.FindSet(), 'FindSet filtered');
        ReadStartedTheTransaction(Type, 'FindSet filtered');

        SetType(Type);
        Assert.AreEqual(1, Filtered.Count(), 'Count filtered');
        ReadStartedTheTransaction(Type, 'Count filtered');

        SetType(Type);
        Assert.IsFalse(Filtered.IsEmpty(), 'IsEmpty filtered');
        ReadStartedTheTransaction(Type, 'IsEmpty filtered');
    end;

    // Leaves a transaction of the given type in which nothing has run yet. The write to the control table comes first.
    local procedure SetType(Type: TransactionType)
    var
        Control: Record "LT SysRead Control";
    begin
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        if Control.Get(1) then begin
            Control.Changes += 1;
            Control.Modify();
        end else begin
            Control.PK := 1;
            Control.Insert();
        end;
        Commit();
        CurrentTransactionType(Type);
    end;

    local procedure SetTakesEffect(Read: Text)
    begin
        CurrentTransactionType(TransactionType::UpdateNoLocks);
        Assert.IsTrue(CurrentTransactionType() = TransactionType::UpdateNoLocks, Read);
    end;

    // A test must not end at Browse, Snapshot or Report, so the type is set back after the cell.
    local procedure ReadStartedTheTransaction(Type: TransactionType; Read: Text)
    begin
        if Type = TransactionType::Update then begin
            CurrentTransactionType(TransactionType::UpdateNoLocks);
            Assert.IsTrue(CurrentTransactionType() = TransactionType::Update, Read);
        end else begin
            asserterror CurrentTransactionType(TransactionType::UpdateNoLocks);
            Assert.AreEqual(StrSubstNo(CannotChangeTxt, Type), GetLastErrorText(), Read);
            Assert.AreEqual('DB:CannotChangeTransactionType', GetLastErrorCode(), Read);
        end;
        Commit();
        CurrentTransactionType(TransactionType::UpdateNoLocks);
    end;
}
