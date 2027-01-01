// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/moduleinfo/moduleinfo-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160); the app.json of 21 cross-app fixtures (al-language-tx-*, al-language-xapp-*), each of which states one
// link text as EULA, help, privacyStatement and contextSensitiveHelpUrl
// BC versions: 29.0+
// Area: which part of a stated link ModuleInfo answers. Matrix: {EULA, Help, PrivacyStatement, ContextSensitiveHelpUrl} x {https, HTTPS, http, HTTP}
// x {249, 250, 251 characters}, https of 1001 and 2048, and a blank, a non-ASCII character, a tab and a character outside the basic plane.
// EULA, Help and PrivacyStatement answer the first 250 characters; ContextSensitiveHelpUrl is always empty. Short links and the app that
// reads itself: codeunit 77521 "LT AC ModuleInfo Help". Skipped: a text that is neither http nor https (the compiler rejects it, AL1150).

#if BC29PLUS // the four members exist from BC 29
codeunit 77523 "SES ModuleInfo Link Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure ModuleInfo_StatedLink_Https_249()
    // CLAIM: an https link of 249 characters is answered whole.
    begin
        Observe('c1000000-0000-4000-8000-000000000002');
        ExpectText(PadStr('https://example.com/', 249, 'a'), 249);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Https_250()
    // CLAIM: an https link of 250 characters is answered whole.
    begin
        Observe('d2000000-0000-4000-8000-000000000003');
        ExpectText(PadStr('https://example.com/', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Https_251()
    // CLAIM: an https link of 251 characters is cut after 250.
    begin
        Observe('c3000000-0000-4000-8000-000000000004');
        ExpectText(PadStr('https://example.com/', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_HttpsUpper_249()
    // CLAIM: an https link with an upper case scheme and host of 249 characters is answered whole.
    begin
        Observe('c5000000-0000-4000-8000-000000000006');
        ExpectText(PadStr('HTTPS://EXAMPLE.COM/', 249, 'a'), 249);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_HttpsUpper_250()
    // CLAIM: an https link with an upper case scheme and host of 250 characters is answered whole.
    begin
        Observe('c7000000-0000-4000-8000-00000000000a');
        ExpectText(PadStr('HTTPS://EXAMPLE.COM/', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_HttpsUpper_251()
    // CLAIM: an https link with an upper case scheme and host of 251 characters is cut after 250.
    begin
        Observe('a2000000-0000-4000-8000-00000000000b');
        ExpectText(PadStr('HTTPS://EXAMPLE.COM/', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Http_249()
    // CLAIM: an http link of 249 characters is answered whole.
    begin
        Observe('e5000000-0000-4000-8000-00000000000c');
        ExpectText(PadStr('http://example.com/a', 249, 'a'), 249);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Http_250()
    // CLAIM: an http link of 250 characters is answered whole.
    begin
        Observe('0d000000-0000-4000-8000-00000000000d');
        ExpectText(PadStr('http://example.com/a', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Http_251()
    // CLAIM: an http link of 251 characters is cut after 250.
    begin
        Observe('a0000000-0000-4000-8000-000000000008');
        ExpectText(PadStr('http://example.com/a', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_HttpUpper_249()
    // CLAIM: an http link with an upper case scheme and host of 249 characters is answered whole.
    begin
        Observe('b3000000-0000-4000-8000-00000000000e');
        ExpectText(PadStr('HTTP://EXAMPLE.COM/A', 249, 'a'), 249);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_HttpUpper_250()
    // CLAIM: an http link with an upper case scheme and host of 250 characters is answered whole.
    begin
        Observe('c9000000-0000-4000-8000-00000000000f');
        ExpectText(PadStr('HTTP://EXAMPLE.COM/A', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_HttpUpper_251()
    // CLAIM: an http link with an upper case scheme and host of 251 characters is cut after 250.
    begin
        Observe('a7e4b2d1-5c3f-4a68-9d10-3b6f8e2c7a90');
        ExpectText(PadStr('HTTP://EXAMPLE.COM/A', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Https_1001()
    // CLAIM: an https link of 1001 characters is cut after 250.
    begin
        Observe('3a2b3c30-4e5f-4d10-9a1b-000000000001');
        ExpectText(PadStr('https://example.com/', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Https_2048()
    // CLAIM: an https link of 2048 characters is cut after 250.
    begin
        Observe('1a2b3c10-4e5f-4d10-9a1b-000000000003');
        ExpectText(PadStr('https://example.com/', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_UpperNonAsciiBlank_2048()
    // CLAIM: an upper case link of 2048 characters with a non-ASCII character and a blank is cut after 250.
    begin
        Observe('4a2b3c20-4e5f-4d10-9a1b-000000000004');
        ExpectText(PadStr('HTTPS://EXAMPLE.COM/é b', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Blank_250()
    // CLAIM: a link of 250 characters with a blank is answered whole.
    begin
        Observe('2a2b3c40-4e5f-4d10-9a1b-000000000002');
        ExpectText(PadStr('https://example.com/b ', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Blank_251()
    // CLAIM: a link of 251 characters with a blank is cut after 250.
    begin
        Observe('01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53');
        ExpectText(PadStr('https://example.com/b ', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_NonAscii_250()
    // CLAIM: a link of 250 characters with a non-ASCII character is answered whole.
    begin
        Observe('f7c3b9d2-6a41-4e85-8d0f-b3a97c5e1d26');
        ExpectText(PadStr('https://example.com/bé', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_NonAscii_251()
    // CLAIM: a link of 251 characters with a non-ASCII character is cut after 250.
    begin
        Observe('b3df6315-d3ae-434a-9c44-1d8e8bfb488f');
        ExpectText(PadStr('https://example.com/bé', 250, 'a'), 250);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_Tab()
    // CLAIM: a tab inside a link is kept.
    begin
        Observe('8d5bc3ff-ae9d-4b13-9f2f-ba17e5555a2b');
        ExpectText('https://example.com/a\tb', 23);
        Observer.Verify();
    end;

    [Test]
    procedure ModuleInfo_StatedLink_SupplementaryCharacter()
    // CLAIM: a character outside the basic plane is kept (two characters of a Text).
    begin
        Observe('a208cf1e-1b90-45ac-be85-129a4f96fe00');
        ExpectText('https://example.com/\uD83D\uDE00/x', 24);
        Observer.Verify();
    end;

    local procedure Observe(AppId: Guid)
    var
        Info: ModuleInfo;
    begin
        Observer.Observe('found', Format(NavApp.GetModuleInfo(AppId, Info)));
        Observer.Observe('context_help', Info.ContextSensitiveHelpUrl());
        Observer.Observe('eula', Info.EULA());
        Observer.Observe('help', Info.Help());
        Observer.Observe('privacy', Info.PrivacyStatement());
        // Probe Observer shows a tab as \t and a surrogate as \uXXXX, so the length tells how many characters there are.
        Observer.Observe('lengths', StrSubstNo('%1 %2 %3', StrLen(Info.EULA()), StrLen(Info.Help()), StrLen(Info.PrivacyStatement())));
    end;

    local procedure ExpectText(Link: Text; Length: Integer)
    begin
        Observer.Expect('found', 'Yes');
        Observer.Expect('context_help', '');
        Observer.Expect('eula', Link);
        Observer.Expect('help', Link);
        Observer.Expect('privacy', Link);
        Observer.Expect('lengths', StrSubstNo('%1 %1 %1', Length));
    end;
}
#endif
