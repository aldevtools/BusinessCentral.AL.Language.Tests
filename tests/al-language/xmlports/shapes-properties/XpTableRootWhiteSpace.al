// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-preservewhitespace-property
// Scope: in-scope
// Fixtures used: XTW Helper (XpExportShapeHelper.al)
// Probe: the export of an Xml port whose root is a table element, with and without Namespaces and PreserveWhiteSpace:
//   spaces at the start and end of a value, empty elements and line ends inside values. Each expected text is the Base64
//   of the exported bytes.
// The four tests XTW_NsDefault*, XTW_NsPrefixed*, XTW_NsLineEnd* are the four ports of al-runner issue 12289 (the
//   reporter's report text), who measured the same bytes on BC 27.5 and 29.2.
// BC versions: 27, 28, 29

// Reporter's port NsDefaultPreserve.
xmlport 96401 "XTW Ns Default PWS"
{
    Direction = Export;
    Encoding = UTF8;
    Namespaces = "" = 'urn:repro:invoice', cbc = 'urn:repro:basic';
    PreserveWhiteSpace = true;
    UseRequestPage = false;

    schema
    {
        tableelement(Head; Integer)
        {
            MaxOccurs = Once;
            XmlName = 'Invoice';
            SourceTableView = sorting(Number) where(Number = filter(1 ..));
            textelement(Lead)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Lead := '  lead'; end;
            }
            textelement(Trail)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Trail := 'trail  '; end;
            }
            textelement(Blank)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Blank := '   '; end;
            }
            textelement(Empty)
            {
                NamespacePrefix = 'cbc';
            }
            textelement(Grp)
            {
                NamespacePrefix = 'cbc';
                textattribute(kind)
                {
                    trigger OnBeforePassVariable() begin kind := ' x '; end;
                }
                textelement(Inner)
                {
                    NamespacePrefix = 'cbc';
                    trigger OnBeforePassVariable() begin Inner := 'y'; end;
                }
            }
        }
    }
}

// Reporter's port NsDefaultNoPreserve.
xmlport 96402 "XTW Ns Default NoPWS"
{
    Direction = Export;
    Encoding = UTF8;
    Namespaces = "" = 'urn:repro:invoice', cbc = 'urn:repro:basic';
    UseRequestPage = false;

    schema
    {
        tableelement(Head; Integer)
        {
            MaxOccurs = Once;
            XmlName = 'Invoice';
            SourceTableView = sorting(Number) where(Number = filter(1 ..));
            textelement(Lead)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Lead := '  lead'; end;
            }
            textelement(Trail)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Trail := 'trail  '; end;
            }
            textelement(Blank)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Blank := '   '; end;
            }
            textelement(Empty)
            {
                NamespacePrefix = 'cbc';
            }
            textelement(Grp)
            {
                NamespacePrefix = 'cbc';
                textattribute(kind)
                {
                    trigger OnBeforePassVariable() begin kind := ' x '; end;
                }
                textelement(Inner)
                {
                    NamespacePrefix = 'cbc';
                    trigger OnBeforePassVariable() begin Inner := 'y'; end;
                }
            }
        }
    }
}

// Reporter's port NsPrefixedPreserve.
xmlport 96403 "XTW Ns Prefixed PWS"
{
    Direction = Export;
    Encoding = UTF8;
    Namespaces = rsm = 'urn:repro:document', ram = 'urn:repro:basic';
    PreserveWhiteSpace = true;
    UseRequestPage = false;

    schema
    {
        tableelement(Head; Integer)
        {
            MaxOccurs = Once;
            NamespacePrefix = 'rsm';
            XmlName = 'Invoice';
            SourceTableView = sorting(Number) where(Number = filter(1 ..));
            textelement(Lead)
            {
                NamespacePrefix = 'ram';
                trigger OnBeforePassVariable() begin Lead := '  lead'; end;
            }
            textelement(Trail)
            {
                NamespacePrefix = 'ram';
                trigger OnBeforePassVariable() begin Trail := 'trail  '; end;
            }
            textelement(Blank)
            {
                NamespacePrefix = 'ram';
                trigger OnBeforePassVariable() begin Blank := '   '; end;
            }
            textelement(Empty)
            {
                NamespacePrefix = 'ram';
            }
            textelement(Grp)
            {
                NamespacePrefix = 'ram';
                textattribute(kind)
                {
                    trigger OnBeforePassVariable() begin kind := ' x '; end;
                }
                textelement(Inner)
                {
                    NamespacePrefix = 'ram';
                    trigger OnBeforePassVariable() begin Inner := 'y'; end;
                }
            }
        }
    }
}

// Reporter's port NsLineEndPreserve.
xmlport 96442 "XTW Ns LineEnd PWS"
{
    Direction = Export;
    Encoding = UTF8;
    Namespaces = "" = 'urn:repro:invoice', cbc = 'urn:repro:basic';
    PreserveWhiteSpace = true;
    UseRequestPage = false;

    schema
    {
        tableelement(Head; Integer)
        {
            MaxOccurs = Once;
            XmlName = 'Invoice';
            SourceTableView = sorting(Number) where(Number = filter(1 ..));
            textelement(Lead)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Lead := '  lead'; end;
            }
            textelement(Trail)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Trail := 'trail  '; end;
            }
            textelement(Blank)
            {
                NamespacePrefix = 'cbc';
                trigger OnBeforePassVariable() begin Blank := '   '; end;
            }
            textelement(Empty)
            {
                NamespacePrefix = 'cbc';
            }
            textelement(Grp)
            {
                NamespacePrefix = 'cbc';
                textattribute(kind)
                {
                    trigger OnBeforePassVariable() begin kind := ' x '; end;
                }
                textelement(Inner)
                {
                    NamespacePrefix = 'cbc';
                    trigger OnBeforePassVariable()
                    var
                        H: Codeunit "XTW Helper";
                    begin
                        Inner := 'a' + H.Cr() + H.Lf() + 'b' + H.Lf() + 'c' + H.Tab() + 'd';
                    end;
                }
            }
        }
    }
}

codeunit 77603 "XTW Root Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "XTW Helper";

    [Test]
    procedure XTW_NsDefaultPreserve_Export()
    begin
        Helper.Check(Helper.Export(96401), 'PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiIHN0YW5kYWxvbmU9Im5vIj8+DQo8SW52b2ljZSB4bWxuczpjYmM9InVybjpyZXBybzpiYXNpYyIgeG1sbnM9InVybjpyZXBybzppbnZvaWNlIj4NCiAgPGNiYzpMZWFkPiAgbGVhZDwvY2JjOkxlYWQ+DQogIDxjYmM6VHJhaWw+dHJhaWwgIDwvY2JjOlRyYWlsPg0KICA8Y2JjOkJsYW5rPiAgIDwvY2JjOkJsYW5rPg0KICA8Y2JjOkVtcHR5IC8+DQogIDxjYmM6R3JwIGtpbmQ9IiB4ICI+DQogICAgPGNiYzpJbm5lcj55PC9jYmM6SW5uZXI+DQogIDwvY2JjOkdycD4NCjwvSW52b2ljZT4=');
    end;

    [Test]
    procedure XTW_NsDefaultNoPreserve_Export()
    begin
        Helper.Check(Helper.Export(96402), 'PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiIHN0YW5kYWxvbmU9Im5vIj8+DQo8SW52b2ljZSB4bWxuczpjYmM9InVybjpyZXBybzpiYXNpYyIgeG1sbnM9InVybjpyZXBybzppbnZvaWNlIj4NCiAgPGNiYzpMZWFkPiAgbGVhZDwvY2JjOkxlYWQ+DQogIDxjYmM6VHJhaWw+dHJhaWwgIDwvY2JjOlRyYWlsPg0KICA8Y2JjOkJsYW5rPiAgIDwvY2JjOkJsYW5rPg0KICA8Y2JjOkVtcHR5IC8+DQogIDxjYmM6R3JwIGtpbmQ9IiB4ICI+DQogICAgPGNiYzpJbm5lcj55PC9jYmM6SW5uZXI+DQogIDwvY2JjOkdycD4NCjwvSW52b2ljZT4=');
    end;

    [Test]
    procedure XTW_NsPrefixedPreserve_Export()
    begin
        Helper.Check(Helper.Export(96403), 'PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiIHN0YW5kYWxvbmU9Im5vIj8+DQo8cnNtOkludm9pY2UgeG1sbnM6cnNtPSJ1cm46cmVwcm86ZG9jdW1lbnQiIHhtbG5zOnJhbT0idXJuOnJlcHJvOmJhc2ljIj4NCiAgPHJhbTpMZWFkPiAgbGVhZDwvcmFtOkxlYWQ+DQogIDxyYW06VHJhaWw+dHJhaWwgIDwvcmFtOlRyYWlsPg0KICA8cmFtOkJsYW5rPiAgIDwvcmFtOkJsYW5rPg0KICA8cmFtOkVtcHR5IC8+DQogIDxyYW06R3JwIGtpbmQ9IiB4ICI+DQogICAgPHJhbTpJbm5lcj55PC9yYW06SW5uZXI+DQogIDwvcmFtOkdycD4NCjwvcnNtOkludm9pY2U+');
    end;

    [Test]
    procedure XTW_NsLineEndPreserve_Export()
    begin
        Helper.Check(Helper.Export(96442), 'PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiIHN0YW5kYWxvbmU9Im5vIj8+DQo8SW52b2ljZSB4bWxuczpjYmM9InVybjpyZXBybzpiYXNpYyIgeG1sbnM9InVybjpyZXBybzppbnZvaWNlIj4NCiAgPGNiYzpMZWFkPiAgbGVhZDwvY2JjOkxlYWQ+DQogIDxjYmM6VHJhaWw+dHJhaWwgIDwvY2JjOlRyYWlsPg0KICA8Y2JjOkJsYW5rPiAgIDwvY2JjOkJsYW5rPg0KICA8Y2JjOkVtcHR5IC8+DQogIDxjYmM6R3JwIGtpbmQ9IiB4ICI+DQogICAgPGNiYzpJbm5lcj5hDQpiDQpjCWQ8L2NiYzpJbm5lcj4NCiAgPC9jYmM6R3JwPg0KPC9JbnZvaWNlPg==');
    end;
}
