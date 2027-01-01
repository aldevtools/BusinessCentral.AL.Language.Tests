// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-control-addin-object
// Scope: in-scope
// Fixtures used: page 90230 "LT CQN Card" and its extension, page 90232 "LT CQN Args Card" (CqnAddinFixtures.al) and
// page 90233 "LT CQN Kinds Card" (CqnKindsFixtures.al).
// Probe: the error of a control add-in call shows the usercontrol's metadata name, not its declared name: a space or a double
// quote is _, another ASCII character that is no letter, digit or _ is a and its code, a leading digit gets _ in front, and
// other characters follow their Unicode general category (CQN_Kinds* tests) (al-runner issue 12765).
// BC versions: 27, 28, 29

codeunit 90232 "LT CQN Tests"
{
    Subtype = Test;

    [Test]
    procedure CQN_Hyphen()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Hyphen.Invoke();
        Check('CQNa45Ctl');
    end;

    [Test]
    procedure CQN_AsciiPunctuationLow()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.AsciiLow.Invoke();
        Check('N1a33a35a36a37a38a39a40a41a42a43a44a45a46a47');
    end;

    [Test]
    procedure CQN_AsciiPunctuationHigh()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.AsciiHigh.Invoke();
        Check('N2a58a59a60a61a62a63a64a91a92a93a94_a96a123a124a125a126');
    end;

    [Test]
    procedure CQN_LeadingDigit()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.LeadingDigit.Invoke();
        Check('_5N_x');
    end;

    [Test]
    procedure CQN_HyphenOtherCaseShowsDeclaredName()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.HyphenOtherCase.Invoke();
        Check('CQNa45Ctl');
    end;

    [Test]
    procedure CQN_Dot()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Dot.Invoke();
        Check('CQNa46Ctl');
    end;

    [Test]
    procedure CQN_Semicolon()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Semicolon.Invoke();
        Check('CQNa59Ctl');
    end;

    [Test]
    procedure CQN_DoubledQuote()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.DoubledQuote.Invoke();
        Check('CQN__Q__Ctl');
    end;

    [Test]
    procedure CQN_Punctuation()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.Punctuation.Invoke();
        Check('CQN_a40a371a41_a47a38a60xa62');
    end;

    [Test]
    procedure CQN_NonAscii()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.NonAscii.Invoke();
        Check('CQN_Ctl_é');
    end;

    [Test]
    procedure CQN_PageExtensionUserControl()
    var
        TP: TestPage "LT CQN Card";
    begin
        TP.OpenEdit();
        asserterror TP.ExtHyphen.Invoke();
        Check('CQNa45Ext_Ctl');
    end;

    [Test]
    procedure CQN_CharacterKinds()
    begin
        CheckArgsCard(11, 'CQNa45Ⅻ', 0);
        CheckArgsCard(12, 'CQNa45काु', 0);
        CheckArgsCard(13, 'CQNa45q̇', 0);
        CheckArgsCard(14, 'CQNa45a55360a56320', 0);
        CheckArgsCard(15, 'CQNa45٣', 0);
        CheckArgsCard(16, '_٣a45CQN', 0);
    end;

    [Test]
    procedure CQN_SymbolsAndNumbers()
    begin
        CheckArgsCard(17, 'CQNa45a178a189a8364a8211a183', 0);
    end;

    [Test]
    procedure CQN_ArgumentProcedureNoParentheses()
    begin
        CheckArgsCard(1, 'CQNa45Ctl', 1);
    end;

    [Test]
    procedure CQN_ArgumentProcedureWithParentheses()
    begin
        CheckArgsCard(2, 'CQNa45Ctl', 1);
    end;

    [Test]
    procedure CQN_ArgumentErrorComesFirst()
    var
        P: Page "LT CQN Args Card";
        Which: Integer;
    begin
        for Which := 3 to 4 do begin
            asserterror P.Call(Which);
#if BC28PLUS
            if GetLastErrorText() <> 'CQN BOOM' then
                Error('call %1 text [%2]', Which, GetLastErrorText());
#endif
        end;
    end;

    // Kinds page, one character inside the name: in the basic plane a letter, a letter number, a nonspacing or spacing mark,
    // a decimal digit, a connector punctuation or a format character stays; every other character is a and its code, and a
    // character outside the basic plane is a and the code of each of its two UTF-16 units.
    [Test]
    procedure CQN_KindsInside()
    begin
        CheckKind(1, 'i01Øz');
        CheckKind(2, 'i02a55349a56320z');
        CheckKind(3, 'i03éz');
        CheckKind(4, 'i04a55349a56346z');
        CheckKind(5, 'i05ǅz');
        CheckKind(6, 'i06ʰz');
        CheckKind(7, 'i07a55322a57152z');
        CheckKind(8, 'i08中z');
        CheckKind(9, 'i09a55360a56320z');
        CheckKind(10, 'i10̇z');
        CheckKind(11, 'i11a55296a56829z');
        CheckKind(12, 'i12ाz');
        CheckKind(13, 'i13a55300a56320z');
        CheckKind(14, 'i14a8413z');
        CheckKind(15, 'i15٣z');
        CheckKind(16, 'i16a55349a57294z');
        CheckKind(17, 'i17Ⅻz');
        CheckKind(18, 'i18a55296a56640z');
        CheckKind(19, 'i19a178z');
        CheckKind(20, 'i20a55296a56583z');
        CheckKind(21, 'i21‿z');
        CheckKind(22, 'i22a8211z');
        CheckKind(23, 'i23a55299a57005z');
        CheckKind(24, 'i24a65288z');
        CheckKind(25, 'i25a65289z');
        CheckKind(26, 'i26a171z');
        CheckKind(27, 'i27a187z');
        CheckKind(28, 'i28a183z');
        CheckKind(29, 'i29a55296a56576z');
        CheckKind(30, 'i30a177z');
        CheckKind(31, 'i31a55349a57025z');
        CheckKind(32, 'i32a8364z');
        CheckKind(33, 'i33a55303a57309z');
        CheckKind(34, 'i34a708z');
        CheckKind(35, 'i35a55356a57339z');
        CheckKind(36, 'i36a169z');
        CheckKind(37, 'i37a55357a56832z');
        CheckKind(38, 'i38a12288z');
        CheckKind(39, 'i39­z');
        CheckKind(40, 'i40a55348a56691z');
    end;

    // The same characters first: a nonspacing or spacing mark, a decimal digit, a connector punctuation and a format
    // character of the basic plane stay with _ in front; a letter and a letter number stay; a coded character starts with a.
    [Test]
    procedure CQN_KindsFirst()
    begin
        CheckKind(41, 'Øf01');
        CheckKind(42, 'a55349a56320f02');
        CheckKind(43, 'éf03');
        CheckKind(44, 'a55349a56346f04');
        CheckKind(45, 'ǅf05');
        CheckKind(46, 'ʰf06');
        CheckKind(47, 'a55322a57152f07');
        CheckKind(48, '中f08');
        CheckKind(49, 'a55360a56320f09');
        CheckKind(50, '_̇f10');
        CheckKind(51, 'a55296a56829f11');
        CheckKind(52, '_ाf12');
        CheckKind(53, 'a55300a56320f13');
        CheckKind(54, 'a8413f14');
        CheckKind(55, '_٣f15');
        CheckKind(56, 'a55349a57294f16');
        CheckKind(57, 'Ⅻf17');
        CheckKind(58, 'a55296a56640f18');
        CheckKind(59, 'a178f19');
        CheckKind(60, 'a55296a56583f20');
        CheckKind(61, '_‿f21');
        CheckKind(62, 'a8211f22');
        CheckKind(63, 'a55299a57005f23');
        CheckKind(64, 'a65288f24');
        CheckKind(65, 'a65289f25');
        CheckKind(66, 'a171f26');
        CheckKind(67, 'a187f27');
        CheckKind(68, 'a183f28');
        CheckKind(69, 'a55296a56576f29');
        CheckKind(70, 'a177f30');
        CheckKind(71, 'a55349a57025f31');
        CheckKind(72, 'a8364f32');
        CheckKind(73, 'a55303a57309f33');
        CheckKind(74, 'a708f34');
        CheckKind(75, 'a55356a57339f35');
        CheckKind(76, 'a169f36');
        CheckKind(77, 'a55357a56832f37');
        CheckKind(78, 'a12288f38');
        CheckKind(79, '_­f39');
        CheckKind(80, 'a55348a56691f40');
    end;

    // Two kinds in a row at the start, names of only such characters, and a long name.
    [Test]
    procedure CQN_KindsStarts()
    begin
        CheckKind(81, '_x01');
        CheckKind(82, '_x02');
        CheckKind(83, '_7x03');
        CheckKind(84, 'a45x04');
        CheckKind(85, '_x05');
        CheckKind(86, '_5a45x06');
        CheckKind(87, 'a455x07');
        CheckKind(88, '_5x08');
        CheckKind(89, '_5x09');
        CheckKind(90, 'a83645x10');
        CheckKind(91, '_٣5x11');
        CheckKind(92, 'a1785x12');
        CheckKind(93, '__x13');
        CheckKind(94, 'Ⅻ5x14');
        CheckKind(95, 'a45_x15');
        CheckKind(96, '_7');
        CheckKind(97, 'a45');
        CheckKind(98, 'a8364');
        CheckKind(99, '__');
        CheckKind(100, 'a55349a56320');
        CheckKind(101, '_٣');
        CheckKind(102, '_');
        CheckKind(103, 'a45a8364');
        CheckKind(104, '_5_5');
        CheckKind(105, '_̇');
        CheckKind(106, 'a178');
        CheckKind(107, 'L' + PadStr('', 100, '.').Replace('.', 'a45') + 'z');
    end;

    local procedure CheckKind(Which: Integer; Control: Text)
    var
        P: Page "LT CQN Kinds Card";
    begin
        asserterror P.Call(Which);
#if BC28PLUS
        if GetLastErrorText() <> 'The control add-in on control ' + Control + ' on page LT CQN Kinds Card has not been instantiated.' then
            Error('call %1 text [%2]', Which, GetLastErrorText());
#endif
    end;

    local procedure CheckArgsCard(Which: Integer; Control: Text; Evaluations: Integer)
    var
        P: Page "LT CQN Args Card";
        Message: Text;
    begin
        asserterror P.Call(Which);
        Message := GetLastErrorText();
#if BC28PLUS
        if Message <> 'The control add-in on control ' + Control + ' on page LT CQN Args Card has not been instantiated.' then
            Error('call %1 text [%2]', Which, Message);
        if P.Count() <> Evaluations then
            Error('call %1 evaluations %2', Which, P.Count());
#endif
    end;

    local procedure Check(Control: Text)
    var
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
#if BC28PLUS
        if (Message <> 'The control add-in on control ' + Control + ' on page LT CQN Card has not been instantiated.') or
           (Code <> 'TestWrapped:DotNetControlAddInNotCreated')
        then
            Error('code [%1] text [%2]', Code, Message);
#endif
    end;
}
