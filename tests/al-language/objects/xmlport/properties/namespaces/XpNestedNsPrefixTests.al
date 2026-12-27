// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-usedefaultnamespace-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the ports, the row table and the log of XpNestedNsPorts.al
// Probe: an Xml port that declares Namespaces prefixes no element uses, with text elements nested one to four levels below the root, groups with several leaves, attributes and table elements (al-runner issue 10851; builds on the layouts of XpUnusedNsPrefix.al). The reporter's shape is cell D2: DefaultNamespace, UseDefaultNamespace = true, xsd and xsi, text elements Response > Status > Severity. Each export: the exact text BC writes. Result (BC 27.5, 28.5 and 29.0 alike, measured on local BC on Linux legs that mirror corpus CI): the unused prefixes are declared on the root element in the order of the Namespaces property, before the root's own attributes and the default xmlns, at every depth, with one or many leaves; no element below the root declares them again. Groups, leaves, text attributes and table elements below a group are written with the same two-space indent per level. See the Expect lines for each cell. This file: prefixes in use, the declarations, the default namespace properties, the encoding and other port facts of the nested export (cells P, N, Z, E, X).
// BC versions: 27, 28, 29

codeunit 74785 "LT XNS Prefix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT XNS Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure XNS_P1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <xsi:Status>\r\n    <Severity>severity</Severity>\r\n  </xsi:Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <xsi:Severity>severity</xsi:Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <xsd:Status>\r\n    <xsi:Severity>severity</xsi:Severity>\r\n  </xsd:Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://www.w3.org/2001/XMLSchema">\r\n  <Status xmlns="urn:lt:xns:response">\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P5_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://www.w3.org/2001/XMLSchema">\r\n  <Status xmlns="urn:lt:xns:response">\r\n    <xsi:Severity>severity</xsi:Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P6_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P6", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <xsi:Severity>severity</xsi:Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P7_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P7", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <xsi:Detail>\r\n      <Severity>severity</Severity>\r\n    </xsi:Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P8_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P8", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <xsi:Detail>detail</xsi:Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_P9_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS P9", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <xsd:Severity>severity</xsd:Severity>\r\n    <xsi:Detail>detail</xsi:Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:lt="urn:lt:xns:third" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N5_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:aa="urn:lt:xns:a" xmlns:bb="urn:lt:xns:b" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N6_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N6", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="urn:lt:xns:response" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <xsd:Status>\r\n    <xsd:Severity>ok</xsd:Severity>\r\n  </xsd:Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N7_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N7", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N8_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N8", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="urn:microsoft-dynamics-nav/xmlports/x74750" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N9_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N9", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="urn:lt:xns:response" xmlns="urn:lt:xns:response">\r\n  <xsd:Status>ok</xsd:Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N10_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N10", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_N11_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS N11", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="urn:microsoft-dynamics-nav/xmlports/x74753" xmlns="urn:lt:xns:response">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:microsoft-dynamics-nav/xmlports/x74756">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>ok</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z5_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>ok</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z6_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z6", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:microsoft-dynamics-nav/xmlports/x74759">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>ok</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z7_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z7", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_Z8_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS Z8", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>detail</Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_E1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS E1", TextEncoding::UTF16));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_E2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS E2", TextEncoding::UTF16));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>severity</Severity>\r\n      <Reason>reason</Reason>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_X1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS X1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <State>\r\n    <Sev>severity</Sev>\r\n  </State>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_X2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS X2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_X3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS X3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity />\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_X4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS X4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_X5_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS X5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>a&lt;b&amp;c</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

}
