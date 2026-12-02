// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonvalue/jsonvalue-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 72504
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56340 "LT JsT Value Setters AsToken"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ValueAsToken()
    var
        V: JsonValue;
        T: JsonToken;
        Txt: Text;
    begin
        V.SetValue('x');
        T := V.AsToken();
        Observer.Observe('isvalue', Format(T.IsValue()));
        T.WriteTo(Txt);
        Observer.Observe('text', Txt);
        Observer.Observe('path', V.Path());
        Observer.Observe('clone', V.Clone().AsValue().AsText());
        Observer.Observe('format', Format(V));
        V.SetValue(12.50);
        Observer.Observe('format_dec', Format(V));
        V.SetValue(true);
        Observer.Observe('format_bool', Format(V));
        Observer.Expect('isvalue', 'Yes');
        Observer.Expect('text', '"x"');
        Observer.Expect('path', '');
        Observer.Expect('clone', 'x');
        Observer.Expect('format', '"x"');
        Observer.Expect('format_dec', '12.50');
        Observer.Expect('format_bool', 'true');
        Observer.Verify();
    end;
}
