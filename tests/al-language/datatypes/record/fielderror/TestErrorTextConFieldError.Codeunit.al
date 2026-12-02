// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-error-handling
// Scope: error text formats, error codes, error propagation through trigger and interface calls
// Runtime: 16.1, Target: Cloud

codeunit 56260 "Test Error Text Con FieldError"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldError_DefaultMessage_ContainsFieldCaption()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec.Get(1);
        asserterror Rec.FieldError("Integer Field");
        Assert.IsTrue(StrPos(GetLastErrorText(), 'Integer Field') > 0, 'FieldError default message must contain field caption');
    end;

    [Test]
    procedure FieldError_CustomMessage_ContainsCustomText()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        Rec.Get(1);
        asserterror Rec.FieldError("Integer Field", 'CustomErrorText123');
        Assert.IsTrue(StrPos(GetLastErrorText(), 'CustomErrorText123') > 0, 'FieldError custom text must appear in error message');
    end;

    // ==================== Local helper procedures ====================

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
