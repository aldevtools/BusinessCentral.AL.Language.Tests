// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73401
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57123 "LT XmT Element Create"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Str(E: XmlElement): Text
    var
        Txt: Text;
    begin
        E.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure Create_Name()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a');
        Observer.Observe('name', E.Name());
        Observer.Observe('local', E.LocalName());
        Observer.Observe('ns', '[' + E.NamespaceUri() + ']');
        Observer.Observe('out', Str(E));
        Observer.Observe('empty', Format(E.IsEmpty()));
        Observer.Observe('haselements', Format(E.HasElements()));
        Observer.Observe('hasattrs', Format(E.HasAttributes()));
        Observer.Expect('name', 'a');
        Observer.Expect('local', 'a');
        Observer.Expect('ns', '[]');
        Observer.Expect('out', '<a />');
        Observer.Expect('empty', 'Yes');
        Observer.Expect('haselements', 'No');
        Observer.Expect('hasattrs', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Namespace()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a', 'urn:x');
        Observer.Observe('name', E.Name());
        Observer.Observe('local', E.LocalName());
        Observer.Observe('ns', E.NamespaceUri());
        Observer.Observe('out', Str(E));
        Observer.Expect('name', ':a');
        Observer.Expect('local', 'a');
        Observer.Expect('ns', 'urn:x');
        Observer.Expect('out', '<a xmlns="urn:x" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Content()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a', '', 'text');
        Observer.Observe('text', Str(E));
        E := XmlElement.Create('a', 'urn:x', XmlElement.Create('b'));
        Observer.Observe('child', Str(E));
        E := XmlElement.Create('a', '', XmlAttribute.Create('k', 'v'));
        Observer.Observe('attr', Str(E));
        E := XmlElement.Create('a', '', XmlAttribute.Create('k', 'v'), XmlText.Create('t'), XmlComment.Create('c'));
        Observer.Observe('mixed', Str(E));
        E := XmlElement.Create('a', '', XmlCData.Create('<x>'));
        Observer.Observe('cdata', Str(E));
        E := XmlElement.Create('a', '', XmlProcessingInstruction.Create('pi', 'data'));
        Observer.Observe('pi', Str(E));
        Observer.Expect('text', '<a>text</a>');
        Observer.Expect('child', '<a xmlns="urn:x">\r\n  <b xmlns="" />\r\n</a>');
        Observer.Expect('attr', '<a k="v" />');
        Observer.Expect('mixed', '<a k="v">t<!--c--></a>');
        Observer.Expect('cdata', '<a><![CDATA[<x>]]></a>');
        Observer.Expect('pi', '<a>\r\n  <?pi data?>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InvalidNames()
    var
        E: XmlElement;
    begin
        asserterror E := XmlElement.Create('');
        Observer.ObserveError('empty');
        asserterror E := XmlElement.Create('1a');
        Observer.ObserveError('digit_first');
        asserterror E := XmlElement.Create('a b');
        Observer.ObserveError('space');
        asserterror E := XmlElement.Create('a<b');
        Observer.ObserveError('lt');
        asserterror E := XmlElement.Create('a:b');
        Observer.ObserveError('colon');
        asserterror E := XmlElement.Create('a/b');
        Observer.ObserveError('slash');
        asserterror E := XmlElement.Create('-a');
        Observer.ObserveError('dash_first');
        asserterror E := XmlElement.Create('a&b');
        Observer.ObserveError('amp');
        E := XmlElement.Create('_a-b.c1');
        Observer.Observe('valid_chars', E.Name());
        E := XmlElement.Create('ä');
        Observer.Observe('unicode_name', E.Name());
        Observer.Expect('empty|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('empty|code', 'Argument');
        Observer.Expect('digit_first|text', 'The following exception was encountered when processing XML data: ''Name cannot begin with the ''1'' character, hexadecimal value 0x31.'' at line 0 and position 1.');
        Observer.Expect('digit_first|code', 'Xml:Xml');
        Observer.Expect('space|text', 'The following exception was encountered when processing XML data: ''The '' '' character, hexadecimal value 0x20, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('space|code', 'Xml:Xml');
        Observer.Expect('lt|text', 'The following exception was encountered when processing XML data: ''The ''<'' character, hexadecimal value 0x3C, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('lt|code', 'Xml:Xml');
        Observer.Expect('colon|text', 'The following exception was encountered when processing XML data: ''The '':'' character, hexadecimal value 0x3A, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('colon|code', 'Xml:Xml');
        Observer.Expect('slash|text', 'The following exception was encountered when processing XML data: ''The ''/'' character, hexadecimal value 0x2F, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('slash|code', 'Xml:Xml');
        Observer.Expect('dash_first|text', 'The following exception was encountered when processing XML data: ''Name cannot begin with the ''-'' character, hexadecimal value 0x2D.'' at line 0 and position 1.');
        Observer.Expect('dash_first|code', 'Xml:Xml');
        Observer.Expect('amp|text', 'The following exception was encountered when processing XML data: ''The ''&'' character, hexadecimal value 0x26, cannot be included in a name.'' at line 0 and position 2.');
        Observer.Expect('amp|code', 'Xml:Xml');
        Observer.Expect('valid_chars', '_a-b.c1');
        Observer.Expect('unicode_name', 'ä');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Escaping()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('a', '', '<&>"''');
        Observer.Observe('out', Str(E));
        Observer.Observe('inner', E.InnerText());
        Observer.Observe('innerxml', E.InnerXml());
        Observer.Expect('out', '<a>&lt;&amp;&gt;"''</a>');
        Observer.Expect('inner', '<&>"''');
        Observer.Expect('innerxml', '&lt;&amp;&gt;"''');
        Observer.Verify();
    end;

    // Corpus issue 671 item 97 (microsoft/AL#5851): in XmlElement.Create(Name, Text) the second text is the namespace URI, also when
    // it is no URI.
    [Test]
    procedure Create_Second_Text_Is_Namespace()
    var
        E: XmlElement;
    begin
        E := XmlElement.Create('name', 'content');
        Observer.Observe('two_texts_out', Str(E));
        Observer.Observe('two_texts_ns', '[' + E.NamespaceUri() + ']');
        Observer.Observe('two_texts_inner', '[' + E.InnerText() + ']');
        E := XmlElement.Create('name', 'content', 'x');
        Observer.Observe('three_texts_out', Str(E));
        E := XmlElement.Create('name', XmlText.Create('content'));
        Observer.Observe('xmltext_out', Str(E));
        Observer.Expect('two_texts_out', '<name xmlns="content" />');
        Observer.Expect('two_texts_ns', '[content]');
        Observer.Expect('two_texts_inner', '[]');
        Observer.Expect('three_texts_out', '<name xmlns="content">x</name>');
        Observer.Expect('xmltext_out', '<name>content</name>');
        Observer.Verify();
    end;
}
