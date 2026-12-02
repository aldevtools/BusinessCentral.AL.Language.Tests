// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Fixtures.al (own tables 73406-73409, helper 73430, DT runner 73450), XmlPortFixtures.al, QueryFixtures.al, Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// XmlPort encodings: Encoding / TextEncoding properties, byte lengths of exported blobs, import of differently encoded input, special characters.
// BC versions: 29 (27 and 28 by CI)

codeunit 57183 "LT XpT Encoding Export"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Encoding_ExportXmlPrologText()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.Seed();
        asserterror Observer.Observe('xml', CopyStr(Helper.ExportText(73410), 1, 60));
        Observer.ObserveError('af235');
        Observer.Expect('af235|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('af235|code', 'InvalidStreamData');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_ExportEmojiSurrogate()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'a😀b', 1, 1, true, 'C', 0D);
        asserterror Observer.Observe('xml', Helper.ExportText(73410));
        Observer.ObserveError('af248');
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('af248|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('af248|code', 'InvalidStreamData');
        Observer.Expect('len', '502');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_ExportControlCharacters()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'a' + Helper.Chr(1) + 'b' + Helper.Chr(9) + 'c', 1, 1, true, 'C', 0D);
        asserterror Observer.Observe('xml', Helper.ExportText(73410));
        Observer.ObserveError('af285');
        Observer.Expect('af285|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('af285|code', 'InvalidStreamData');
        Observer.Verify();
    end;
}
