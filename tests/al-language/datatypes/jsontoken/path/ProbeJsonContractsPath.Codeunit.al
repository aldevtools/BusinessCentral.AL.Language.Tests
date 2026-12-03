// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-data-type
// Scope: in-scope
// Fixtures used: ALTFixtureCleanup (60019), shared Assert (60021)
// Probe: written against a real BC 27.5 service tier (en-US, UTC); every literal below is what
// that tier produced. Other BC versions were not measured.
//
// Pins what WriteTo writes (compact, keys in insertion order, the text of each value type),
// what ReadFrom does with bad input, how dates and numbers are read back, the sharing rules
// of Add, the Path of a token, and the text and code of each JSON error.
// BC versions: 27.5

codeunit 56350 "Probe Json Contracts Path"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure JsonToken_Path_IsDottedWithIndexes()
    var
        Root: JsonObject;
        Token: JsonToken;
    begin
        Initialize();
        Root.ReadFrom('{"a":{"b":[0,{"c":1}]}}');

        Root.SelectToken('a.b[1].c', Token);
        Assert.AreEqual('a.b[1].c', Token.Path(), 'deep token');

        Root.Get('a', Token);
        Token.AsObject().Get('b', Token);
        Assert.AreEqual('a.b', Token.Path(), 'array token');
    end;
}
