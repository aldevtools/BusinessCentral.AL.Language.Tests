// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); from xmlport/lt-y-xmlport-props/YXmlPortProps.al: table LT Y Item (75550), xmlports LT Y XP Lax (75553),
//   LT Y XP Strict (75554), LT Y XP V10 (75555), LT Y XP V11 (75556), LT Y XP Table Unbound (75563);
//   own state 81114 and import runner 81115 (copies of 75568/75513, so no SingleInstance codeunit is shared with another test codeunit);
//   own table 81080, xmlports 81081-81085, tests 81086
// Probe: corpus issue 657. UseLax with an unknown element and an element of another namespace in the middle of a sequence; default namespaces (xmlns="...")
// on the root, on a table element and on a field element; XmlVersionNo = V11 imports of a 1.0 declaration and of no declaration; Unbound = true on a
// table element; a namespace prefix that no node uses; InlineSchema with more field types, attributes, empty values and no rows.
// The export of a port with an unbound field element is not probed: it does not end (YXmlPortProps.al:716).
// Writer SQ (2026-10-28): xmlport 89580 with UseDefaultNamespace = true and no DefaultNamespace: export text and imports by root namespace (SqUseDefaultNamespace_NoDefaultNamespace).
// BC versions: 27-29

codeunit 57186 "BD XmlPort Te DefaultNamespace"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Codeunit "BD XP State";

    local procedure Seed()
    var
        Item: Record "LT Y Item";
        Line: Record "LT Y Item Line";
    begin
        Item.DeleteAll();
        Line.DeleteAll();
        Item.Init();
        Item.Id := 1;
        Item.Name := 'one';
        Item.Qty := 5;
        Item.Insert();
        Item.Init();
        Item.Id := 2;
        Item.Name := 'two';
        Item.Qty := 6;
        Item.Insert();
        Commit();
    end;

    local procedure Rows(): Text
    var
        Item: Record "LT Y Item";
        Result: Text;
    begin
        if Item.FindSet() then
            repeat
                Result += Format(Item.Id) + '/' + Item.Name + '/' + Format(Item.Qty) + ';';
            until Item.Next() = 0;
        exit(Result);
    end;

    local procedure ExportText(XmlPortId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryExport(XmlPortId: Integer; var Result: Text)
    begin
        Result := ExportText(XmlPortId);
    end;

    local procedure Export(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryExport(XmlPortId, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.Observe(Name, 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ImportText(XmlPortId: Integer; Xml: Text): Text
    begin
        Seen.Put('import_text', Xml);
        Seen.Put('import_id', Format(XmlPortId));
        Commit();
        ClearLastError();
        if Codeunit.Run(Codeunit::"BD XP Import Runner") then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Import(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer; Xml: Text)
    begin
        Seed();
        Observer.Observe(Name, ImportText(XmlPortId, Xml));
        Observer.Observe(Name + ' rows', Rows());
    end;

    [Test]
    procedure BdDefaultNamespace_OnRoot()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Import(Observer, 'strict', 75554, '<Root xmlns="urn:x"><Item><Id>4</Id><Name>four</Name></Item></Root>');
        Import(Observer, 'lax', 75553, '<Root xmlns="urn:x"><Item><Id>4</Id><Name>four</Name></Item></Root>');
        Import(Observer, 'strict empty', 75554, '<Root xmlns=""><Item><Id>5</Id><Name>five</Name></Item></Root>');
        Observer.Expect('strict', 'error:The element <Root> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('strict rows', '1/one/5;2/two/6;');
        Observer.Expect('lax', 'error:The element <Root> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('lax rows', '1/one/5;2/two/6;');
        Observer.Expect('strict empty', 'ok');
        Observer.Expect('strict empty rows', '1/one/5;2/two/6;5/five/0;');
        Observer.Verify();
    end;

    [Test]
    procedure BdDefaultNamespace_InheritedFromParent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Import(Observer, 'strict item', 75554, '<Root><Item xmlns="urn:x"><Id>3</Id><Name>three</Name></Item></Root>');
        Import(Observer, 'lax item', 75553, '<Root><Item xmlns="urn:x"><Id>3</Id><Name>three</Name></Item></Root>');
        Import(Observer, 'strict field', 75554, '<Root><Item><Id xmlns="urn:x">12</Id><Name>twelve</Name></Item></Root>');
        Import(Observer, 'lax field', 75553, '<Root><Item><Id>13</Id><Name xmlns="urn:x">thirteen</Name></Item></Root>');
        Observer.Expect('strict item', 'error:Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Item'' in namespace ''urn:x''. List of possible elements expected: ''Item''.|XmlPortInvalidXml');
        Observer.Expect('strict item rows', '1/one/5;2/two/6;');
        Observer.Expect('lax item', 'error:Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''Item'' as well as any element in namespace ''##other''.|XmlPortInvalidXml');
        Observer.Expect('lax item rows', '1/one/5;2/two/6;');
        Observer.Expect('strict field', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Id'' in namespace ''urn:x''. List of possible elements expected: ''Id''.|XmlPortInvalidXml');
        Observer.Expect('strict field rows', '1/one/5;2/two/6;');
        Observer.Expect('lax field', 'error:Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name'' as well as any element in namespace ''##other''.|XmlPortInvalidXml');
        Observer.Expect('lax field rows', '1/one/5;2/two/6;');
        Observer.Verify();
    end;

    [Test]
    procedure BdDefaultNamespace_PortWithDefaultNamespace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'export', 81085);
        Import(Observer, 'same namespace', 81085, '<Root xmlns="urn:bd-default"><Item><Id>14</Id><Name>fourteen</Name></Item></Root>');
        Import(Observer, 'no namespace', 81085, '<Root><Item><Id>15</Id><Name>fifteen</Name></Item></Root>');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root xmlns="urn:bd-default">|  <Item>|    <Id>1</Id>|    <Name>one</Name>|  </Item>|  <Item>|    <Id>2</Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('same namespace', 'ok');
        Observer.Expect('same namespace rows', '1/one/5;2/two/6;14/fourteen/0;');
        Observer.Expect('no namespace', 'error:The element <Root> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace rows', '1/one/5;2/two/6;');
        Observer.Verify();
    end;
}
