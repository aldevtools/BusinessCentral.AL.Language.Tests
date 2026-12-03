// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonobject/jsonobject-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 74414
// Probe: written against BC 29 (runtime 16); P88; the values are measured later on a local BC 29 service tier.
// Facts: UNSURE the members exist: JsonObject.GetChar, JsonObject.Values
// BC versions: 29

codeunit 56372 "LT P88 Object GetChar V Values"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Object_Values()
    var
        O: JsonObject;
        L: List of [JsonToken];
        T: JsonToken;
        Txt: Text;
        R: Text;
    begin
        L := O.Values();
        Observer.Observe('values_empty_count', Format(L.Count()));
        O.Add('a', 1);
        O.Add('b', 'two');
        O.Add('c', true);
        L := O.Values();
        Observer.Observe('values_count', Format(L.Count()));
        foreach T in L do begin
            T.WriteTo(Txt);
            R += Txt + ';';
        end;
        Observer.Observe('values', R);
        Observer.Expect('values_empty_count', '0');
        Observer.Expect('values_count', '3');
        Observer.Expect('values', '1;"two";true;');
        Observer.Verify();
    end;
}
