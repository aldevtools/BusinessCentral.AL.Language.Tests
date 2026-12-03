// Observe-only probes (writer A). Rows: XML WriteTo shape, whitespace, adjacent text, add parent copy/share, root/parent,
// XPath, ReadFrom invalid, DocumentType, ReadFrom(InStream).
codeunit 57061 "PA Xml Contracts WriteTo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Vis(T: Text): Text
    var
        Lf: Text;
        Cr: Text;
        Tb: Text;
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        Tb[1] := 9;
        T := T.Replace(Cr, '<CR>');
        T := T.Replace(Lf, '<LF>');
        T := T.Replace(Tb, '<TAB>');
        exit(T);
    end;

    local procedure Written(Doc: XmlDocument): Text
    var
        T: Text;
    begin
        Doc.WriteTo(T);
        exit(Vis(T));
    end;

    [Test]
    procedure WriteTo_DeclarationAndIndent()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        Child: XmlElement;
        Grand: XmlElement;
    begin
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('root');
        Child := XmlElement.Create('child');
        Grand := XmlElement.Create('grand');
        Child.Add(Grand);
        Root.Add(Child);
        Root.Add(XmlElement.Create('empty'));
        Doc.Add(Root);
        O.Observe('no_declaration', Written(Doc));
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', 'yes'));
        O.Observe('declaration_utf8_yes', Written(Doc));
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-16', ''));
        O.Observe('declaration_utf16_no_standalone', Written(Doc));
        Doc.SetDeclaration(XmlDeclaration.Create('1.0', '', 'no'));
        O.Observe('declaration_no_encoding', Written(Doc));
        O.Expect('no_declaration', '<?xml version="1.0" encoding="utf-16"?><CR><LF><root><CR><LF>  <child><CR><LF>    <grand /><CR><LF>  </child><CR><LF>  <empty /><CR><LF></root>');
        O.Expect('declaration_utf8_yes', '<?xml version="1.0" encoding="utf-8" standalone="yes"?><CR><LF><root><CR><LF>  <child><CR><LF>    <grand /><CR><LF>  </child><CR><LF>  <empty /><CR><LF></root>');
        O.Expect('declaration_utf16_no_standalone', '<?xml version="1.0" encoding="utf-16" standalone=""?><CR><LF><root><CR><LF>  <child><CR><LF>    <grand /><CR><LF>  </child><CR><LF>  <empty /><CR><LF></root>');
        O.Expect('declaration_no_encoding', '<?xml version="1.0" encoding="" standalone="no"?><CR><LF><root><CR><LF>  <child><CR><LF>    <grand /><CR><LF>  </child><CR><LF>  <empty /><CR><LF></root>');
        O.Verify();
    end;

    [Test]
    procedure WriteTo_TextAndMixedContent()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        E1: XmlElement;
        E2: XmlElement;
        E3: XmlElement;
    begin
        Root := XmlElement.Create('root');
        E1 := XmlElement.Create('withtext');
        E1.Add(XmlText.Create('hello'));
        E2 := XmlElement.Create('withcdata');
        E2.Add(XmlCData.Create('<raw>&'));
        E3 := XmlElement.Create('withws');
        E3.Add(XmlText.Create('  '));
        Root.Add(E1);
        Root.Add(E2);
        Root.Add(E3);
        Root.Add(XmlComment.Create('note'));
        Root.Add(XmlProcessingInstruction.Create('pi', 'data'));
        Doc.Add(Root);
        O.Observe('mixed', Written(Doc));
        E1.Add(XmlElement.Create('inner'));
        O.Observe('text_then_element_child', Written(Doc));
        O.Expect('mixed', '<?xml version="1.0" encoding="utf-16"?><CR><LF><root><CR><LF>  <withtext>hello</withtext><CR><LF>  <withcdata><![CDATA[<raw>&]]></withcdata><CR><LF>  <withws>  </withws><CR><LF>  <!--note--><CR><LF>  <?pi data?><CR><LF></root>');
        O.Expect('text_then_element_child', '<?xml version="1.0" encoding="utf-16"?><CR><LF><root><CR><LF>  <withtext>hello<inner /></withtext><CR><LF>  <withcdata><![CDATA[<raw>&]]></withcdata><CR><LF>  <withws>  </withws><CR><LF>  <!--note--><CR><LF>  <?pi data?><CR><LF></root>');
        O.Verify();
    end;

    [Test]
    procedure WriteTo_EscapesAndAttributes()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        Tb: Text;
        Lf: Text;
    begin
        Tb[1] := 9;
        Lf[1] := 10;
        Root := XmlElement.Create('root');
        Root.SetAttribute('q', 'a"b<c>d&e''f');
        Root.SetAttribute('ctl', 'x' + Tb + 'y' + Lf + 'z');
        Root.SetAttribute('empty', '');
        Root.Add(XmlText.Create('t<>&"''' + Tb + Lf + 'end'));
        Doc.Add(Root);
        O.Observe('escaped', Written(Doc));
        O.Observe('innerxml', Vis(Root.InnerXml()));
        O.Observe('outerxml_via_writeto', Written(Doc));
        O.Expect('escaped', '<?xml version="1.0" encoding="utf-16"?><CR><LF><root q="a&quot;b&lt;c&gt;d&amp;e''f" ctl="x&#x9;y&#xA;z" empty="">t&lt;&gt;&amp;"''<TAB><CR><LF>end</root>');
        O.Expect('innerxml', 't&lt;&gt;&amp;"''<TAB><LF>end');
        O.Expect('outerxml_via_writeto', '<?xml version="1.0" encoding="utf-16"?><CR><LF><root q="a&quot;b&lt;c&gt;d&amp;e''f" ctl="x&#x9;y&#xA;z" empty="">t&lt;&gt;&amp;"''<TAB><CR><LF>end</root>');
        O.Verify();
    end;

    [Test]
    procedure WriteTo_EmptyElementFromParsedText()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a></a>', Doc);
        O.Observe('parsed_a_open_close', Written(Doc));
        XmlDocument.ReadFrom('<a/>', Doc);
        O.Observe('parsed_a_selfclose', Written(Doc));
        XmlDocument.ReadFrom('<a><b></b><c/><d> </d></a>', Doc);
        O.Observe('parsed_nested_empty_forms', Written(Doc));
        O.Expect('parsed_a_open_close', '<?xml version="1.0" encoding="utf-16"?><CR><LF><a></a>');
        O.Expect('parsed_a_selfclose', '<?xml version="1.0" encoding="utf-16"?><CR><LF><a />');
        O.Expect('parsed_nested_empty_forms', '<?xml version="1.0" encoding="utf-16"?><CR><LF><a><CR><LF>  <b></b><CR><LF>  <c /><CR><LF>  <d> </d><CR><LF></a>');
        O.Verify();
    end;
}
