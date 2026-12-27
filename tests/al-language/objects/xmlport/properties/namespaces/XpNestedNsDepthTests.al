// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-usedefaultnamespace-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the ports, the row table and the log of XpNestedNsPorts.al
// Probe: an Xml port that declares Namespaces prefixes no element uses, with text elements nested one to four levels below the root, groups with several leaves, attributes and table elements (al-runner issue 10851; builds on the layouts of XpUnusedNsPrefix.al). The reporter's shape is cell D2: DefaultNamespace, UseDefaultNamespace = true, xsd and xsi, text elements Response > Status > Severity. Each export: the exact text BC writes. Result (BC 27.5, 28.5 and 29.0 alike, measured on local BC on Linux legs that mirror corpus CI): the unused prefixes are declared on the root element in the order of the Namespaces property, before the root's own attributes and the default xmlns, at every depth, with one or many leaves; no element below the root declares them again. Groups, leaves, text attributes and table elements below a group are written with the same two-space indent per level. See the Expect lines for each cell. This file: depth, number of leaves and shape of the groups of the export (cells D, L, M, G).
// BC versions: 27, 28, 29

codeunit 74781 "LT XNS Helper"
{
    // local object: exports a port into a stream and reads the text back, imports a text, both with the error text kept
    procedure TryExportRaw(XmlPortId: Integer; Enc: TextEncoding): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if DoExportRaw(XmlPortId, Enc, Result) then
            exit(Result);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure DoExportRaw(XmlPortId: Integer; Enc: TextEncoding; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, Enc);
        Big.Read(InS);
        if Big.Length() > 0 then
            Big.GetSubText(Result, 1, Big.Length());
    end;

    procedure TryImport(XmlPortId: Integer; Content: Text; Enc: TextEncoding): Text
    begin
        ClearLastError();
        if DoImport(XmlPortId, Content, Enc) then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure DoImport(XmlPortId: Integer; Content: Text; Enc: TextEncoding)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, Enc);
        OutS.WriteText(Content);
        TempBlob.CreateInStream(InS, Enc);
        Xmlport.Import(XmlPortId, InS);
    end;
}

codeunit 74783 "LT XNS Depth Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT XNS Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure XNS_D1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS D1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS D2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS D3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>ok</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS D4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Reason>\r\n        <Severity>ok</Severity>\r\n      </Reason>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_L1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS L1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>status</Status>\r\n  <Severity>severity</Severity>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_L2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS L2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>detail</Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_L3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS L3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>detail</Detail>\r\n    <Reason>reason</Reason>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_L4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS L4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>severity</Severity>\r\n      <Reason>reason</Reason>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS M1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Hint>hint</Hint>\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS M2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n  <Detail>\r\n    <Reason>reason</Reason>\r\n  </Detail>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS M3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>\r\n      <Reason>reason</Reason>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS M4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>severity</Severity>\r\n    </Detail>\r\n    <Reason>\r\n      <Hint>hint</Hint>\r\n    </Reason>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M5_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS M5", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n  </Status>\r\n  <Hint>hint</Hint>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_G0_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS G0", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status />\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_G1_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS G1", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity />\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_G2_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS G2", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>grp</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_G3_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS G3", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity />\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_G4_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XNS G4", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity />\r\n    <Detail>detail</Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D1_InstanceExport()
    var
        Port: XmlPort "LT XNS D1";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        // The export through an XmlPort variable: SetDestination, then Export.
        TempBlob.CreateOutStream(OutS);
        Port.SetDestination(OutS);
        Port.Export();
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Big.Read(InS);
        if Big.Length() > 0 then
            Big.GetSubText(Result, 1, Big.Length());
        Observer.Observe('instance export', Result);
        Observer.Expect('instance export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D1_ReadByLine()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        // The reporter's export and read: Xmlport.Export into a UTF-8 OutStream, lines read back with ReadText and joined without separator.
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XNS D1", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Observer.Observe('read by line', Result);
        Observer.Expect('read by line', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">  <Status>ok</Status></Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D2_InstanceExport()
    var
        Port: XmlPort "LT XNS D2";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        // The export through an XmlPort variable: SetDestination, then Export.
        TempBlob.CreateOutStream(OutS);
        Port.SetDestination(OutS);
        Port.Export();
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Big.Read(InS);
        if Big.Length() > 0 then
            Big.GetSubText(Result, 1, Big.Length());
        Observer.Observe('instance export', Result);
        Observer.Expect('instance export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>ok</Severity>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D2_ReadByLine()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        // The reporter's export and read: Xmlport.Export into a UTF-8 OutStream, lines read back with ReadText and joined without separator.
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XNS D2", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Observer.Observe('read by line', Result);
        Observer.Expect('read by line', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">  <Status>    <Severity>ok</Severity>  </Status></Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D3_InstanceExport()
    var
        Port: XmlPort "LT XNS D3";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        // The export through an XmlPort variable: SetDestination, then Export.
        TempBlob.CreateOutStream(OutS);
        Port.SetDestination(OutS);
        Port.Export();
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Big.Read(InS);
        if Big.Length() > 0 then
            Big.GetSubText(Result, 1, Big.Length());
        Observer.Observe('instance export', Result);
        Observer.Expect('instance export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Detail>\r\n      <Severity>ok</Severity>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_D3_ReadByLine()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        // The reporter's export and read: Xmlport.Export into a UTF-8 OutStream, lines read back with ReadText and joined without separator.
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XNS D3", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Observer.Observe('read by line', Result);
        Observer.Expect('read by line', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">  <Status>    <Detail>      <Severity>ok</Severity>    </Detail>  </Status></Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_L3_InstanceExport()
    var
        Port: XmlPort "LT XNS L3";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        // The export through an XmlPort variable: SetDestination, then Export.
        TempBlob.CreateOutStream(OutS);
        Port.SetDestination(OutS);
        Port.Export();
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Big.Read(InS);
        if Big.Length() > 0 then
            Big.GetSubText(Result, 1, Big.Length());
        Observer.Observe('instance export', Result);
        Observer.Expect('instance export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>detail</Detail>\r\n    <Reason>reason</Reason>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_L3_ReadByLine()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        // The reporter's export and read: Xmlport.Export into a UTF-8 OutStream, lines read back with ReadText and joined without separator.
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XNS L3", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Observer.Observe('read by line', Result);
        Observer.Expect('read by line', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">  <Status>    <Severity>severity</Severity>    <Detail>detail</Detail>    <Reason>reason</Reason>  </Status></Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M3_InstanceExport()
    var
        Port: XmlPort "LT XNS M3";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        // The export through an XmlPort variable: SetDestination, then Export.
        TempBlob.CreateOutStream(OutS);
        Port.SetDestination(OutS);
        Port.Export();
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Big.Read(InS);
        if Big.Length() > 0 then
            Big.GetSubText(Result, 1, Big.Length());
        Observer.Observe('instance export', Result);
        Observer.Expect('instance export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">\r\n  <Status>\r\n    <Severity>severity</Severity>\r\n    <Detail>\r\n      <Reason>reason</Reason>\r\n    </Detail>\r\n  </Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XNS_M3_ReadByLine()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        // The reporter's export and read: Xmlport.Export into a UTF-8 OutStream, lines read back with ReadText and joined without separator.
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XNS M3", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Observer.Observe('read by line', Result);
        Observer.Expect('read by line', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xns:response">  <Status>    <Severity>severity</Severity>    <Detail>      <Reason>reason</Reason>    </Detail>  </Status></Response>');
        Observer.Verify();
    end;

}
