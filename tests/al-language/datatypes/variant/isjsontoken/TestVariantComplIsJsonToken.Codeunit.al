// Scope: in-scope

codeunit 57018 "Test Variant Compl IsJsonToken"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsJsonToken_ReturnsTrue()
    var
        V: Variant;
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        Initialize();
        JObj.Add('k', 'v');
        JObj.Get('k', JTok);
        V := JTok;
        Assert.IsTrue(V.IsJsonToken(), 'Variant must report IsJsonToken=true after assigning JsonToken');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
