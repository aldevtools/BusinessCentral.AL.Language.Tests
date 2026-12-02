// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 71965 "LT TextConst Direct Search"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        TcOne: TextConst ENU = 'Hello, World; hello';
        TcTwo: TextConst ENU = 'Hello, World; hello', DEU = 'Hallo, Welt; hallo';
        TcEmpty: TextConst ENU = '';

    [Test]
    procedure P193_Contains_Starts_Ends()
    var
        Observer: Codeunit "Probe Observer";
        Txt: Text;
        TxtTwo: Text;
    begin
        Txt := TcOne;
        TxtTwo := TcTwo;
        Observer.Observe('contains_tc', Format(TcOne.Contains('World')));
        Observer.Observe('contains_txt', Format(Txt.Contains('World')));
        Observer.Observe('contains_two_tc', Format(TcTwo.Contains('World')));
        Observer.Observe('contains_two_txt', Format(TxtTwo.Contains('World')));
        Observer.Observe('contains_case_tc', Format(TcOne.Contains('WORLD')));
        Observer.Observe('contains_case_txt', Format(Txt.Contains('WORLD')));
        Observer.Observe('contains_empty_tc', Format(TcOne.Contains('')));
        Observer.Observe('contains_empty_txt', Format(Txt.Contains('')));
        Observer.Observe('contains_empty_src_tc', Format(TcEmpty.Contains('a')));
        Observer.Observe('starts_tc', Format(TcOne.StartsWith('Hello')));
        Observer.Observe('starts_txt', Format(Txt.StartsWith('Hello')));
        Observer.Observe('starts_two_tc', Format(TcTwo.StartsWith('Hello')));
        Observer.Observe('starts_empty_tc', Format(TcOne.StartsWith('')));
        Observer.Observe('starts_empty_txt', Format(Txt.StartsWith('')));
        Observer.Observe('starts_case_tc', Format(TcOne.StartsWith('hello')));
        Observer.Observe('ends_tc', Format(TcOne.EndsWith('hello')));
        Observer.Observe('ends_txt', Format(Txt.EndsWith('hello')));
        Observer.Observe('ends_two_tc', Format(TcTwo.EndsWith('hello')));
        Observer.Observe('ends_empty_tc', Format(TcOne.EndsWith('')));
        Observer.Observe('ends_empty_txt', Format(Txt.EndsWith('')));
        Observer.Observe('ends_case_tc', Format(TcOne.EndsWith('HELLO')));
        Observer.Observe('ends_empty_src_tc', Format(TcEmpty.EndsWith('')));
        Observer.Expect('contains_tc', 'Yes');
        Observer.Expect('contains_txt', 'Yes');
        Observer.Expect('contains_two_tc', 'Yes');
        Observer.Expect('contains_two_txt', 'Yes');
        Observer.Expect('contains_case_tc', 'No');
        Observer.Expect('contains_case_txt', 'No');
        Observer.Expect('contains_empty_tc', 'Yes');
        Observer.Expect('contains_empty_txt', 'Yes');
        Observer.Expect('contains_empty_src_tc', 'No');
        Observer.Expect('starts_tc', 'Yes');
        Observer.Expect('starts_txt', 'Yes');
        Observer.Expect('starts_two_tc', 'Yes');
        Observer.Expect('starts_empty_tc', 'Yes');
        Observer.Expect('starts_empty_txt', 'Yes');
        Observer.Expect('starts_case_tc', 'No');
        Observer.Expect('ends_tc', 'Yes');
        Observer.Expect('ends_txt', 'Yes');
        Observer.Expect('ends_two_tc', 'Yes');
        Observer.Expect('ends_empty_tc', 'Yes');
        Observer.Expect('ends_empty_txt', 'Yes');
        Observer.Expect('ends_case_tc', 'No');
        Observer.Expect('ends_empty_src_tc', 'Yes');
        Observer.Verify();
    end;
}
