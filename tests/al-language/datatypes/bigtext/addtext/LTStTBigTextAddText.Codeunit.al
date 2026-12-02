// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56813 "LT StT BigText AddText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure AddTextAppend()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        Big.AddText('Hello');
        Observer.Observe('len1', Format(Big.Length()));
        Big.AddText(' World');
        Observer.Observe('len2', Format(Big.Length()));
        Big.GetSubText(T, 1);
        Observer.Observe('all', T);
        Big.AddText('');
        Observer.Observe('len-after-empty', Format(Big.Length()));
        Observer.Expect('len1', '5');
        Observer.Expect('len2', '11');
        Observer.Expect('all', 'Hello World');
        Observer.Expect('len-after-empty', '11');
        Observer.Verify();
    end;

    // Writer SN (2026-10-25, runtime hand-off refuse-json-streams "BigText.AddText position > len+1; GetSubText position > len; empty BigText GetSubText"):
    // the text and length after AddText beyond the end, and what GetSubText returns and leaves in its Text argument past the end.
    [TryFunction]
    local procedure TryAddText(var Big: BigText; Piece: Text; Pos: Integer)
    begin
        Big.AddText(Piece, Pos);
    end;

    [Test]
    procedure AddTextBeyondEnd()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        Big.AddText('abc');
        Big.AddText('x', 5);
        Big.GetSubText(T, 1);
        Observer.Observe('plus-two-text', T);
        Observer.Observe('plus-two-len', Format(Big.Length()));
        if not TryAddText(Big, 'y', 100) then
            Observer.ObserveError('far');
        Big.GetSubText(T, 1);
        Observer.Observe('far-text', T);
        Observer.Observe('far-len', Format(Big.Length()));
        Clear(Big);
        if not TryAddText(Big, 'z', 3) then
            Observer.ObserveError('empty-pos3');
        Big.GetSubText(T, 1);
        Observer.Observe('empty-pos3-text', T);
        Observer.Observe('empty-pos3-len', Format(Big.Length()));
        Observer.Expect('plus-two-text', 'abcx');
        Observer.Expect('plus-two-len', '4');
        Observer.Expect('far-text', 'abcxy');
        Observer.Expect('far-len', '5');
        Observer.Expect('empty-pos3-text', 'z');
        Observer.Expect('empty-pos3-len', '1');
        Observer.Verify();
    end;
}
