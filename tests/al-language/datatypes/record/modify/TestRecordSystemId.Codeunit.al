// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 60061 "Test Record SystemId"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Modify_KeepsOriginalSystemId()
    // CLAIM: Modify() never changes an existing row's SystemId, even when the record
    // buffer's SystemId slot no longer carries the original value (e.g. because the
    // buffer was Clear()'d and re-populated by field assignment instead of Get()).
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        OriginalId: Guid;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 1;
        Rec.Insert(true);
        OriginalId := Rec.SystemId;

        Rec."Integer Field" := 42;
        Rec.Modify(true);

        Assert.AreEqual(OriginalId, Rec.SystemId, 'Modify must not change the record''s own SystemId');

        Clear(Fetched);
        Assert.IsTrue(Fetched.GetBySystemId(OriginalId), 'The original SystemId must still resolve after Modify');
        Assert.AreEqual(42, Fetched."Integer Field", 'GetBySystemId after Modify must return the modified field value');
    end;

    [Test]
    procedure Record_Modify_AfterGet_KeepsOriginalSystemId()
    // CLAIM: same as Record_Modify_KeepsOriginalSystemId, but through the more common
    // AL shape of a fresh Get() (a genuinely new buffer read from storage) before the
    // Modify(), rather than reusing the Insert-time variable.
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        OriginalId: Guid;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 1;
        Rec.Insert(true);
        OriginalId := Rec.SystemId;

        Clear(Rec);
        Rec.Get(1);
        Rec."Integer Field" := 42;
        Rec.Modify(true);

        Assert.AreEqual(OriginalId, Rec.SystemId, 'Modify after Get must not change the record''s own SystemId');
        Clear(Fetched);
        Assert.IsTrue(Fetched.GetBySystemId(OriginalId), 'The original SystemId must still resolve after Modify-after-Get');
        Assert.AreEqual(42, Fetched."Integer Field", 'GetBySystemId after Modify-after-Get must return the modified field value');
    end;

    [Test]
    procedure Record_Modify_AfterKeySetToAnotherRow_TargetKeepsItsOwnSystemId()
    // CLAIM: a record read as row 1, whose primary key is then set to row 2's before
    // Modify(), modifies row 2 — and row 2 keeps ITS OWN SystemId. The buffer still
    // carries row 1's SystemId, but $systemId is never part of an UPDATE, so no two
    // rows can end up sharing one.
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        FirstId: Guid;
        SecondId: Guid;
    begin
        Initialize();
        InsertTwoRows(FirstId, SecondId);

        Rec.Get(1);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 42;
        Rec.Modify();

        AssertRowsKeepTheirSystemIds(FirstId, SecondId);
        Fetched.Get(2);
        Assert.AreEqual(42, Fetched."Integer Field", 'Modify must have written to the row the key now names');
    end;

    [Test]
    procedure Record_Modify_AfterLockedGetAndKeySetToAnotherRow_TargetKeepsItsOwnSystemId()
    // CLAIM: same as Record_Modify_AfterKeySetToAnotherRow_TargetKeepsItsOwnSystemId,
    // with the row read under LockTable() first.
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        FirstId: Guid;
        SecondId: Guid;
    begin
        Initialize();
        InsertTwoRows(FirstId, SecondId);

        Rec.LockTable();
        Rec.Get(1);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 42;
        Rec.Modify();

        AssertRowsKeepTheirSystemIds(FirstId, SecondId);
        Fetched.Get(2);
        Assert.AreEqual(42, Fetched."Integer Field", 'Modify must have written to the row the key now names');
    end;

    [Test]
    procedure Record_Modify_AfterKeySetToAnotherRow_TargetKeepsItsOwnSystemCreatedAt()
    // CLAIM: in the shape above, row 2 keeps the SystemCreatedAt it was inserted with,
    // and row 1's is untouched. The buffer still carries row 1's SystemCreatedAt.
    // Format(_, 0, 9) keeps millisecond resolution; the rows are inserted 200 ms apart.
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        FirstCreatedAt: Text;
        SecondCreatedAt: Text;
    begin
        Initialize();
        InsertTwoRowsApart(FirstCreatedAt, SecondCreatedAt);
        Assert.AreNotEqual(FirstCreatedAt, SecondCreatedAt, 'the two rows must have distinct SystemCreatedAt values');

        Rec.Get(1);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 42;
        Rec.Modify();

        Fetched.Get(2);
        Assert.AreEqual(42, Fetched."Integer Field", 'Modify must have written to the row the key now names');
        Assert.AreEqual(SecondCreatedAt, Format(Fetched.SystemCreatedAt, 0, 9),
            'row 2 must keep its own SystemCreatedAt, not take the one read from row 1');
        Fetched.Get(1);
        Assert.AreEqual(FirstCreatedAt, Format(Fetched.SystemCreatedAt, 0, 9), 'row 1 must keep its own SystemCreatedAt');
    end;

    [Test]
    procedure Record_Modify_AfterKeySetToAnotherRow_TargetKeepsItsOwnSystemCreatedBy()
    // CLAIM: in the same shape, row 2's SystemCreatedBy is the one it was inserted with.
    // Both rows are inserted by the same user, so this pins the value, not which row it
    // was taken from.
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        FirstCreatedAt: Text;
        SecondCreatedAt: Text;
        SecondCreatedBy: Guid;
    begin
        Initialize();
        InsertTwoRowsApart(FirstCreatedAt, SecondCreatedAt);
        Fetched.Get(2);
        SecondCreatedBy := Fetched.SystemCreatedBy;
        Assert.IsFalse(IsNullGuid(SecondCreatedBy), 'SystemCreatedBy must be set on insert');

        Rec.Get(1);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 42;
        Rec.Modify();

        Fetched.Get(2);
        Assert.AreEqual(SecondCreatedBy, Fetched.SystemCreatedBy, 'row 2 must keep its own SystemCreatedBy');
    end;

    [Test]
    procedure Record_Modify_AfterKeySetToAnotherRow_TargetGetsAFreshSystemModifiedAt()
    // CLAIM: in the same shape, row 2's SystemModifiedAt moves past the value it had
    // before the Modify, and SystemModifiedBy is still set. One user inserts and modifies
    // here, so the SystemModifiedBy check cannot tell which row the value came from.
    var
        Rec: Record "ALT Universal";
        Fetched: Record "ALT Universal";
        FirstCreatedAt: Text;
        SecondCreatedAt: Text;
        SecondModifiedAt: DateTime;
        SecondModifiedBy: Guid;
    begin
        Initialize();
        InsertTwoRowsApart(FirstCreatedAt, SecondCreatedAt);
        Fetched.Get(2);
        SecondModifiedAt := Fetched.SystemModifiedAt;
        SecondModifiedBy := Fetched.SystemModifiedBy;
        Assert.IsFalse(IsNullGuid(SecondModifiedBy), 'SystemModifiedBy must be set on insert');
        Sleep(200);

        Rec.Get(1);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 42;
        Rec.Modify();

        Fetched.Get(2);
        Assert.IsTrue(Fetched.SystemModifiedAt > SecondModifiedAt,
            StrSubstNo('row 2''s SystemModifiedAt must move past %1, was %2',
                Format(SecondModifiedAt, 0, 9), Format(Fetched.SystemModifiedAt, 0, 9)));
        Assert.AreEqual(SecondModifiedBy, Fetched.SystemModifiedBy, 'SystemModifiedBy must still be the one user of this session');
    end;

    local procedure InsertTwoRowsApart(var FirstCreatedAt: Text; var SecondCreatedAt: Text)
    var
        Rec: Record "ALT Universal";
    begin
        Rec."Entry No." := 1;
        Rec."Integer Field" := 1;
        Rec.Insert();
        Rec.Get(1);
        FirstCreatedAt := Format(Rec.SystemCreatedAt, 0, 9);
        Sleep(200);
        Clear(Rec);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 2;
        Rec.Insert();
        Rec.Get(2);
        SecondCreatedAt := Format(Rec.SystemCreatedAt, 0, 9);
    end;

    local procedure InsertTwoRows(var FirstId: Guid; var SecondId: Guid)
    var
        Rec: Record "ALT Universal";
    begin
        Rec."Entry No." := 1;
        Rec."Integer Field" := 1;
        Rec.Insert();
        FirstId := Rec.SystemId;
        Clear(Rec);
        Rec."Entry No." := 2;
        Rec."Integer Field" := 2;
        Rec.Insert();
        SecondId := Rec.SystemId;
    end;

    local procedure AssertRowsKeepTheirSystemIds(FirstId: Guid; SecondId: Guid)
    var
        Fetched: Record "ALT Universal";
    begin
        Assert.AreNotEqual(FirstId, SecondId, 'the two inserted rows must have distinct SystemIds');
        Fetched.Get(1);
        Assert.AreEqual(FirstId, Fetched.SystemId, 'row 1 must keep its own SystemId');
        Fetched.Get(2);
        Assert.AreEqual(SecondId, Fetched.SystemId, 'row 2 must keep its own SystemId, not take the one read from row 1');
        Clear(Fetched);
        Assert.IsTrue(Fetched.GetBySystemId(SecondId), 'row 2''s SystemId must still resolve');
        Assert.AreEqual(2, Fetched."Entry No.", 'row 2''s SystemId must resolve to row 2');
        Clear(Fetched);
        Fetched.SetRange(SystemId, FirstId);
        Assert.AreEqual(1, Fetched.Count(), 'exactly one row may carry row 1''s SystemId');
    end;

    [Test]
    procedure Record_Modify_WithNoFieldChanged_LeavesSystemModifiedAt()
    // CLAIM: a Modify that changes no field does not stamp: SystemModifiedAt keeps the value
    // the row had. Control: Record_Modify_WithAChangedField_MovesSystemModifiedAt.
    var
        Rec: Record "ALT Universal";
        Before: DateTime;
    begin
        Initialize();
        Rec."Entry No." := 504;
        Rec."Integer Field" := 7;
        Rec.Insert();
        Rec.Get(504);
        Before := Rec.SystemModifiedAt;
        Sleep(200);

        Rec.Modify();

        Clear(Rec);
        Rec.Get(504);
        Assert.AreEqual(Format(Before, 0, 9), Format(Rec.SystemModifiedAt, 0, 9),
            'a Modify that changes no field must leave SystemModifiedAt alone');
    end;

    [Test]
    procedure Record_Modify_FieldAssignedItsCurrentValue_LeavesSystemModifiedAt()
    // CLAIM: assigning a field the value it already holds changes nothing, so Modify does not
    // stamp either.
    var
        Rec: Record "ALT Universal";
        Before: DateTime;
    begin
        Initialize();
        Rec."Entry No." := 504;
        Rec."Integer Field" := 7;
        Rec.Insert();
        Rec.Get(504);
        Before := Rec.SystemModifiedAt;
        Sleep(200);

        Rec."Integer Field" := 7;
        Rec.Modify();

        Clear(Rec);
        Rec.Get(504);
        Assert.AreEqual(Format(Before, 0, 9), Format(Rec.SystemModifiedAt, 0, 9),
            'a Modify that assigns a field its current value must leave SystemModifiedAt alone');
    end;

    [Test]
    procedure Record_Modify_WithAChangedField_MovesSystemModifiedAt()
    // CLAIM (control for the two above): a Modify that really changes a field moves
    // SystemModifiedAt past its pre-Modify value.
    var
        Rec: Record "ALT Universal";
        Before: DateTime;
    begin
        Initialize();
        Rec."Entry No." := 504;
        Rec."Integer Field" := 7;
        Rec.Insert();
        Rec.Get(504);
        Before := Rec.SystemModifiedAt;
        Sleep(200);

        Rec."Integer Field" := 8;
        Rec.Modify();

        Clear(Rec);
        Rec.Get(504);
        Assert.IsTrue(Rec.SystemModifiedAt > Before,
            StrSubstNo('a changing Modify must move SystemModifiedAt past %1, was %2',
                Format(Before, 0, 9), Format(Rec.SystemModifiedAt, 0, 9)));
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
