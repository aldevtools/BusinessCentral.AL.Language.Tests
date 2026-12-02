// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-get-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Composite (60001)

codeunit 60053 "Test Record Get"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Get_ExistingKey_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
        Result: Boolean;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 42;
        Rec.Insert();
        Clear(Rec);
        Result := Rec.Get(1);
        Assert.IsTrue(Result, 'Get(1) must return true when Entry No.=1 exists in table');
    end;

    [Test]
    procedure Record_Get_NonExistentKey_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
        Result: Boolean;
    begin
        Initialize();
        Result := Rec.Get(9999);
        Assert.IsFalse(Result, 'Get(9999) must return false when no record with Entry No.=9999 exists');
    end;

    [Test]
    procedure Record_Get_CompositeKey_FindsRecord()
    var
        Rec: Record "ALT Composite";
        Result: Boolean;
    begin
        Initialize();
        Rec."Key1" := 1;
        Rec."Key2" := 'ABC';
        Rec."Key3" := 10;
        Rec."Value1" := 'Test Data';
        Rec.Insert();
        Clear(Rec);
        Result := Rec.Get(1, 'ABC', 10);
        Assert.IsTrue(Result, 'Get(1,ABC,10) must return true for composite key match');
    end;

    [Test]
    procedure Record_Get_LoadsAllFields()
    var
        Rec: Record "ALT Universal";
        ExpectedInteger: Integer;
        ExpectedText: Text[100];
    begin
        Initialize();
        ExpectedInteger := 42;
        ExpectedText := 'TestValue';
        Rec."Entry No." := 1;
        Rec."Integer Field" := ExpectedInteger;
        Rec."Text Field" := ExpectedText;
        Rec.Insert();
        Clear(Rec);
        Rec.Get(1);
        Assert.AreEqual(ExpectedInteger, Rec."Integer Field", 'Get() must load Integer Field with correct value');
        Assert.AreEqual(ExpectedText, Rec."Text Field", 'Get() must load Text Field with correct value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
