// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Fixtures.al (own tables 73406-73409, helper 73430, DT runner 73450), XmlPortFixtures.al, QueryFixtures.al, Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// XmlPort encodings: Encoding / TextEncoding properties, byte lengths of exported blobs, import of differently encoded input, special characters.
// BC versions: 29 (27 and 28 by CI)

codeunit 73505 "LT XpT Encoding"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Encoding_Utf8DefaultLength()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Müller € ß', 1, 1, true, 'C', 0D);
        asserterror Observer.Observe('xml', Helper.ExportText(73410));
        Observer.ObserveError('af21');
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('af21|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('af21|code', 'InvalidStreamData');
        Observer.Expect('len', '514');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_XmlUtf16Property()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Müller € ß', 1, 1, true, 'C', 0D);
        Observer.Observe('xml', Helper.ExportTextEnc(73420, TextEncoding::UTF16));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('xml', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><NL><Root><NL>  <Item><NL>    <Id>1</Id><NL>    <Name>Müller € ß</Name><NL>  </Item><NL></Root>');
        Observer.Expect('len', '278');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_XmlUtf16ReadAsUtf8()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Mü', 1, 1, true, 'C', 0D);
        asserterror Observer.Observe('xml', Helper.ExportText(73420));
        Observer.ObserveError('af48');
        Observer.Expect('af48|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('af48|code', 'InvalidStreamData');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_XmlUtf16EmptyLength()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Observer.Observe('xml', Helper.ExportTextEnc(73420, TextEncoding::UTF16));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('xml', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><NL><Root><NL>  <Item><NL>    <Id>0</Id><NL>    <Name /><NL>  </Item><NL></Root>');
        Observer.Expect('len', '248');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_CsvUtf8Length()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Müller € ß', 1, 1, true, 'C', 0D);
        Observer.Observe('csv', Helper.ExportText(73413));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('csv', '"1","Müller € ß","1","1.00","Yes"');
        Observer.Expect('len', '40');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_CsvWindowsLength()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Müller ß', 1, 1, true, 'C', 0D);
        Observer.Observe('csv', Helper.ExportTextEnc(73433, TextEncoding::Windows));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('csv', '"1","Müller ß","1","1.00","Yes"');
        Observer.Expect('len', '31');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_CsvWindowsEuroLength()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'a€', 1, 1, true, 'C', 0D);
        Observer.Observe('csv', Helper.ExportTextEnc(73433, TextEncoding::Windows));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('csv', '"1","a€","1","1.00","Yes"');
        Observer.Expect('len', '25');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_CsvWindowsUnmappable()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'a✓b', 1, 1, true, 'C', 0D);
        Observer.Observe('csv', Helper.ExportTextEnc(73433, TextEncoding::Windows));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('csv', '"1","a?b","1","1.00","Yes"');
        Observer.Expect('len', '26');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_CsvUtf16Length()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Müller ß', 1, 1, true, 'C', 0D);
        Observer.Observe('csv', Helper.ExportTextEnc(73434, TextEncoding::UTF16));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('csv', '"1","Müller ß","1","1.00","Yes"');
        Observer.Expect('len', '64');
        Observer.Verify();
    end;

    [Test]
    procedure Encoding_CsvMsDosLength()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT XpT Helper";
    begin
        Helper.Wipe();
        Helper.AddItem(1, 'Müller ß', 1, 1, true, 'C', 0D);
        Observer.Observe('csv', Helper.ExportTextEnc(73437, TextEncoding::MSDos));
        Observer.Observe('len', Format(Helper.LastLength()));
        Observer.Expect('csv', '"1","Müller ß","1","1.00","Yes"');
        Observer.Expect('len', '31');
        Observer.Verify();
    end;
}
