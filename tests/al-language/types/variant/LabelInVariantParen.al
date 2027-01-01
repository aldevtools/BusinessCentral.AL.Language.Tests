// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-istextconstant-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021 "Assert"); event publisher codeunit 94802 (this file)
// Probe: al-runner issue 11944. The kind of a Label or TextConst that reaches a Variant through parentheses, a return value, an event
//   parameter, an array element, a Variant copy, and through Text values (concatenation, List, Dictionary).
// BC versions: 27, 28, 29

codeunit 94801 "Label In Variant Paren Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";
        Lbl: Label 'HelloLbl';
        Lbl2: Label 'OtherLbl';
        Tc: TextConst ENU = 'HelloEn', DAN = 'HejDa';

    [Test]
    procedure Parentheses_Assignment_KeepsTextConstant()
    var
        V: Variant;
    begin
        V := (Lbl);
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), '(Label)');
        V := ((Lbl));
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), '((Label))');
        V := (Tc);
        Assert.AreEqual('TextConst|HelloEn', Kind(V), '(TextConst)');
        V := ((Tc));
        Assert.AreEqual('TextConst|HelloEn', Kind(V), '((TextConst))');
        V := (('lit'));
        Assert.AreEqual('Text|lit', Kind(V), '((literal))');
    end;

    [Test]
    procedure Parentheses_Argument_KeepsTextConstant()
    begin
        Assert.AreEqual('TextConst|HelloLbl', Kind((Lbl)), '(Label)');
        Assert.AreEqual('TextConst|HelloLbl', Kind(((Lbl))), '((Label))');
        Assert.AreEqual('TextConst|HelloEn', Kind((Tc)), '(TextConst)');
        Assert.AreEqual('Text|lit', Kind(('lit')), '(literal)');
    end;

    [Test]
    procedure ReturnValue_KeepsTextConstant()
    begin
        Assert.AreEqual('TextConst|HelloLbl', Kind(Give(1)), 'exit((Label))');
        Assert.AreEqual('TextConst|HelloEn', Kind(Give(2)), 'exit((TextConst))');
        Assert.AreEqual('TextConst|HelloLbl', Kind(Give(3)), 'exit(Label)');
        Assert.AreEqual('TextConst|HelloLbl', Kind(GiveNamed()), 'named return := (Label)');
        Assert.AreEqual('Text|HelloLbl', Kind(GiveText()), 'Text return value of (Label)');
    end;

    [Test]
    procedure ConditionalExpression_LabelBranches_KeepsTextConstant()
    var
        V: Variant;
        T: Boolean;
    begin
        T := true;
        V := T ? (Lbl) : (Lbl2);
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), 'T ? (Label) : (Label)');
        V := (T ? Lbl : Lbl2);
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), '(T ? Label : Label)');
        V := ((T ? Lbl : 'x'));
        Assert.AreEqual('Text|HelloLbl', Kind(V), '((T ? Label : literal))');
        T := false;
        Assert.AreEqual('TextConst|OtherLbl', Kind((T ? Lbl : Lbl2)), 'argument (T ? Label : Label)');
    end;

    [Test]
    procedure EventParameter_KeepsTextConstant()
    var
        Events: Codeunit "Label In Variant Paren Events";
        Seen: Text;
    begin
        Events.OnKind(Lbl, Seen);
        Assert.AreEqual('TextConst|HelloLbl', Seen, 'Label');
        Seen := '';
        Events.OnKind((Lbl), Seen);
        Assert.AreEqual('TextConst|HelloLbl', Seen, '(Label)');
    end;

    [Test]
    procedure EventParameter_TextConstAndLiteral()
    var
        Events: Codeunit "Label In Variant Paren Events";
        Seen: Text;
    begin
        Events.OnKind(Tc, Seen);
        Assert.AreEqual('TextConst|HelloEn', Seen, 'TextConst');
        Seen := '';
        Events.OnKind((Tc), Seen);
        Assert.AreEqual('TextConst|HelloEn', Seen, '(TextConst)');
        Seen := '';
        Events.OnKind('lit', Seen);
        Assert.AreEqual('Text|lit', Seen, 'literal');
    end;

    [Test]
    procedure ArrayElementAndVariantCopy_KeepTextConstant()
    var
        A: array[2] of Variant;
        V: Variant;
        W: Variant;
    begin
        A[1] := Lbl;
        A[2] := (Lbl);
        Assert.AreEqual('TextConst|HelloLbl', Kind(A[1]), 'array element := Label');
        Assert.AreEqual('TextConst|HelloLbl', Kind(A[2]), 'array element := (Label)');
        V := (Lbl);
        W := V;
        Assert.AreEqual('TextConst|HelloLbl', Kind(W), 'Variant copy');
    end;

    [Test]
    procedure TextValues_GiveText()
    var
        V: Variant;
        X: Text;
        L: List of [Text];
        D: Dictionary of [Integer, Text];
    begin
        V := Lbl + '';
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'Label + empty');
        V := '' + Lbl;
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'empty + Label');
        V := (Lbl) + (Lbl2);
        Assert.AreEqual('Text|HelloLblOtherLbl', Kind(V), '(Label) + (Label)');
        V := Tc + '';
        Assert.AreEqual('Text|HelloEn', Kind(V), 'TextConst + empty');
        X := (Lbl);
        V := X;
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'through a Text variable');
        V := CopyStr(Lbl, 1);
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'CopyStr');
        V := StrSubstNo(Lbl);
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'StrSubstNo');
        L.Add(Lbl);
        V := L.Get(1);
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'List of [Text] element');
        D.Add(1, Lbl);
        V := D.Get(1);
        Assert.AreEqual('Text|HelloLbl', Kind(V), 'Dictionary of Text value');
    end;

    local procedure Kind(V: Variant): Text
    begin
        if V.IsTextConstant() then
            exit('TextConst|' + Format(V));
        if V.IsText() then
            exit('Text|' + Format(V));
        exit('other|' + Format(V));
    end;

    local procedure Give(Which: Integer): Variant
    begin
        case Which of
            1:
                exit((Lbl));
            2:
                exit((Tc));
        end;
        exit(Lbl);
    end;

    local procedure GiveNamed() R: Variant
    begin
        R := (Lbl);
    end;

    local procedure GiveText(): Text
    begin
        exit((Lbl));
    end;
}

codeunit 94802 "Label In Variant Paren Events"
{
    [IntegrationEvent(false, false)]
    procedure OnKind(V: Variant; var Seen: Text)
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Label In Variant Paren Events", 'OnKind', '', false, false)]
    local procedure HandleKind(V: Variant; var Seen: Text)
    begin
        if V.IsTextConstant() then
            Seen := 'TextConst|' + Format(V)
        else
            if V.IsText() then
                Seen := 'Text|' + Format(V)
            else
                Seen := 'other|' + Format(V);
    end;
}
