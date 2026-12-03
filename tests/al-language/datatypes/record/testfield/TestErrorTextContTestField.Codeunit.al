// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-error-handling
// Scope: error text formats, error codes, error propagation through trigger and interface calls
// Runtime: 16.1, Target: Cloud

codeunit 56259 "Test Error Text Cont TestField"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ==================== TestField error text format ====================

    [Test]
    procedure TestField_EmptyField_ErrorContainsFieldCaption()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 0;
        Rec.Insert();
        Rec.Get(1);
        asserterror Rec.TestField("Integer Field");
        Assert.IsTrue(StrPos(GetLastErrorText(), 'Integer Field') > 0, 'TestField error must contain field caption "Integer Field"');
    end;

    [Test]
    procedure TestField_WrongValue_ErrorContainsFieldCaption()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 42;
        Rec.Insert();
        Rec.Get(1);
        asserterror Rec.TestField("Integer Field", 99);
        Assert.IsTrue(StrPos(GetLastErrorText(), 'Integer Field') > 0, 'TestField mismatch error must contain field caption');
    end;

    // ==================== Local helper procedures ====================

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
