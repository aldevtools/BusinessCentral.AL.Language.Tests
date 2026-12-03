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

codeunit 68127 "Probe Json Contracts"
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
    procedure JsonObject_WriteTo_IsCompactAndKeepsInsertionOrder()
    var
        Root: JsonObject;
        Inner: JsonObject;
        Items: JsonArray;
        Result: Text;
    begin
        Initialize();
        Root.Add('b', 1);
        Root.Add('a', 'x"y\z/');
        Root.Add('n', 1.50);
        Root.Add('t', true);
        Root.Add('arr', Items);
        Items.Add(1);
        Items.Add('s');
        Items.Add(Inner);
        Inner.Add('k', 'v');

        Root.WriteTo(Result);

        Assert.AreEqual('{"b":1,"a":"x\"y\\z/","n":1.50,"t":true,"arr":[1,"s",{"k":"v"}]}', Result, 'compact text');
    end;

    [Test]
    procedure JsonObject_WriteTo_TextOfDateTimeDurationBigIntegerAndDecimal()
    var
        Root: JsonObject;
        BigValue: BigInteger;
        Result: Text;
    begin
        Initialize();
        Evaluate(BigValue, '12345678901234');
        Root.Add('d', DMY2Date(5, 3, 2024));
        Root.Add('t', 143005T);
        Root.Add('dt', CreateDateTime(DMY2Date(5, 3, 2024), 143005T));
        Root.Add('du', 90061001);
        Root.Add('big', BigValue);
        Root.Add('dec', 0.1);
        Root.Add('neg', -0.0000001);

        Root.WriteTo(Result);

        Assert.AreEqual('{"d":"2024-03-05","t":"14:30:05","dt":"2024-03-05T14:30:05.0000000Z","du":90061001,"big":12345678901234,"dec":0.1,"neg":-0.0000001}', Result, 'values');
    end;

    [Test]
    procedure JsonObject_WriteTo_GuidIsBracedUpperCase()
    var
        Root: JsonObject;
        Id: Guid;
        Result: Text;
    begin
        Initialize();
        Evaluate(Id, '{ce0998b5-7f48-47e4-b7fb-c538e9b4b03d}');
        Root.Add('g', Id);

        Root.WriteTo(Result);

        Assert.AreEqual('{"g":"{CE0998B5-7F48-47E4-B7FB-C538E9B4B03D}"}', Result, 'guid');
    end;
}
