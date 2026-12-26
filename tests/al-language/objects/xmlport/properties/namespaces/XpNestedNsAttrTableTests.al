// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-usedefaultnamespace-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the ports, the row table and the log of XpNestedNsPorts.al
// Probe: an Xml port that declares Namespaces prefixes no element uses, with text elements nested one to four levels below the root, groups with several leaves, attributes and table elements (al-runner issue 10851; builds on the layouts of XpUnusedNsPrefix.al). The reporter's shape is cell D2: DefaultNamespace, UseDefaultNamespace = true, xsd and xsi, text elements Response > Status > Severity. Each export: the exact text BC writes. Result (BC 27.5, 28.5 and 29.0 alike, measured on local BC on Linux legs that mirror corpus CI): the unused prefixes are declared on the root element in the order of the Namespaces property, before the root's own attributes and the default xmlns, at every depth, with one or many leaves; no element below the root declares them again. Groups, leaves, text attributes and table elements below a group are written with the same two-space indent per level. See the Expect lines for each cell. This file: text attributes and table elements below the root or a group (cells A, T).
// BC versions: 27, 28, 29

codeunit 74784 "LT XNS Attr Table Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT XNS Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure XNS_A1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS A1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" Ver="v1" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_A2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS A2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status Ver="v1">\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_A3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS A3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity Ver="v1">ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_A4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS A4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status Ver="v1">\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_A5_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS A5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status Ver="v1">ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_A6_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS A6", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" Ver="v1" xmlns="urn:lt:xns:response">\r\n  <Status Lvl="v2">\r\n    <Detail>\r\n      <Severity>severity</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T1_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Item Id="1">\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item Id="2">\r\n    <Name>two</Name>\r\n  </Item>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T2_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Item Id="1">\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item Id="2">\r\n      <Name>two</Name>\r\n    </Item>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T3_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Item>\r\n    <Id>1</Id>\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item>\r\n    <Id>2</Id>\r\n    <Name>two</Name>\r\n  </Item>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T4_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Item Id="1">\r\n        <Name>one</Name>\r\n      </Item>\r\n      <Item Id="2">\r\n        <Name>two</Name>\r\n      </Item>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T5_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Hint>hint</Hint>\r\n  <Item Id="1">\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item Id="2">\r\n    <Name>two</Name>\r\n  </Item>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T6_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T6", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Item Id="1">\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item Id="2">\r\n      <Name>two</Name>\r\n    </Item>\r\n  </Status>\r\n  <Hint>hint</Hint>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T7_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T7", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Item Id="1">\r\n    <Status>\r\n      <Severity>severity</Severity>\r\n    </Status>\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item Id="2">\r\n    <Status>\r\n      <Severity>severity</Severity>\r\n    </Status>\r\n    <Name>two</Name>\r\n  </Item>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T8_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T8", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Item Id="0">\r\n      <Name />\r\n    </Item>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T9_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T9", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Item Id="0">\r\n    <Name />\r\n  </Item>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T10_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T10", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Item Id="1">\r\n      <Name>one</Name>\r\n    </Item>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_T11_Export()
    var
        Row: Record "LT XNS Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Name := 'one';
        Row.Insert();
        Row.Init();
        Row.Id := 2;
        Row.Name := 'two';
        Row.Insert();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS T11", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Item>\r\n      <Tag>tag</Tag>\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item>\r\n      <Tag>tag</Tag>\r\n      <Name>two</Name>\r\n    </Item>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

}
