// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-globallanguage-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021 "Assert")
// Probe: al-runner issue 11944. A TextConst held in a Variant is read under the GlobalLanguage of the read, not of the assignment;
//   a Text made from it is not. Not measured: a conditional expression with a TextConst branch into a Variant (publishing the app
//   fails with "Failure while emitting method"), and a Label with translations.
// BC versions: 27, 28, 29

codeunit 94803 "TextConst Variant Lang Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";
        Tc: TextConst ENU = 'HelloEn', DAN = 'HejDa';
        Tc2: TextConst ENU = 'TwoEn %1', DAN = 'ToDa %1';

    [Test]
    procedure Variant_FollowsTheLanguageOfTheRead()
    var
        V: Variant;
        W: Variant;
        A: array[1] of Variant;
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        V := Tc;
        W := V;
        A[1] := Tc;
        GlobalLanguage(1030);
        Assert.AreEqual('TextConst|HejDa', Kind(V), 'assigned under 1033, read under 1030');
        Assert.AreEqual('TextConst|HejDa', Kind(W), 'Variant copy');
        Assert.AreEqual('TextConst|HejDa', Kind(A[1]), 'array element');
        Assert.AreEqual('TextConst|HejDa', Kind(Give()), 'return value');
        V := (Tc);
        GlobalLanguage(1033);
        Assert.AreEqual('TextConst|HelloEn', Kind(V), '(TextConst) assigned under 1030, read under 1033');
        V := (Tc);
        GlobalLanguage(1030);
        Assert.AreEqual('TextConst|HejDa', Kind(V), '(TextConst) assigned under 1033, read under 1030');
        GlobalLanguage(Old);
    end;

    [Test]
    procedure Argument_FollowsTheLanguageOfTheRead()
    var
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        Assert.AreEqual('TextConst|HejDa', SwitchThenKind(Tc, 1030), 'TextConst argument');
        GlobalLanguage(1033);
        Assert.AreEqual('TextConst|HejDa', SwitchThenKind((Tc), 1030), '(TextConst) argument');
        GlobalLanguage(Old);
    end;

    [Test]
    procedure TextMadeFromTextConst_KeepsItsLanguage()
    var
        V: Variant;
        W: Variant;
        X: Text;
        Old: Integer;
    begin
        Old := GlobalLanguage();
        GlobalLanguage(1033);
        X := Tc;
        V := X;
        W := Tc + '';
        GlobalLanguage(1030);
        Assert.AreEqual('Text|HelloEn', Kind(V), 'through a Text variable');
        Assert.AreEqual('Text|HelloEn', Kind(W), 'TextConst + empty');
        Assert.AreEqual('HejDa/ToDa 1', Format((Tc)) + '/' + StrSubstNo((Tc2), 1), 'Format and StrSubstNo of (TextConst)');
        GlobalLanguage(Old);
    end;

    local procedure Give(): Variant
    begin
        exit(Tc);
    end;

    local procedure SwitchThenKind(V: Variant; LanguageId: Integer): Text
    begin
        GlobalLanguage(LanguageId);
        exit(Kind(V));
    end;

    local procedure Kind(V: Variant): Text
    begin
        if V.IsTextConstant() then
            exit('TextConst|' + Format(V));
        if V.IsText() then
            exit('Text|' + Format(V));
        exit('other|' + Format(V));
    end;
}
