// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 60059 "Test Record Triggers"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Init_SetsIntegerToZero()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 99;
        Rec.Init();
        Assert.AreEqual(0, Rec."Integer Field", 'Init() must reset Integer Field to 0');
    end;

    [Test]
    procedure Record_Init_SetsTextToEmpty()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Text Field" := 'hello';
        Rec.Init();
        Assert.AreEqual('', Rec."Text Field", 'Init() must reset Text Field to empty string');
    end;

    [Test]
    procedure Record_Init_SetsDateToEmpty()
    var
        Rec: Record "ALT Universal";
        EmptyDate: Date;
    begin
        Initialize();
        Rec."Date Field" := Today();
        Rec.Init();
        Assert.AreEqual(EmptyDate, Rec."Date Field", 'Init() must reset Date Field to empty date');
    end;

    [Test]
    procedure Record_Init_DoesNotInsert()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Init();
        Assert.AreEqual(0, Rec.Count(), 'Init() must not insert the record');
    end;

    [Test]
    procedure Record_Init_SetsAllFieldsToDefault()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Integer Field" := 42;
        Rec."Entry No." := 5;
        Rec."Text Field" := 'test';
        Rec.Init();
        // BC documentation: "Keys and timestamps are not initialized."
        // Entry No. (PK) survives Init() — do NOT assert it resets to 0.
        Assert.AreEqual(5, Rec."Entry No.", 'Init() must NOT reset the PK — keys survive Init() per BC docs');
        Assert.AreEqual(0, Rec."Integer Field", 'Init() must reset Integer Field to 0');
        Assert.AreEqual('', Rec."Text Field", 'Init() must reset Text Field to empty');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
