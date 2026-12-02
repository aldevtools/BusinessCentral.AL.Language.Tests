// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56553 "Test Record SystemId Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Insert_DuplicateSystemId_Refused()
    // CLAIM: inserting a second row with an already-used explicit SystemId raises a
    // unique-constraint error; SystemId is a physically unique key even though it is
    // not one of the table's declared AL keys.
    var
        First: Record "ALT Universal";
        Second: Record "ALT Universal";
        DuplicateId: Guid;
    begin
        Initialize();
        DuplicateId := CreateGuid();
        First."Entry No." := 1;
        First.SystemId := DuplicateId;
        First.Insert(false, true);

        Second."Entry No." := 2;
        Second.SystemId := DuplicateId;
        asserterror Second.Insert(false, true);
        Assert.ExpectedError('unique index');
    end;

    [Test]
    procedure Record_Insert_DifferentSystemIds_BothSucceed()
    // Negative control for Record_Insert_DuplicateSystemId_Refused: two DIFFERENT
    // explicit SystemIds must both insert cleanly, so an implementation that refused
    // every second Insert() (regardless of SystemId) would fail this test.
    var
        First: Record "ALT Universal";
        Second: Record "ALT Universal";
    begin
        Initialize();
        First."Entry No." := 1;
        First.SystemId := CreateGuid();
        First.Insert(false, true);

        Second."Entry No." := 2;
        Second.SystemId := CreateGuid();
        Second.Insert(false, true);

        Assert.IsTrue(First.SystemId <> Second.SystemId, 'Distinct explicit SystemIds must both be accepted');
        Assert.RecordCount(First, 2);
    end;

    [Test]
    procedure Record_Insert_DuplicateSystemId_ErrorNamesFieldByCaption()
    // CLAIM: the unique-index error for a duplicate SystemId lists the field by its CAPTION
    // (FieldCaption(SystemId)), followed by =' and the value, the way BC formats every other
    // key field list. It does not list it by its name.
    var
        First: Record "ALT Universal";
        Second: Record "ALT Universal";
        DuplicateId: Guid;
    begin
        Initialize();
        DuplicateId := CreateGuid();
        First."Entry No." := 1;
        First.SystemId := DuplicateId;
        First.Insert(false, true);

        Second."Entry No." := 2;
        Second.SystemId := DuplicateId;
        asserterror Second.Insert(false, true);
        Assert.ExpectedError('unique index');
        Assert.ExpectedError(StrSubstNo('the following fields: %1=''', First.FieldCaption(SystemId)));
    end;

    [Test]
    procedure Record_Insert_DuplicateSystemId_ErrorQuotesTheFormattedValue()
    // CLAIM: the field list in the duplicate-SystemId error is exactly
    // <FieldCaption(SystemId)>='<Format(SystemId)>', so the value is quoted and rendered the
    // way Format renders a Guid.
    var
        First: Record "ALT Universal";
        Second: Record "ALT Universal";
        DuplicateId: Guid;
    begin
        Initialize();
        DuplicateId := CreateGuid();
        First."Entry No." := 1;
        First.SystemId := DuplicateId;
        First.Insert(false, true);

        Second."Entry No." := 2;
        Second.SystemId := DuplicateId;
        asserterror Second.Insert(false, true);
        Assert.ExpectedError(
            StrSubstNo('the following fields: %1=''%2''', First.FieldCaption(SystemId), Format(DuplicateId)));
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
