codeunit 99792 "Repro Setup Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure TwoQuotesPassTheConditionalTableRelation()
    var
        Setup: Record "Repro Setup";
    begin
        Setup.Validate("Default Place", '''''');
        Assert.AreEqual('''''', Setup."Default Place", 'The two quotes are kept');
    end;

    [Test]
    procedure AnUnknownCodeIsRefused()
    var
        Setup: Record "Repro Setup";
    begin
        asserterror Setup.Validate("Default Place", 'NOWHERE');
        Assert.ExpectedError('cannot be found in the related table');
    end;
}
