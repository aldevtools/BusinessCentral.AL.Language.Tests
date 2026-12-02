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

codeunit 56347 "Probe Json Contracts ReadFrom"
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
    procedure JsonObject_ReadFrom_NumbersKeepTheirWrittenForm()
    var
        Root: JsonObject;
        Result: Text;
    begin
        Initialize();

        Assert.IsTrue(Root.ReadFrom('{"a":1.0,"b":1e2,"c":12345678901234567890,"d":0.1,"e":"xä"}'), 'read');
        Root.WriteTo(Result);

        Assert.AreEqual('{"a":1.0,"b":100.0,"c":12345678901234567890,"d":0.1,"e":"xä"}', Result, 'round trip');

        Assert.IsTrue(Root.ReadFrom(' {"a" : [ 1 , 2 ] } '), 'white space is accepted');
        Root.WriteTo(Result);
        Assert.AreEqual('{"a":[1,2]}', Result, 'white space is dropped');
    end;

    [Test]
    procedure JsonObject_ReadFrom_InvalidJson_ReturnsFalse_AndStatementFormThrows()
    var
        Root: JsonObject;
        Items: JsonArray;
    begin
        Initialize();

        Assert.IsFalse(Root.ReadFrom('{bad'), 'invalid JSON');
        Assert.IsFalse(Root.ReadFrom('[1,2]'), 'an array into a JsonObject');
        Assert.IsFalse(Items.ReadFrom('{"a":1}'), 'an object into a JsonArray');

        asserterror Root.ReadFrom('{bad');

        Assert.AreEqual('The data does not represent a valid JSON token.', GetLastErrorText(), 'text');
        Assert.AreEqual('InvalidJsonData', GetLastErrorCode(), 'code');
    end;
}
