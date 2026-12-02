// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), Temp Blob (System Application); own objects in DgXmlPortLeadObjects.al (86020-86029, 86031-86033)
// Facts: corpus issue 671 items 106 to 111: the TableSeparator default between two root tables of a VariableText export
// (microsoft/AL issue 6416); what an empty or undeclared namespace prefix exports (Learn: Namespaces, NamespacePrefix); Boolean export and import text under session language 1031 and 1033 (issue 7243); the SOAP envelope
// xmlport of issue 246 (prefixed text elements with DefaultNamespace and UseDefaultNamespace); an import of a value longer than
// 2048 characters into a text element and into a Text[2048] field (issue 2870); Import from an InStream of a stored Blob and
// from an InStream that was never created (issue 5218).
// BC versions: 27, 28, 29

codeunit 56808 "LT DG XmlPort Leads Export"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SeedBool()
    var
        Item: Record "LT DG Item";
    begin
        Item.DeleteAll();
        Item.Id := 1;
        Item.Flag := true;
        Item.Insert();
        Item.Id := 2;
        Item.Flag := false;
        Item.Insert();
    end;

    local procedure ExportText(XmlPortId: Integer; Encoding: TextEncoding): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, Encoding);
        Big.Read(InS);
        if Big.Length() = 0 then
            exit('<empty>');
        Big.GetSubText(Result, 1, Big.Length());
        exit(Result);
    end;

    [Test]
    procedure Item107_BoolExportByLanguage()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
    begin
        OldLanguage := GlobalLanguage();
        SeedBool();
        GlobalLanguage(1033);
        Observer.Observe('format_1033', Format(true) + '/' + Format(false));
        Observer.Observe('legacy_1033', ExportText(Xmlport::"LT DG Xml Bool Legacy", TextEncoding::UTF16));
        Observer.Observe('xml_1033', ExportText(Xmlport::"LT DG Xml Bool Xml", TextEncoding::UTF16));
        Observer.Observe('csv_1033', ExportText(Xmlport::"LT DG Csv Bool", TextEncoding::MSDos));
        GlobalLanguage(1031);
        Observer.Observe('format_1031', Format(true) + '/' + Format(false));
        Observer.Observe('legacy_1031', ExportText(Xmlport::"LT DG Xml Bool Legacy", TextEncoding::UTF16));
        Observer.Observe('xml_1031', ExportText(Xmlport::"LT DG Xml Bool Xml", TextEncoding::UTF16));
        Observer.Observe('csv_1031', ExportText(Xmlport::"LT DG Csv Bool", TextEncoding::MSDos));
        GlobalLanguage(OldLanguage);
        Observer.Expect('format_1033', 'Yes/No');
        Observer.Expect('legacy_1033', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Root>\r\n  <Item>\r\n    <Id>1</Id>\r\n    <Flag>Yes</Flag>\r\n  </Item>\r\n  <Item>\r\n    <Id>2</Id>\r\n    <Flag>No</Flag>\r\n  </Item>\r\n</Root>');
        Observer.Expect('xml_1033', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Root>\r\n  <Item>\r\n    <Id>1</Id>\r\n    <Flag>true</Flag>\r\n  </Item>\r\n  <Item>\r\n    <Id>2</Id>\r\n    <Flag>false</Flag>\r\n  </Item>\r\n</Root>');
        Observer.Expect('csv_1033', '"1","Yes"\r\n"2","No"');
        Observer.Expect('format_1031', 'Ja/Nein');
        Observer.Expect('legacy_1031', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Root>\r\n  <Item>\r\n    <Id>1</Id>\r\n    <Flag>Ja</Flag>\r\n  </Item>\r\n  <Item>\r\n    <Id>2</Id>\r\n    <Flag>Nein</Flag>\r\n  </Item>\r\n</Root>');
        Observer.Expect('xml_1031', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Root>\r\n  <Item>\r\n    <Id>1</Id>\r\n    <Flag>true</Flag>\r\n  </Item>\r\n  <Item>\r\n    <Id>2</Id>\r\n    <Flag>false</Flag>\r\n  </Item>\r\n</Root>');
        Observer.Expect('csv_1031', '"1","Ja"\r\n"2","Nein"');
        Observer.Verify();
    end;

    [Test]
    procedure Item109_SoapEnvelopeExport()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT DG Item";
    begin
        Item.DeleteAll();
        Item.Id := 3;
        Item.Name := 'ASDF';
        Item.Insert();
        Observer.Observe('export', ExportText(Xmlport::"LT DG Soap", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://schemas.xmlsoap.org/soap/envelope/">\r\n  <soap:Body>\r\n    <ValidateLicense xmlns="http://tempuri.org/">\r\n      <session>ASDF</session>\r\n      <instance>3</instance>\r\n    </ValidateLicense>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;
}
