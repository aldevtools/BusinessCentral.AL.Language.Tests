// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-properties
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Facts: what the table-field properties NotBlank, Numeric, MinValue/MaxValue, ExtendedDatatype, ClosingDates, BlankZero, BlankNumbers, DecimalPlaces and OptionCaption do to
// validation, Format and Evaluate of the field values on an own table.

codeunit 56459 "LT P119 Table ExtendedDatatype"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure P119_ExtendedDatatype()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P119 Row";
        Back: Record "LT P119 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Observer.Observe('phone-ok', Format(TryPhone(Row, 'abc def')));
        Observer.Observe('phone', Row.Phone);
        Observer.Observe('mail-bad-ok', Format(TryMail(Row, 'not an email')));
        Observer.ObserveError('mail-bad');
        Observer.Observe('mail', Row.Mail);
        Observer.Observe('mail-good-ok', Format(TryMail(Row, 'a@b.example')));
        Observer.Observe('link-ok', Format(TryLink(Row, 'not a url')));
        Observer.Observe('link', Row.Link);
        Observer.Observe('ratio-ok', Format(TryRatio(Row, 250.5)));
        Observer.Observe('ratio', Format(Row.RatioVal));
        Row.Secret := 'top secret';
        Observer.Observe('secret', Row.Secret);
        Row.Insert();
        Back.Get(1);
        Observer.Observe('back-phone', Back.Phone);
        Observer.Observe('back-secret', Back.Secret);
        Observer.Observe('back-ratio', Format(Back.RatioVal));
        Observer.Expect('phone-ok', 'Yes');
        Observer.Expect('phone', 'abc def');
        Observer.Expect('mail-bad-ok', 'Yes');
        Observer.Expect('mail-bad|text', '');
        Observer.Expect('mail-bad|code', '');
        Observer.Expect('mail', 'not an email');
        Observer.Expect('mail-good-ok', 'Yes');
        Observer.Expect('link-ok', 'Yes');
        Observer.Expect('link', 'not a url');
        Observer.Expect('ratio-ok', 'Yes');
        Observer.Expect('ratio', '250.5');
        Observer.Expect('secret', 'top secret');
        Observer.Expect('back-phone', 'abc def');
        Observer.Expect('back-secret', 'top secret');
        Observer.Expect('back-ratio', '250.5');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryPhone(var Row: Record "LT P119 Row"; V: Text[30])
    begin
        Row.Validate(Phone, V);
    end;

    [TryFunction]
    local procedure TryMail(var Row: Record "LT P119 Row"; V: Text[80])
    begin
        Row.Validate(Mail, V);
    end;

    [TryFunction]
    local procedure TryLink(var Row: Record "LT P119 Row"; V: Text[100])
    begin
        Row.Validate(Link, V);
    end;

    [TryFunction]
    local procedure TryRatio(var Row: Record "LT P119 Row"; V: Decimal)
    begin
        Row.Validate(RatioVal, V);
    end;
}
