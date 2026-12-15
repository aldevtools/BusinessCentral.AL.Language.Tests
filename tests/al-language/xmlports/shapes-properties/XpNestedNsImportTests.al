// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-usedefaultnamespace-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the ports, the row table and the log of XpNestedNsPorts.al
// Probe: an Xml port that declares Namespaces prefixes no element uses, with text elements nested one to four levels below the root, groups with several leaves, attributes and table elements (al-runner issue 10851; builds on the layouts of XpUnusedNsPrefix.al). The reporter's shape is cell D2: DefaultNamespace, UseDefaultNamespace = true, xsd and xsi, text elements Response > Status > Severity. Each export: the exact text BC writes. Result (BC 27.5, 28.5 and 29.0 alike, measured on local BC on Linux legs that mirror corpus CI): the unused prefixes are declared on the root element in the order of the Namespaces property, before the root's own attributes and the default xmlns, at every depth, with one or many leaves; no element below the root declares them again. Groups, leaves, text attributes and table elements below a group are written with the same two-space indent per level. See the Expect lines for each cell. This file: the import of nested text elements: ports with Direction Both and Import, documents with and without the default namespace and the declarations (cells B).
// BC versions: 27, 28, 29

codeunit 74786 "LT XNS Import Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT XNS Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure XNS_B1_Import()
    var
        Log: Codeunit "LT XNS Log";
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS B1", TextEncoding::UTF8));
        Log.Clear();
        Observer.Observe('declarations and default ns import', Helper.TryImport(Xmlport::"LT XNS B1", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response"><Status>ok</Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations and default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('default ns only import', Helper.TryImport(Xmlport::"LT XNS B1", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns="urn:lt:xns:response"><Status>ok</Status></Response>', TextEncoding::UTF8));
        Observer.Observe('default ns only values', Log.Text());
        Log.Clear();
        Observer.Observe('declarations only import', Helper.TryImport(Xmlport::"LT XNS B1", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Status>ok</Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations only values', Log.Text());
        Log.Clear();
        Observer.Observe('other default ns import', Helper.TryImport(Xmlport::"LT XNS B1", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:other"><Status>ok</Status></Response>', TextEncoding::UTF8));
        Observer.Observe('other default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('no namespace import', Helper.TryImport(Xmlport::"LT XNS B1", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response><Status>ok</Status></Response>', TextEncoding::UTF8));
        Observer.Observe('no namespace values', Log.Text());
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Expect('declarations and default ns import', 'ok');
        Observer.Expect('declarations and default ns values', 'Status=ok;');
        Observer.Expect('default ns only import', 'ok');
        Observer.Expect('default ns only values', 'Status=ok;');
        Observer.Expect('declarations only import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('declarations only values', '');
        Observer.Expect('other default ns import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other default ns values', '');
        Observer.Expect('no namespace import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace values', '');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_B2_Import()
    var
        Log: Codeunit "LT XNS Log";
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS B2", TextEncoding::UTF8));
        Log.Clear();
        Observer.Observe('declarations and default ns import', Helper.TryImport(Xmlport::"LT XNS B2", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response"><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations and default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('default ns only import', Helper.TryImport(Xmlport::"LT XNS B2", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns="urn:lt:xns:response"><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('default ns only values', Log.Text());
        Log.Clear();
        Observer.Observe('declarations only import', Helper.TryImport(Xmlport::"LT XNS B2", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations only values', Log.Text());
        Log.Clear();
        Observer.Observe('other default ns import', Helper.TryImport(Xmlport::"LT XNS B2", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:other"><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('other default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('no namespace import', Helper.TryImport(Xmlport::"LT XNS B2", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('no namespace values', Log.Text());
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Expect('declarations and default ns import', 'ok');
        Observer.Expect('declarations and default ns values', 'Severity=ok;');
        Observer.Expect('default ns only import', 'ok');
        Observer.Expect('default ns only values', 'Severity=ok;');
        Observer.Expect('declarations only import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('declarations only values', '');
        Observer.Expect('other default ns import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other default ns values', '');
        Observer.Expect('no namespace import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace values', '');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_B3_Import()
    var
        Log: Codeunit "LT XNS Log";
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS B3", TextEncoding::UTF8));
        Log.Clear();
        Observer.Observe('declarations and default ns import', Helper.TryImport(Xmlport::"LT XNS B3", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response"><Status><Detail><Severity>ok</Severity></Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations and default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('default ns only import', Helper.TryImport(Xmlport::"LT XNS B3", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns="urn:lt:xns:response"><Status><Detail><Severity>ok</Severity></Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('default ns only values', Log.Text());
        Log.Clear();
        Observer.Observe('declarations only import', Helper.TryImport(Xmlport::"LT XNS B3", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Status><Detail><Severity>ok</Severity></Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations only values', Log.Text());
        Log.Clear();
        Observer.Observe('other default ns import', Helper.TryImport(Xmlport::"LT XNS B3", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:other"><Status><Detail><Severity>ok</Severity></Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('other default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('no namespace import', Helper.TryImport(Xmlport::"LT XNS B3", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response><Status><Detail><Severity>ok</Severity></Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('no namespace values', Log.Text());
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>ok</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Expect('declarations and default ns import', 'ok');
        Observer.Expect('declarations and default ns values', 'Severity=ok;');
        Observer.Expect('default ns only import', 'ok');
        Observer.Expect('default ns only values', 'Severity=ok;');
        Observer.Expect('declarations only import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('declarations only values', '');
        Observer.Expect('other default ns import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other default ns values', '');
        Observer.Expect('no namespace import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace values', '');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_B4_Import()
    var
        Log: Codeunit "LT XNS Log";
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS B4", TextEncoding::UTF8));
        Log.Clear();
        Observer.Observe('declarations and default ns import', Helper.TryImport(Xmlport::"LT XNS B4", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations and default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('default ns only import', Helper.TryImport(Xmlport::"LT XNS B4", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns="urn:lt:xns:response"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('default ns only values', Log.Text());
        Log.Clear();
        Observer.Observe('declarations only import', Helper.TryImport(Xmlport::"LT XNS B4", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations only values', Log.Text());
        Log.Clear();
        Observer.Observe('other default ns import', Helper.TryImport(Xmlport::"LT XNS B4", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:other"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('other default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('no namespace import', Helper.TryImport(Xmlport::"LT XNS B4", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('no namespace values', Log.Text());
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>detail</Detail>\r\n  </Status>\r\n</Response>');
        Observer.Expect('declarations and default ns import', 'ok');
        Observer.Expect('declarations and default ns values', 'Severity=s1;Detail=d1;');
        Observer.Expect('default ns only import', 'ok');
        Observer.Expect('default ns only values', 'Severity=s1;Detail=d1;');
        Observer.Expect('declarations only import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('declarations only values', '');
        Observer.Expect('other default ns import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other default ns values', '');
        Observer.Expect('no namespace import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace values', '');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_B5_Import()
    var
        Log: Codeunit "LT XNS Log";
    begin
        Log.Clear();
        Observer.Observe('declarations and default ns import', Helper.TryImport(Xmlport::"LT XNS B5", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations and default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('default ns only import', Helper.TryImport(Xmlport::"LT XNS B5", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns="urn:lt:xns:response"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('default ns only values', Log.Text());
        Log.Clear();
        Observer.Observe('declarations only import', Helper.TryImport(Xmlport::"LT XNS B5", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations only values', Log.Text());
        Log.Clear();
        Observer.Observe('other default ns import', Helper.TryImport(Xmlport::"LT XNS B5", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:other"><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('other default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('no namespace import', Helper.TryImport(Xmlport::"LT XNS B5", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response><Status><Severity>s1</Severity><Detail>d1</Detail></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('no namespace values', Log.Text());
        Observer.Expect('declarations and default ns import', 'ok');
        Observer.Expect('declarations and default ns values', 'Severity=s1;Detail=d1;');
        Observer.Expect('default ns only import', 'ok');
        Observer.Expect('default ns only values', 'Severity=s1;Detail=d1;');
        Observer.Expect('declarations only import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('declarations only values', '');
        Observer.Expect('other default ns import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other default ns values', '');
        Observer.Expect('no namespace import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace values', '');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_B6_Import()
    var
        Log: Codeunit "LT XNS Log";
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS B6", TextEncoding::UTF8));
        Log.Clear();
        Observer.Observe('declarations and default ns import', Helper.TryImport(Xmlport::"LT XNS B6", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('declarations and default ns values', Log.Text());
        Log.Clear();
        Observer.Observe('default ns only import', Helper.TryImport(Xmlport::"LT XNS B6", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('default ns only values', Log.Text());
        Log.Clear();
        Observer.Observe('other default ns import', Helper.TryImport(Xmlport::"LT XNS B6", '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:other"><Status><Severity>ok</Severity></Status></Response>', TextEncoding::UTF8));
        Observer.Observe('other default ns values', Log.Text());
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Expect('declarations and default ns import', 'ok');
        Observer.Expect('declarations and default ns values', 'Severity=ok;');
        Observer.Expect('default ns only import', 'ok');
        Observer.Expect('default ns only values', 'Severity=ok;');
        Observer.Expect('other default ns import', 'error:The element <Response> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other default ns values', '');
        Observer.Verify();
    end;

}
