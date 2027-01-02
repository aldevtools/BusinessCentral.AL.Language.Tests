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
        TcEnu: TextConst ENU = 'OnlyEn';

    [Test]
    procedure NoAttributeProcedure_Assignment_KeepsTextConstant()
    begin
        AssignInNoAttributeProcedure();
    end;

    [Test]
    procedure NoAttributeProcedure_OtherPlaces_KeepTextConstant()
    begin
        PlacesInNoAttributeProcedure();
    end;

    [Test]
    procedure NoAttributeProcedure_ReadsOfTheVariant()
    begin
        ReadsInNoAttributeProcedure();
    end;

    [Test]
    procedure PublicNoAttributeProcedure_Assignment_KeepsTextConstant()
    begin
        PublicAssignInNoAttributeProcedure();
    end;

    procedure PublicAssignInNoAttributeProcedure()
    var
        V: Variant;
    begin
        V := Lbl;
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), 'Label');
        V := TcEnu;
        Assert.AreEqual('TextConst|OnlyEn', Kind(V), 'TextConst, one language');
        V := Tc;
        Assert.AreEqual('TextConst|HelloEn', Kind(V), 'TextConst, two languages');
    end;

    local procedure AssignInNoAttributeProcedure()
    var
        V: Variant;
        LocalLbl: Label 'LocalLbl';
        LocalTcEnu: TextConst ENU = 'LocalOnlyEn';
        LocalTc: TextConst ENU = 'LocalEn', DAN = 'LocalDa';
    begin
        V := Lbl;
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), 'global Label');
        V := (Lbl);
        Assert.AreEqual('TextConst|HelloLbl', Kind(V), '(global Label)');
        V := TcEnu;
        Assert.AreEqual('TextConst|OnlyEn', Kind(V), 'global TextConst, one language');
        V := (TcEnu);
        Assert.AreEqual('TextConst|OnlyEn', Kind(V), '(global TextConst, one language)');
        V := Tc;
        Assert.AreEqual('TextConst|HelloEn', Kind(V), 'global TextConst, two languages');
        V := (Tc);
        Assert.AreEqual('TextConst|HelloEn', Kind(V), '(global TextConst, two languages)');
        V := LocalLbl;
        Assert.AreEqual('TextConst|LocalLbl', Kind(V), 'local Label');
        V := (LocalLbl);
        Assert.AreEqual('TextConst|LocalLbl', Kind(V), '(local Label)');
        V := LocalTcEnu;
        Assert.AreEqual('TextConst|LocalOnlyEn', Kind(V), 'local TextConst, one language');
        V := (LocalTcEnu);
        Assert.AreEqual('TextConst|LocalOnlyEn', Kind(V), '(local TextConst, one language)');
        V := LocalTc;
        Assert.AreEqual('TextConst|LocalEn', Kind(V), 'local TextConst, two languages');
        V := (LocalTc);
        Assert.AreEqual('TextConst|LocalEn', Kind(V), '(local TextConst, two languages)');
    end;

    local procedure PlacesInNoAttributeProcedure()
    var
        Events: Codeunit "Label In Variant Paren Events";
        A: array[2] of Variant;
        Seen: Text;
    begin
        Assert.AreEqual('TextConst|HelloLbl', Kind(Give(3)), 'exit(Label)');
        Assert.AreEqual('TextConst|HelloLbl', Kind(Give(1)), 'exit((Label))');
        Assert.AreEqual('TextConst|HelloEn', Kind(Give(2)), 'exit((TextConst))');
        Assert.AreEqual('TextConst|HelloLbl', Kind(GiveNamed()), 'named return := (Label)');
        A[1] := Lbl;
        Assert.AreEqual('TextConst|HelloLbl', Kind(A[1]), 'array element := Label');
        A[1] := (Lbl);
        Assert.AreEqual('TextConst|HelloLbl', Kind(A[1]), 'array element := (Label)');
        A[1] := Tc;
        Assert.AreEqual('TextConst|HelloEn', Kind(A[1]), 'array element := TextConst');
        Assert.AreEqual('TextConst|HelloLbl', Kind(Lbl), 'argument Label');
        Assert.AreEqual('TextConst|HelloLbl', Kind((Lbl)), 'argument (Label)');
        Assert.AreEqual('TextConst|OnlyEn', Kind(TcEnu), 'argument TextConst, one language');
        Assert.AreEqual('TextConst|HelloEn', Kind(Tc), 'argument TextConst, two languages');
        Events.OnKind(Lbl, Seen);
        Assert.AreEqual('TextConst|HelloLbl', Seen, 'event argument Label');
        Seen := '';
        Events.OnKind((Lbl), Seen);
        Assert.AreEqual('TextConst|HelloLbl', Seen, 'event argument (Label)');
        Seen := '';
        Events.OnKind(Tc, Seen);
        Assert.AreEqual('TextConst|HelloEn', Seen, 'event argument TextConst');
    end;

    local procedure ReadsInNoAttributeProcedure()
    var
        V: Variant;
        W: Variant;
        T: Text;
        OldLanguage: Integer;
    begin
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        V := Lbl;
        T := V;
        Assert.AreEqual('HelloLbl', T, 'Label: Text := V');
        Assert.AreEqual(8, StrLen(V), 'Label: StrLen');
        Assert.AreEqual('Hello', Format(V, 5), 'Label: Format with a length');
        W := V;
        Assert.AreEqual('TextConst|HelloLbl', Kind(W), 'Label: copy of the Variant');
        V := TcEnu;
        T := V;
        Assert.AreEqual('OnlyEn', T, 'TextConst, one language: Text := V');
        Assert.AreEqual(6, StrLen(V), 'TextConst, one language: StrLen');
        V := Tc;
        GlobalLanguage(1030);
        Assert.AreEqual('TextConst|HejDa', Kind(V), 'TextConst, two languages: read under 1030');
        T := V;
        Assert.AreEqual('HejDa', T, 'TextConst, two languages: Text := V under 1030');
        GlobalLanguage(OldLanguage);
    end;

    [Test]
    procedure OtherCodeunit_NoAttributeProcedure_KeepsTextConstant()
    var
        Other: Codeunit "Label In Variant Normal";
    begin
        Assert.AreEqual(
          'TextConst|OtherUnitLbl;TextConst|OtherUnitLbl;TextConst|OtherUnitEn;TextConst|OtherUnitEn',
          Other.Kinds(), 'Label, (Label), TextConst, (TextConst) in a codeunit without Subtype = Test');
    end;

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

codeunit 94806 "Label In Variant Normal"
{
    var
        Lbl: Label 'OtherUnitLbl';
        Tc: TextConst ENU = 'OtherUnitEn';

    procedure Kinds(): Text
    begin
        exit(KindsInLocalProcedure());
    end;

    local procedure KindsInLocalProcedure() Result: Text
    var
        V: Variant;
    begin
        V := Lbl;
        Result := Kind(V);
        V := (Lbl);
        Result += ';' + Kind(V);
        V := Tc;
        Result += ';' + Kind(V);
        V := (Tc);
        Result += ';' + Kind(V);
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
