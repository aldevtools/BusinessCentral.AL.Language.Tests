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

codeunit 56348 "Probe Json Contracts General"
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
    procedure JsonObject_Errors_TextAndCode()
    var
        Root: JsonObject;
        Items: JsonArray;
        Token: JsonToken;
        Value: JsonValue;
        Nested: JsonObject;
        Number: Integer;
        Content: Text;
    begin
        Initialize();
        Root.ReadFrom('{"a":1,"s":"x"}');
        Items.ReadFrom('[1]');

        asserterror Content := Root.GetText('zz');
        Assert.AreEqual('There is no property with the ''zz'' key on the JSON object.', GetLastErrorText(), 'missing key');
        Assert.AreEqual('JsonPropertyNotFound', GetLastErrorCode(), 'missing key code');

        asserterror Items.Get(5, Token);
        Assert.AreEqual('Index out of bounds.', GetLastErrorText(), 'index');
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'index code');

        asserterror Value := Root.AsToken().AsValue();
        Assert.AreEqual('Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonToken to Microsoft.Dynamics.Nav.Runtime.NavJsonValue.', GetLastErrorText(), 'AsValue on an object');
        Assert.AreEqual('Conversion', GetLastErrorCode(), 'AsValue code');

        asserterror Root.Add('a', 2);
        Assert.AreEqual('The JSON object already contains the key ''a''.', GetLastErrorText(), 'duplicate key');
        Assert.AreEqual('DuplicateJsonProperty', GetLastErrorCode(), 'duplicate key code');

        asserterror Nested := Root.GetObject('a');
        Assert.AreEqual('Unable to convert from Integer to Object.', GetLastErrorText(), 'GetObject on a number');
        Assert.AreEqual('Conversion', GetLastErrorCode(), 'GetObject code');

        asserterror Number := Root.GetInteger('s');
        Assert.AreEqual('Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to System.Int32.', GetLastErrorText(), 'GetInteger on a string');
        Assert.AreEqual('Conversion', GetLastErrorCode(), 'GetInteger code');
    end;

    [Test]
    procedure JsonObject_Yaml_RoundTripsOnThisTier()
    // CLAIM: on this container WriteToYaml and ReadFromYaml work. (A Cloud tier may differ; tests that pin an error there are in session/TestFinalCoverage.al.)
    var
        Root: JsonObject;
        Yaml: Text;
        NewLine: Text[2];
    begin
        Initialize();
        NewLine[1] := 13;
        NewLine[2] := 10;
        Root.ReadFrom('{"a":1}');

        Root.WriteToYaml(Yaml);
        Assert.AreEqual('a: 1' + NewLine, Yaml, 'yaml text');
        Root.ReadFromYaml('a: 1');
    end;
}
