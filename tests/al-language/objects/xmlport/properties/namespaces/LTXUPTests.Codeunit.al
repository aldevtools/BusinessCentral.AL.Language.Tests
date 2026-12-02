// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-usedefaultnamespace-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Y83 Item and LT Y83 Helper (Y83XpFixtures.al); xmlports 75898-75909, test codeunit 75915
// Probe: an Xml port whose Namespaces property declares prefixes that no element uses (al-runner issue 9423). The reporter's shape:
//   DefaultNamespace, UseDefaultNamespace = true, Namespaces = xsd and xsi, text elements Response > Status, no NamespacePrefix anywhere.
//   Neighbours: one unused prefix; a mix where the root uses one prefix (NamespacePrefix) and the other stays unused; a mix where a child
//   uses one prefix; no DefaultNamespace and no UseDefaultNamespace; DefaultNamespace with UseDefaultNamespace = false; UseDefaultNamespace
//   = true without DefaultNamespace; a text attribute with a prefix as the only user; a field attribute with a prefix as the only user; a
//   table element below the root; UTF-16; the export through an XmlPort variable (SetDestination, Export) and the reporter's line-by-line
//   read; the import of the exported text into a Direction = Both port. Each export: the exact text BC writes.
// Result (BC 27.5, 28.5 and 29.0 alike, measured on local BC on Linux legs that mirror corpus CI): a prefix that no element uses is
//   still declared. The root element declares every prefix of Namespaces, in the order of the property (xmlns:xsd, then xmlns:xsi),
//   before anything else; then the root's attributes (a text attribute `Ver="v1"`); then the default xmlns last. The default xmlns
//   is the DefaultNamespace with UseDefaultNamespace = true, the uri of the root's prefix when the root has NamespacePrefix (the root
//   is then written without prefix and its child declares xmlns="<DefaultNamespace>"), urn:microsoft-dynamics-nav/xmlports/x<id>
//   with UseDefaultNamespace = true and no DefaultNamespace, and absent with UseDefaultNamespace = false or not set (DefaultNamespace
//   alone writes no xmlns). No element below the root declares the unused prefixes again. An element with NamespacePrefix = 'xsi'
//   is written `<xsi:Status>`. An attribute with NamespacePrefix (text attribute or field attribute) is written without prefix
//   (`Ver="v1"`, `Id="1"`). UTF-16 writes the same text with encoding="UTF-16". The XmlPort variable (SetDestination, Export) writes
//   the same text as Xmlport.Export. The Direction = Both port imports its own export (rows 1/one and 2/two: the spaces of "  two  "
//   are dropped) and fails on a document without the default namespace: "The element <Items> cannot be found in the object
//   description." (XmlPortElementNotFound), with no rows written.
// BC versions: 27, 28, 29

// Cell 1: one unused prefix, default namespace on the elements.
xmlport 75898 "LT XUP One Unused"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 2: the reporter's shape, two unused prefixes.
xmlport 75899 "LT XUP Two Unused"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 3: the root uses xsd through NamespacePrefix, xsi stays unused.
xmlport 75900 "LT XUP Mix Root Used"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            NamespacePrefix = 'xsd';
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 3b: the child uses xsi, xsd stays unused.
xmlport 75901 "LT XUP Mix Child Used"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                NamespacePrefix = 'xsi';
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 4: unused prefixes, no DefaultNamespace, no UseDefaultNamespace.
xmlport 75902 "LT XUP No Default"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 4b: DefaultNamespace with UseDefaultNamespace = false.
xmlport 75903 "LT XUP Dn No Udn"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = false;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 4c: UseDefaultNamespace = true without DefaultNamespace.
xmlport 75904 "LT XUP Udn No Dn"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 5: a text attribute with NamespacePrefix = 'xsi' is the only user of a prefix.
xmlport 75905 "LT XUP Text Attr"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textattribute(Ver)
            {
                NamespacePrefix = 'xsi';
                trigger OnBeforePassVariable()
                begin
                    Ver := 'v1';
                end;
            }
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 5b: a field attribute with NamespacePrefix = 'xsi' is the only user of a prefix, no DefaultNamespace.
xmlport 75906 "LT XUP Field Attr"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Items)
        {
            tableelement(Rw; "LT Y83 Item")
            {
                XmlName = 'Item';
                fieldattribute(Id; Rw.Id) { NamespacePrefix = 'xsi'; }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

// Cell 1b: unused prefixes, a table element with field elements below the root.
xmlport 75907 "LT XUP Table"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Items)
        {
            tableelement(Rw; "LT Y83 Item")
            {
                XmlName = 'Item';
                fieldattribute(Id; Rw.Id) { }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

// Cell 2b: the reporter's shape in UTF-16.
xmlport 75908 "LT XUP Two Unused Utf16"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF16;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Response)
        {
            textelement(Status)
            {
                trigger OnBeforePassVariable()
                begin
                    Status := 'ok';
                end;
            }
        }
    }
}

// Cell 7: the table shape with Direction = Both, for the import of its own export.
xmlport 75909 "LT XUP Both"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    DefaultNamespace = 'urn:lt:xup:order';
    UseDefaultNamespace = true;
    Namespaces = "xsd" = 'http://www.w3.org/2001/XMLSchema', "xsi" = 'http://www.w3.org/2001/XMLSchema-instance';

    schema
    {
        textelement(Items)
        {
            tableelement(Rw; "LT Y83 Item")
            {
                XmlName = 'Item';
                fieldattribute(Id; Rw.Id) { }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

codeunit 75915 "LT XUP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y83 Helper";
        Seen: Codeunit "BD XP State";

    [Test]
    procedure XUP_OneUnused_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP One Unused", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns="urn:lt:xup:order">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_TwoUnused_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Two Unused", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_TwoUnused_ReadByLine()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        // The reporter's export and read: Xmlport.Export into a UTF-8 OutStream, lines read back with ReadText and joined without separator.
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Xmlport.Export(Xmlport::"LT XUP Two Unused", OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        Observer.Observe('read by line', Result);
        Observer.Expect('read by line', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">  <Status>ok</Status></Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_TwoUnused_InstanceExport()
    var
        Port: XmlPort "LT XUP Two Unused";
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
        Observer.Expect('instance export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_MixRootUsed_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Mix Root Used", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://www.w3.org/2001/XMLSchema">\r\n  <Status xmlns="urn:lt:xup:order">ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_MixChildUsed_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Mix Child Used", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">\r\n  <xsi:Status>ok</xsi:Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_NoDefault_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP No Default", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_DnNoUdn_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Dn No Udn", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_UdnNoDn_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Udn No Dn", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:microsoft-dynamics-nav/xmlports/x75904">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_TextAttr_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Text Attr", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" Ver="v1" xmlns="urn:lt:xup:order">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_FieldAttr_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Field Attr", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Items xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\r\n  <Item Id="1">\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item Id="2">\r\n    <Name>  two  </Name>\r\n  </Item>\r\n</Items>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_Table_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Table", TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Items xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">\r\n  <Item Id="1">\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item Id="2">\r\n    <Name>  two  </Name>\r\n  </Item>\r\n</Items>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_TwoUnusedUtf16_Export()
    begin
        Observer.Observe('export', Helper.TryExportRaw(Xmlport::"LT XUP Two Unused Utf16", TextEncoding::UTF16));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Response xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">\r\n  <Status>ok</Status>\r\n</Response>');
        Observer.Verify();
    end;

    [Test]
    procedure XUP_Both_ExportImport()
    var
        Exported: Text;
    begin
        Helper.Seed();
        Exported := Helper.TryExportRaw(Xmlport::"LT XUP Both", TextEncoding::UTF8);
        Observer.Observe('export', Exported);
        Helper.DeleteAll();
        Commit();
        Observer.Observe('import own export', Helper.TryImport(Xmlport::"LT XUP Both", Exported, false));
        Observer.Observe('rows after import', Helper.Rows());
        Helper.DeleteAll();
        Commit();
        Observer.Observe('import plain', Helper.TryImport(Xmlport::"LT XUP Both", '<Items><Item Id="7"><Name>seven</Name></Item></Items>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Items xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns="urn:lt:xup:order">\r\n  <Item Id="1">\r\n    <Name>one</Name>\r\n  </Item>\r\n  <Item Id="2">\r\n    <Name>  two  </Name>\r\n  </Item>\r\n</Items>');
        Observer.Expect('import own export', 'ok');
        Observer.Expect('rows after import', '1/one/0/false//0;2/two/0/false//0;');
        Observer.Expect('import plain', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('rows after plain', '');
        Observer.Verify();
    end;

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
    procedure BdNamespaces_PrefixNoNodeUses()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'one unused', 81083);
        Export(Observer, 'all unused', 81084);
        Import(Observer, 'import one unused', 81083, '<Root xmlns:p="urn:bd-p"><Item><p:Id>16</p:Id><Name>sixteen</Name></Item></Root>');
        Import(Observer, 'import all unused', 81084, '<Root><Item><Id>17</Id><Name>seventeen</Name></Item></Root>');
        Observer.Expect('one unused', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root xmlns:p="urn:bd-p" xmlns:q="urn:bd-q">|  <Item>|    <p:Id>1</p:Id>|    <Name>one</Name>|  </Item>|  <Item>|    <p:Id>2</p:Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('all unused', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root xmlns:q="urn:bd-q">|  <Item>|    <Id>1</Id>|    <Name>one</Name>|  </Item>|  <Item>|    <Id>2</Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('import one unused', 'ok');
        Observer.Expect('import one unused rows', '1/one/5;2/two/6;16/sixteen/0;');
        Observer.Expect('import all unused', 'ok');
        Observer.Expect('import all unused rows', '1/one/5;2/two/6;17/seventeen/0;');
        Observer.Verify();
    end;
}
