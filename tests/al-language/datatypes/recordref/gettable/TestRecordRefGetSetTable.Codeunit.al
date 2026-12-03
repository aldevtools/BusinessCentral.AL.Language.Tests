// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-gettable-method
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000)
// Purpose: Documents BC Cloud behavior of GetTable/SetTable — these methods link the
//          Record/RecordRef to a table but do NOT transfer field values through the buffer.
//          Correct usage requires a subsequent Get() or SetRange+FindFirst to load data.

codeunit 60200 "Test RecordRef GetSetTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── GetTable: field values are NOT copied into the Record variable ─────────────

    [Test]
    procedure RecordRef_GetTable_FieldValuesAreDefault_NoCopyFromBuffer()
    // CLAIM: After GetTable on a correctly positioned RecordRef (FindFirst returned true),
    //        the typed Record's field values remain at their defaults (0, '').
    //        GetTable does NOT copy the current RecordRef row into the Record buffer.
    var
        Rec: Record "ALT Universal";
        RecRef: RecordRef;
        RecCopy: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 42;
        Rec.Insert();

        RecRef.Open(60000);
        RecRef.Field(1).SetRange(1);
        Assert.IsTrue(RecRef.FindFirst(), 'RecordRef must find Entry No.=1 to confirm positioning');

        RecRef.GetTable(RecCopy);

        // GetTable links the Record to the same table but does NOT copy the positioned row's data.
        Assert.AreEqual(0, RecCopy."Integer Field", 'GetTable does NOT copy field values — Integer Field stays at default 0');
        RecRef.Close();
    end;

    // ── GetTable: correct usage pattern — follow with Record.Get() ────────────────

    [Test]
    procedure RecordRef_GetTable_RecordGetByPk_LoadsData()
    // CLAIM: Correct usage of GetTable is to follow it with Record.Get() using the known PK.
    //        GetTable links the Record to the table; Record.Get() loads the actual row.
    var
        Rec: Record "ALT Universal";
        RecRef: RecordRef;
        RecCopy: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 2;
        Rec."Integer Field" := 77;
        Rec."Text Field" := 'contract';
        Rec.Insert();

        RecRef.Open(60000);
        RecRef.Field(1).SetRange(2);
        Assert.IsTrue(RecRef.FindFirst(), 'RecordRef must find Entry No.=2');
        RecRef.GetTable(RecCopy);

        // Use Record.Get() after GetTable to load the actual record data.
        Assert.IsTrue(RecCopy.Get(2), 'After GetTable, Record.Get(2) must find the record');
        Assert.AreEqual(77, RecCopy."Integer Field", 'After GetTable + Get, Integer Field must be 77');
        Assert.AreEqual('contract', RecCopy."Text Field", 'After GetTable + Get, Text Field must match');
        RecRef.Close();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
