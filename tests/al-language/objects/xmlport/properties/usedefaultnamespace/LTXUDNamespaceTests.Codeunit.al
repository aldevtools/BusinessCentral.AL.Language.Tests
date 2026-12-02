// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-usedefaultnamespace-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaces-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Y83 Item and LT Y83 Helper (Y83XpFixtures.al); xmlports 95890-95896, test codeunit 95897
// Probe: an Xml port with Namespaces (soap, tem) and UseDefaultNamespace = true but no DefaultNamespace (al-runner issue 7091). The
//   reporter's shape: the root has NamespacePrefix soap (the first namespace declared), the elements below it have prefixes too. Neighbours:
//   a text element root, a root with the prefix of the second namespace, a root without a prefix, the default encoding (UTF-16), a prefix on
//   the root only, and a prefix on the table element. Each port: the exact text the export writes (two items, 1 one and 2 "  two  "), and
//   imports of three documents: the root without a prefix and xmlns set to the uri of the root's prefix (the reporter's BC export), every
//   element with its prefix, and no namespaces at all; the rows after each import.
// Result (BC 27.5, 28.5 and 29.0 alike; corpus CI runs 42026852726, 42026909098, 42026971340): the export writes the root without its prefix and declares xmlns as the uri of the root's
//   prefix (the first or the second namespace alike) after the named namespaces; a root without a prefix gets BC's namespace of the port
//   (urn:microsoft-dynamics-nav/xmlports/x<id>). Elements with a prefix keep it. An element without a prefix is in the port's namespace:
//   where the namespace in scope differs it declares xmlns="urn:microsoft-dynamics-nav/xmlports/x<id>" itself (its children inherit it).
//   UTF-16 writes the same text. Every import of these ports fails with "The prefix  is not defined in the Namespaces property of the
//   XMLPort." (XmlPortNodeProcess), whatever the document, and the rows stay.
// BC versions: 27, 28, 29

// The reporter's shape: the root is a table element (MaxOccurs = Once) with the prefix of the first namespace.
xmlport 95890 "LT XUD Table Root"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        tableelement(Rw; "LT Y83 Item")
        {
            MaxOccurs = Once;
            NamespacePrefix = 'soap';
            XmlName = 'Envelope';
            textelement(Body)
            {
                NamespacePrefix = 'soap';
                fieldelement(Id; Rw.Id) { NamespacePrefix = 'tem'; }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

// The root is a text element with the prefix of the first namespace; the table element has no prefix.
xmlport 95891 "LT XUD Text Root"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Envelope)
        {
            NamespacePrefix = 'soap';
            textelement(Body)
            {
                NamespacePrefix = 'soap';
                tableelement(Rw; "LT Y83 Item")
                {
                    XmlName = 'Item';
                    fieldelement(Id; Rw.Id) { NamespacePrefix = 'tem'; }
                    fieldelement(Name; Rw.Name) { }
                }
            }
        }
    }
}

// The root has the prefix of the second namespace.
xmlport 95892 "LT XUD Root Second"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Envelope)
        {
            NamespacePrefix = 'tem';
            textelement(Body)
            {
                NamespacePrefix = 'soap';
                tableelement(Rw; "LT Y83 Item")
                {
                    XmlName = 'Item';
                    fieldelement(Id; Rw.Id) { NamespacePrefix = 'tem'; }
                    fieldelement(Name; Rw.Name) { }
                }
            }
        }
    }
}

// The root has no prefix; the elements below it do.
xmlport 95893 "LT XUD Root Plain"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Envelope)
        {
            textelement(Body)
            {
                NamespacePrefix = 'soap';
                tableelement(Rw; "LT Y83 Item")
                {
                    XmlName = 'Item';
                    fieldelement(Id; Rw.Id) { NamespacePrefix = 'tem'; }
                    fieldelement(Name; Rw.Name) { }
                }
            }
        }
    }
}

// As LT XUD Text Root, with the default encoding (UTF-16).
xmlport 95894 "LT XUD Text Root Utf16"
{
    Direction = Both;
    Format = Xml;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Envelope)
        {
            NamespacePrefix = 'soap';
            textelement(Body)
            {
                NamespacePrefix = 'soap';
                tableelement(Rw; "LT Y83 Item")
                {
                    XmlName = 'Item';
                    fieldelement(Id; Rw.Id) { NamespacePrefix = 'tem'; }
                    fieldelement(Name; Rw.Name) { }
                }
            }
        }
    }
}

// Only the root has a prefix.
xmlport 95895 "LT XUD Root Only"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Envelope)
        {
            NamespacePrefix = 'soap';
            textelement(Body)
            {
                tableelement(Rw; "LT Y83 Item")
                {
                    XmlName = 'Item';
                    fieldelement(Id; Rw.Id) { }
                    fieldelement(Name; Rw.Name) { }
                }
            }
        }
    }
}

// The root has the prefix of the first namespace, the table element the prefix of the second.
xmlport 95896 "LT XUD Item Prefix"
{
    Direction = Both;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;
    Namespaces = soap = 'http://schemas.xmlsoap.org/soap/envelope/', tem = 'http://tempuri.org/';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Envelope)
        {
            NamespacePrefix = 'soap';
            textelement(Body)
            {
                NamespacePrefix = 'soap';
                tableelement(Rw; "LT Y83 Item")
                {
                    XmlName = 'Item';
                    NamespacePrefix = 'tem';
                    fieldelement(Id; Rw.Id) { }
                    fieldelement(Name; Rw.Name) { }
                }
            }
        }
    }
}

codeunit 95897 "LT XUD Namespace Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y83 Helper";
        Seen: Codeunit "BD XP State";

    [Test]
    procedure XUD_TableRoot_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95890, TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/">\r\n  <soap:Body>\r\n    <tem:Id>1</tem:Id>\r\n    <Name xmlns="urn:microsoft-dynamics-nav/xmlports/x95890">one</Name>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_TableRoot_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95890, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><tem:Id>7</tem:Id><Name>n7</Name></soap:Body></Envelope>', false));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95890, '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><tem:Id>8</tem:Id><Name>n8</Name></soap:Body></soap:Envelope>', false));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95890, '<Envelope><Body><Id>9</Id><Name>n9</Name></Body></Envelope>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_TextRoot_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95891, TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/">\r\n  <soap:Body>\r\n    <Item xmlns="urn:microsoft-dynamics-nav/xmlports/x95891">\r\n      <tem:Id>1</tem:Id>\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item xmlns="urn:microsoft-dynamics-nav/xmlports/x95891">\r\n      <tem:Id>2</tem:Id>\r\n      <Name>  two  </Name>\r\n    </Item>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_TextRoot_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95891, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><Item><tem:Id>7</tem:Id><Name>n7</Name></Item></soap:Body></Envelope>', false));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95891, '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><Item><tem:Id>8</tem:Id><Name>n8</Name></Item></soap:Body></soap:Envelope>', false));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95891, '<Envelope><Body><Item><Id>9</Id><Name>n9</Name></Item></Body></Envelope>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_RootSecond_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95892, TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://tempuri.org/">\r\n  <soap:Body>\r\n    <Item xmlns="urn:microsoft-dynamics-nav/xmlports/x95892">\r\n      <tem:Id>1</tem:Id>\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item xmlns="urn:microsoft-dynamics-nav/xmlports/x95892">\r\n      <tem:Id>2</tem:Id>\r\n      <Name>  two  </Name>\r\n    </Item>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_RootSecond_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95892, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://tempuri.org/"><soap:Body><Item><tem:Id>7</tem:Id><Name>n7</Name></Item></soap:Body></Envelope>', false));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95892, '<tem:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><Item><tem:Id>8</tem:Id><Name>n8</Name></Item></soap:Body></tem:Envelope>', false));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95892, '<Envelope><Body><Item><Id>9</Id><Name>n9</Name></Item></Body></Envelope>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_RootPlain_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95893, TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="urn:microsoft-dynamics-nav/xmlports/x95893">\r\n  <soap:Body>\r\n    <Item>\r\n      <tem:Id>1</tem:Id>\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item>\r\n      <tem:Id>2</tem:Id>\r\n      <Name>  two  </Name>\r\n    </Item>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_RootPlain_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95893, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><Item><tem:Id>7</tem:Id><Name>n7</Name></Item></soap:Body></Envelope>', false));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95893, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><Item><tem:Id>8</tem:Id><Name>n8</Name></Item></soap:Body></Envelope>', false));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95893, '<Envelope><Body><Item><Id>9</Id><Name>n9</Name></Item></Body></Envelope>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_TextRootUtf16_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95894, TextEncoding::UTF16));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/">\r\n  <soap:Body>\r\n    <Item xmlns="urn:microsoft-dynamics-nav/xmlports/x95894">\r\n      <tem:Id>1</tem:Id>\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item xmlns="urn:microsoft-dynamics-nav/xmlports/x95894">\r\n      <tem:Id>2</tem:Id>\r\n      <Name>  two  </Name>\r\n    </Item>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_TextRootUtf16_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95894, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><Item><tem:Id>7</tem:Id><Name>n7</Name></Item></soap:Body></Envelope>', true));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95894, '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><Item><tem:Id>8</tem:Id><Name>n8</Name></Item></soap:Body></soap:Envelope>', true));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95894, '<Envelope><Body><Item><Id>9</Id><Name>n9</Name></Item></Body></Envelope>', true));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_RootOnly_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95895, TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/">\r\n  <Body xmlns="urn:microsoft-dynamics-nav/xmlports/x95895">\r\n    <Item>\r\n      <Id>1</Id>\r\n      <Name>one</Name>\r\n    </Item>\r\n    <Item>\r\n      <Id>2</Id>\r\n      <Name>  two  </Name>\r\n    </Item>\r\n  </Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_RootOnly_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95895, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/"><Body><Item><Id>7</Id><Name>n7</Name></Item></Body></Envelope>', false));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95895, '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><Body><Item><Id>8</Id><Name>n8</Name></Item></Body></soap:Envelope>', false));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95895, '<Envelope><Body><Item><Id>9</Id><Name>n9</Name></Item></Body></Envelope>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_ItemPrefix_Export()
    begin
        Helper.Seed();
        Observer.Observe('export', Helper.TryExportRaw(95896, TextEncoding::UTF8));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>\r\n<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/">\r\n  <soap:Body>\r\n    <tem:Item>\r\n      <Id xmlns="urn:microsoft-dynamics-nav/xmlports/x95896">1</Id>\r\n      <Name xmlns="urn:microsoft-dynamics-nav/xmlports/x95896">one</Name>\r\n    </tem:Item>\r\n    <tem:Item>\r\n      <Id xmlns="urn:microsoft-dynamics-nav/xmlports/x95896">2</Id>\r\n      <Name xmlns="urn:microsoft-dynamics-nav/xmlports/x95896">  two  </Name>\r\n    </tem:Item>\r\n  </soap:Body>\r\n</Envelope>');
        Observer.Verify();
    end;

    [Test]
    procedure XUD_ItemPrefix_Import()
    begin
        Helper.Seed();
        Observer.Observe('import default', Helper.TryImport(95896, '<Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/" xmlns="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><tem:Item><Id>7</Id><Name>n7</Name></tem:Item></soap:Body></Envelope>', false));
        Observer.Observe('rows after default', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import prefixed', Helper.TryImport(95896, '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:tem="http://tempuri.org/"><soap:Body><tem:Item><Id>8</Id><Name>n8</Name></tem:Item></soap:Body></soap:Envelope>', false));
        Observer.Observe('rows after prefixed', Helper.Rows());
        Helper.Seed();
        Observer.Observe('import plain', Helper.TryImport(95896, '<Envelope><Body><Item><Id>9</Id><Name>n9</Name></Item></Body></Envelope>', false));
        Observer.Observe('rows after plain', Helper.Rows());
        Helper.Seed();
        Observer.Expect('import default', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after default', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import prefixed', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after prefixed', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
        Observer.Expect('import plain', 'error:The prefix  is not defined in the Namespaces property of the XMLPort.|XmlPortNodeProcess');
        Observer.Expect('rows after plain', '1/one/1.5/true/2024-03-05/5;2/  two  /2.005/false//6;');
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

    // Writer SQ (NP lane 2026-10-28): UseDefaultNamespace = true and no DefaultNamespace (xmlport 89580). The export writes BC's own namespace
    // urn:microsoft-dynamics-nav/xmlports/x<id>; the imports put the root in that namespace, in another one, in none, behind a prefix, and in that
    // namespace with children reset to no namespace.
    [Test]
    procedure SqUseDefaultNamespace_NoDefaultNamespace()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'export', 89580);
        Import(Observer, 'bc namespace', 89580, '<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x89580"><Item><Id>14</Id><Name>fourteen</Name></Item></Root>');
        Import(Observer, 'other namespace', 89580, '<Root xmlns="urn:other"><Item><Id>15</Id><Name>fifteen</Name></Item></Root>');
        Import(Observer, 'no namespace', 89580, '<Root><Item><Id>16</Id><Name>sixteen</Name></Item></Root>');
        Import(Observer, 'bc namespace prefixed', 89580, '<p:Root xmlns:p="urn:microsoft-dynamics-nav/xmlports/x89580"><p:Item><p:Id>17</p:Id><p:Name>seventeen</p:Name></p:Item></p:Root>');
        Import(Observer, 'bc namespace children none', 89580, '<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x89580"><Item xmlns=""><Id>18</Id><Name>eighteen</Name></Item></Root>');
        Import(Observer, 'other port namespace', 89580, '<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x81085"><Item><Id>19</Id><Name>nineteen</Name></Item></Root>');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x89580">|  <Item>|    <Id>1</Id>|    <Name>one</Name>|  </Item>|  <Item>|    <Id>2</Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('bc namespace', 'ok');
        Observer.Expect('bc namespace rows', '1/one/5;2/two/6;14/fourteen/0;');
        Observer.Expect('other namespace', 'error:The element <Root> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other namespace rows', '1/one/5;2/two/6;');
        Observer.Expect('no namespace', 'error:The element <Root> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('no namespace rows', '1/one/5;2/two/6;');
        Observer.Expect('bc namespace prefixed', 'ok');
        Observer.Expect('bc namespace prefixed rows', '1/one/5;2/two/6;17/seventeen/0;');
        Observer.Expect('bc namespace children none', 'error:Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:microsoft-dynamics-nav/xmlports/x89580'' has invalid child element ''Item''. List of possible elements expected: ''Item'' in namespace ''urn:microsoft-dynamics-nav/xmlports/x89580''.|XmlPortInvalidXml');
        Observer.Expect('bc namespace children none rows', '1/one/5;2/two/6;');
        Observer.Expect('other port namespace', 'error:The element <Root> cannot be found in the object description.|XmlPortElementNotFound');
        Observer.Expect('other port namespace rows', '1/one/5;2/two/6;');
        Observer.Verify();
    end;
}
