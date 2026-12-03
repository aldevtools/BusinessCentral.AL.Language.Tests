// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-error-handling
// Scope: error text formats, error codes, error propagation through trigger and interface calls
// Runtime: 16.1, Target: Cloud

codeunit 60154 "Test Error Text Contracts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ==================== asserterror semantics ====================

    [Test]
    procedure AssertError_OnThrowingStatement_CapturesErrorText()
    begin
        Initialize();
        asserterror Error('proof');
        Assert.AreEqual('proof', GetLastErrorText(), 'asserterror captures thrown error text exactly');
    end;

    [Test]
    procedure AssertError_PropagatesInnerError_ThroughCallLevels()
    begin
        Initialize();
        asserterror ThrowNestedError();
        Assert.AreEqual('inner error', GetLastErrorText(), 'asserterror must capture error from nested call');
    end;

    [Test]
    procedure AssertError_PropagatesThrough_MultipleCallLevels()
    begin
        Initialize();
        asserterror ThrowDeeplyNested();
        Assert.IsTrue(StrPos(GetLastErrorText(), 'deep error') > 0, 'asserterror must capture error from deeply nested call');
    end;

    [Test]
    procedure OnValidate_TriggerFires_After_FieldIsSet()
    var
        Triggered: Record "ALT Triggered";
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();
        Triggered."Entry No." := 1;
        Triggered.Insert(false);
        Triggered.Validate("Watched Field", 'TriggerValue');
        TrigLog.SetRange("TriggerName", 'OnValidate');
        TrigLog.FindFirst();
        Assert.AreEqual('TriggerValue', TrigLog."NewValue", 'OnValidate trigger must see NEW field value in Rec');
    end;

    // ==================== Local helper procedures ====================

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;

    local procedure ThrowNestedError()
    begin
        ThrowLevel2();
    end;

    local procedure ThrowLevel2()
    begin
        Error('inner error');
    end;

    local procedure ThrowDeeplyNested()
    begin
        ThrowLevel2B();
    end;

    local procedure ThrowLevel2B()
    begin
        ThrowLevel3();
    end;

    local procedure ThrowLevel3()
    begin
        Error('deep error');
    end;
}
