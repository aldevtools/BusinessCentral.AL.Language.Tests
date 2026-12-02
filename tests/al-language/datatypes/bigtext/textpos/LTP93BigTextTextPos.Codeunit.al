// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 29 (P93); the lead measures the facts on a local BC 29 and turns them into assertions.
// Facts: BigText.AddText with a position, GetSubText overloads, Length, TextPos
// BC versions: 29 (27 and 28 by CI)

codeunit 56322 "LT P93 BigText TextPos"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LengthAndTextPos()
    var
        Observer: Codeunit "Probe Observer";
        Big: BigText;
    begin
        Observer.Observe('len-empty', Format(Big.Length()));
        Big.AddText('Hello World Hello');
        Observer.Observe('len', Format(Big.Length()));
        Observer.Observe('pos-hello', Format(Big.TextPos('Hello')));
        Observer.Observe('pos-world', Format(Big.TextPos('World')));
        Observer.Observe('pos-lower', Format(Big.TextPos('hello')));
        Observer.Observe('pos-missing', Format(Big.TextPos('xyz')));
        Observer.Observe('pos-empty', Format(Big.TextPos('')));
        Observer.Observe('pos-space', Format(Big.TextPos(' ')));
        Observer.Observe('pos-whole', Format(Big.TextPos('Hello World Hello')));
        Observer.Observe('pos-longer', Format(Big.TextPos('Hello World Hello!')));
        Observer.Observe('pos-last-char', Format(Big.TextPos('o')));
        Big.AddText('XY', 1);
        Observer.Observe('len-after-insert', Format(Big.Length()));
        Observer.Observe('pos-after-insert', Format(Big.TextPos('Hello')));
        Observer.Observe('pos-inserted', Format(Big.TextPos('XY')));
        Observer.Expect('len-empty', '0');
        Observer.Expect('len', '17');
        Observer.Expect('pos-hello', '1');
        Observer.Expect('pos-world', '7');
        Observer.Expect('pos-lower', '0');
        Observer.Expect('pos-missing', '0');
        Observer.Expect('pos-empty', '0');
        Observer.Expect('pos-space', '6');
        Observer.Expect('pos-whole', '1');
        Observer.Expect('pos-longer', '0');
        Observer.Expect('pos-last-char', '5');
        Observer.Expect('len-after-insert', '19');
        Observer.Expect('pos-after-insert', '3');
        Observer.Expect('pos-inserted', '1');
        Observer.Verify();
    end;
}
