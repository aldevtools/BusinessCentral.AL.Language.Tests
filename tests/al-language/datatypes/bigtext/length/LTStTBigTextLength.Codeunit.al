// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56815 "LT StT BigText Length"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rep(Piece: Text; Times: Integer): Text
    var
        i: Integer;
        R: Text;
    begin
        for i := 1 to Times do
            R += Piece;
        exit(R);
    end;

    [Test]
    procedure LengthLargeText()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
        N: Integer;
    begin
        Big.AddText(Rep('0123456789', 5000));
        Observer.Observe('len1', Format(Big.Length()));
        Big.AddText(Rep('ab', 20000));
        Observer.Observe('len2', Format(Big.Length()));
        N := Big.GetSubText(T, 49999, 4);
        Observer.Observe('n', Format(N));
        Observer.Observe('around-join', T);
        Observer.Observe('textpos-ab', Format(Big.TextPos('ab')));
        Observer.Observe('textpos-9a', Format(Big.TextPos('9ab')));
        Observer.Expect('len1', '50000');
        Observer.Expect('len2', '90000');
        Observer.Expect('n', '4');
        Observer.Expect('around-join', '89ab');
        Observer.Expect('textpos-ab', '50001');
        Observer.Expect('textpos-9a', '50000');
        Observer.Verify();
    end;
}
