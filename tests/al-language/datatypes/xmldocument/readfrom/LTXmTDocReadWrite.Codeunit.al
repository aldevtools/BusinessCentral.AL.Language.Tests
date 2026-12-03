// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 73400 "LT XmT Doc ReadWrite"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure NL(): Text
    var
        Lf: Text[1];
    begin
        Lf[1] := 10;
        exit(Lf);
    end;

    local procedure Out(Doc: XmlDocument): Text
    var
        Txt: Text;
    begin
        Doc.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure ReadFrom_Simple()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        Txt: Text;
    begin
        Observer.Observe('ok', Format(XmlDocument.ReadFrom('<a><b>x</b></a>', Doc)));
        Observer.Observe('root', Format(Doc.GetRoot(Root)));
        Observer.Observe('rootname', Root.Name());
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('root', 'Yes');
        Observer.Expect('rootname', 'a');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b>x</b>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_WithDeclaration()
    var
        Doc: XmlDocument;
        Decl: XmlDeclaration;
        Txt: Text;
    begin
        Observer.Observe('ok', Format(XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8"?><a/>', Doc)));
        Observer.Observe('hasdecl', Format(Doc.GetDeclaration(Decl)));
        Observer.Observe('version', Decl.Version());
        Observer.Observe('encoding', Decl.Encoding());
        Observer.Observe('standalone', Decl.Standalone());
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('hasdecl', 'Yes');
        Observer.Expect('version', '1.0');
        Observer.Expect('encoding', 'utf-8');
        Observer.Expect('standalone', '');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-8"?>\r\n<a />');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_NoDeclaration()
    var
        Doc: XmlDocument;
        Decl: XmlDeclaration;
        Txt: Text;
    begin
        XmlDocument.ReadFrom('<a/>', Doc);
        Observer.Observe('hasdecl', Format(Doc.GetDeclaration(Decl)));
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('hasdecl', 'No');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a />');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Invalid()
    var
        Doc: XmlDocument;
    begin
        Observer.Observe('empty', Format(XmlDocument.ReadFrom('', Doc)));
        Observer.Observe('empty_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('notxml', Format(XmlDocument.ReadFrom('hello', Doc)));
        Observer.Observe('notxml_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('unclosed', Format(XmlDocument.ReadFrom('<a><b></a>', Doc)));
        Observer.Observe('unclosed_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('noend', Format(XmlDocument.ReadFrom('<a>', Doc)));
        Observer.Observe('noend_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('two_roots', Format(XmlDocument.ReadFrom('<a/><b/>', Doc)));
        Observer.Observe('two_roots_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('badattr', Format(XmlDocument.ReadFrom('<a x=1/>', Doc)));
        Observer.Observe('badattr_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('dupattr', Format(XmlDocument.ReadFrom('<a x="1" x="2"/>', Doc)));
        Observer.Observe('dupattr_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('badentity', Format(XmlDocument.ReadFrom('<a>&foo;</a>', Doc)));
        Observer.Observe('badentity_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('lt_in_text', Format(XmlDocument.ReadFrom('<a>1 < 2</a>', Doc)));
        Observer.Observe('lt_in_text_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('badprefix', Format(XmlDocument.ReadFrom('<p:a/>', Doc)));
        Observer.Observe('badprefix_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('badname', Format(XmlDocument.ReadFrom('<1a/>', Doc)));
        Observer.Observe('badname_err', GetLastErrorText());
        ClearLastError();
        Observer.Expect('empty', 'No');
        Observer.Expect('empty_err', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('notxml', 'No');
        Observer.Expect('notxml_err', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.');
        Observer.Expect('unclosed', 'No');
        Observer.Expect('unclosed_err', 'The following exception was encountered when processing XML data: ''The ''b'' start tag on line 1 position 5 does not match the end tag of ''a''. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Expect('noend', 'No');
        Observer.Expect('noend_err', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.');
        Observer.Expect('two_roots', 'No');
        Observer.Expect('two_roots_err', 'The following exception was encountered when processing XML data: ''There are multiple root elements. Line 1, position 6.'' at line 1 and position 6.');
        Observer.Expect('badattr', 'No');
        Observer.Expect('badattr_err', 'The following exception was encountered when processing XML data: ''''1'' is an unexpected token. The expected token is ''"'' or ''''''. Line 1, position 6.'' at line 1 and position 6.');
        Observer.Expect('dupattr', 'No');
        Observer.Expect('dupattr_err', 'The following exception was encountered when processing XML data: ''''x'' is a duplicate attribute name. Line 1, position 10.'' at line 1 and position 10.');
        Observer.Expect('badentity', 'No');
        Observer.Expect('badentity_err', 'The following exception was encountered when processing XML data: ''Reference to undeclared entity ''foo''. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('lt_in_text', 'No');
        Observer.Expect('lt_in_text_err', 'The following exception was encountered when processing XML data: ''Name cannot begin with the '' '' character, hexadecimal value 0x20. Line 1, position 7.'' at line 1 and position 7.');
        Observer.Expect('badprefix', 'No');
        Observer.Expect('badprefix_err', 'The following exception was encountered when processing XML data: ''''p'' is an undeclared prefix. Line 1, position 2.'' at line 1 and position 2.');
        Observer.Expect('badname', 'No');
        Observer.Expect('badname_err', 'The following exception was encountered when processing XML data: ''Name cannot begin with the ''1'' character, hexadecimal value 0x31. Line 1, position 2.'' at line 1 and position 2.');
        Observer.Verify();
    end;





    [Test]
    procedure ReadFrom_Invalid_Leading()
    var
        Doc: XmlDocument;
    begin
        Observer.Observe('leading_space_decl', Format(XmlDocument.ReadFrom(' <?xml version="1.0"?><a/>', Doc)));
        Observer.Observe('leading_space_decl_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('bad_version', Format(XmlDocument.ReadFrom('<?xml version="9.9"?><a/>', Doc)));
        Observer.Observe('bad_version_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('bad_encoding', Format(XmlDocument.ReadFrom('<?xml version="1.0" encoding="nope"?><a/>', Doc)));
        Observer.Observe('bad_encoding_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('text_after_root', Format(XmlDocument.ReadFrom('<a/>x', Doc)));
        Observer.Observe('text_after_root_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('comment_only', Format(XmlDocument.ReadFrom('<!-- c -->', Doc)));
        Observer.Observe('comment_only_err', GetLastErrorText());
        ClearLastError();
        Observer.Observe('dtd', Format(XmlDocument.ReadFrom('<!DOCTYPE a><a/>', Doc)));
        Observer.Observe('dtd_err', GetLastErrorText());
        ClearLastError();
        Observer.Expect('leading_space_decl', 'No');
        Observer.Expect('leading_space_decl_err', 'The following exception was encountered when processing XML data: ''Unexpected XML declaration. The XML declaration must be the first node in the document, and no whitespace characters are allowed to appear before it. Line 1, position 4.'' at line 1 and position 4.');
        Observer.Expect('bad_version', 'No');
        Observer.Expect('bad_version_err', 'The following exception was encountered when processing XML data: ''Version number ''9.9'' is invalid. Line 1, position 16.'' at line 1 and position 16.');
        Observer.Expect('bad_encoding', 'Yes');
        Observer.Expect('bad_encoding_err', '');
        Observer.Expect('text_after_root', 'No');
        Observer.Expect('text_after_root_err', 'The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 5.'' at line 1 and position 5.');
        Observer.Expect('comment_only', 'No');
        Observer.Expect('comment_only_err', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Expect('dtd', 'Yes');
        Observer.Expect('dtd_err', '');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Whitespace_Default()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a>' + NL() + '  <b/>' + NL() + '</a>', Doc);
        Observer.Observe('out', Out(Doc));
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Whitespace_Options()
    var
        Doc: XmlDocument;
        Opt: XmlReadOptions;
        Root: XmlElement;
        Nodes: XmlNodeList;
        Src: Text;
    begin
        Src := '<a>' + NL() + '  <b/>' + NL() + '</a>';
        Observer.Observe('default_preserve', Format(Opt.PreserveWhitespace()));
        Opt.PreserveWhitespace(true);
        Observer.Observe('set_preserve', Format(Opt.PreserveWhitespace()));
        XmlDocument.ReadFrom(Src, Opt, Doc);
        Doc.GetRoot(Root);
        Nodes := Root.GetChildNodes();
        Observer.Observe('preserve_children', Format(Nodes.Count()));
        Observer.Observe('preserve_out', Out(Doc));
        Opt.PreserveWhitespace(false);
        XmlDocument.ReadFrom(Src, Opt, Doc);
        Doc.GetRoot(Root);
        Nodes := Root.GetChildNodes();
        Observer.Observe('nopreserve_children', Format(Nodes.Count()));
        Observer.Observe('nopreserve_out', Out(Doc));
        Observer.Expect('default_preserve', 'No');
        Observer.Expect('set_preserve', 'Yes');
        Observer.Expect('preserve_children', '3');
        Observer.Expect('preserve_out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Expect('nopreserve_children', '3');
        Observer.Expect('nopreserve_out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Whitespace_TextNode()
    var
        Doc: XmlDocument;
        Opt: XmlReadOptions;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<a>  x  </a>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('default_inner', '[' + Root.InnerText() + ']');
        Opt.PreserveWhitespace(false);
        XmlDocument.ReadFrom('<a>  x  </a>', Opt, Doc);
        Doc.GetRoot(Root);
        Observer.Observe('nopreserve_inner', '[' + Root.InnerText() + ']');
        XmlDocument.ReadFrom('<a>   </a>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('blank_default', '[' + Root.InnerText() + ']');
        Opt.PreserveWhitespace(true);
        XmlDocument.ReadFrom('<a>   </a>', Opt, Doc);
        Doc.GetRoot(Root);
        Observer.Observe('blank_preserve', '[' + Root.InnerText() + ']');
        XmlDocument.ReadFrom('<a xml:space="preserve">  <b/>  </a>', Doc);
        Observer.Observe('xmlspace', Out(Doc));
        Observer.Expect('default_inner', '[  x  ]');
        Observer.Expect('nopreserve_inner', '[  x  ]');
        Observer.Expect('blank_default', '[   ]');
        Observer.Expect('blank_preserve', '[   ]');
        Observer.Expect('xmlspace', '<?xml version="1.0" encoding="utf-16"?>\r\n<a xml:space="preserve">  <b />  </a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream()
    var
        Doc: XmlDocument;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('<a><b>1</b></a>');
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Doc)));
        Doc.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b>1</b>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_Options()
    var
        Doc: XmlDocument;
        Opt: XmlReadOptions;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('<a>' + NL() + ' <b/></a>');
        Opt.PreserveWhitespace(true);
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Opt, Doc)));
        Observer.Observe('out', Out(Doc));
        Observer.Expect('ok', 'Yes');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n <b /></a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_Invalid()
    var
        Doc: XmlDocument;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('<a><b></a>');
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Doc)));
        Observer.Observe('err', GetLastErrorText());
        ClearLastError();
        TempBlob.CreateInStream(InS);
        Observer.Expect('ok', 'No');
        Observer.Expect('err', 'The following exception was encountered when processing XML data: ''The ''b'' start tag on line 1 position 5 does not match the end tag of ''a''. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Verify();
    end;

    // Issue 6049: the stream overload with options, PreserveWhitespace true and false, on a document with whitespace-only text nodes.
    [Test]
    procedure ReadFrom_InStream_Options_WhitespaceNodes()
    var
        Doc: XmlDocument;
        Opt: XmlReadOptions;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Root: XmlElement;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('<a>' + NL() + '  <b/>' + NL() + '</a>');
        Opt.PreserveWhitespace(true);
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok_true', Format(XmlDocument.ReadFrom(InS, Opt, Doc)));
        Doc.GetRoot(Root);
        Observer.Observe('children_true', Format(Root.GetChildNodes().Count()));
        Observer.Observe('out_true', Out(Doc));
        Opt.PreserveWhitespace(false);
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok_false', Format(XmlDocument.ReadFrom(InS, Opt, Doc)));
        Doc.GetRoot(Root);
        Observer.Observe('children_false', Format(Root.GetChildNodes().Count()));
        Observer.Observe('out_false', Out(Doc));
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok_none', Format(XmlDocument.ReadFrom(InS, Doc)));
        Doc.GetRoot(Root);
        Observer.Observe('children_none', Format(Root.GetChildNodes().Count()));
        Observer.Observe('out_none', Out(Doc));
        Observer.Expect('ok_true', 'Yes');
        Observer.Expect('children_true', '3');
        Observer.Expect('out_true', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Expect('ok_false', 'Yes');
        Observer.Expect('children_false', '3');
        Observer.Expect('out_false', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Expect('ok_none', 'Yes');
        Observer.Expect('children_none', '3');
        Observer.Expect('out_none', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_Options_Invalid()
    var
        Doc: XmlDocument;
        Opt: XmlReadOptions;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('<a><b></a>');
        Opt.PreserveWhitespace(true);
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Opt, Doc)));
        Observer.Observe('err', GetLastErrorText());
        ClearLastError();
        Observer.Expect('ok', 'No');
        Observer.Expect('err', 'The following exception was encountered when processing XML data: ''The ''b'' start tag on line 1 position 5 does not match the end tag of ''a''. Line 1, position 9.'' at line 1 and position 9.');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_InStream_Empty()
    var
        Doc: XmlDocument;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS);
        Observer.Observe('ok', Format(XmlDocument.ReadFrom(InS, Doc)));
        Observer.Observe('err', GetLastErrorText());
        ClearLastError();
        Observer.Expect('ok', 'No');
        Observer.Expect('err', 'The following exception was encountered when processing XML data: ''Root element is missing.'' at line 0 and position 0.');
        Observer.Verify();
    end;

    [Test]
    procedure Document_ReadFrom_Unicode_Entities()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<a>&lt;&gt;&amp;&quot;&apos;&#65;&#x42;&#8364;</a>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('inner', Root.InnerText());
        Observer.Observe('out', Out(Doc));
        Observer.Observe('innerxml', Root.InnerXml());
        Observer.Expect('inner', '<>&"''AB€');
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>&lt;&gt;&amp;"''AB€</a>');
        Observer.Expect('innerxml', '&lt;&gt;&amp;"''AB€');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Reuse_ReadFrom()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<a/>', Doc);
        XmlDocument.ReadFrom('<b/>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('second', Root.Name());
        Observer.Observe('bad_overwrites', Format(XmlDocument.ReadFrom('<c>', Doc)));
        Clear(Doc);
        Observer.Observe('cleared_root', Format(Doc.GetRoot(Root)));
        Observer.Expect('second', 'b');
        Observer.Expect('bad_overwrites', 'No');
        Observer.Expect('cleared_root', 'No');
        Observer.Verify();
    end;

    local procedure Kinds(Root: XmlElement): Text
    var
        Nodes: XmlNodeList;
        N: XmlNode;
        R: Text;
    begin
        Nodes := Root.GetChildNodes();
        R := Format(Nodes.Count()) + ':';
        foreach N in Nodes do
            if N.IsXmlElement() then
                R += 'element ' + N.AsXmlElement().Name() + ';'
            else
                if N.IsXmlText() then
                    R += 'text [' + N.AsXmlText().Value() + '];'
                else
                    R += 'other;';
        exit(R);
    end;

    // Corpus issue 671 item 91 (microsoft/AL#5881): the line breaks and indentation between elements of a document built with
    // TextBuilder.AppendLine, after ReadFrom without options and with PreserveWhitespace true and false.
    [Test]
    procedure ReadFrom_AppendLine_Whitespace_Nodes()
    var
        Doc: XmlDocument;
        Opt: XmlReadOptions;
        Root: XmlElement;
        TB: TextBuilder;
    begin
        TB.AppendLine('<root>');
        TB.AppendLine('  <a>1</a>');
        TB.AppendLine('  <b/>');
        TB.Append('</root>');
        XmlDocument.ReadFrom(TB.ToText(), Doc);
        Doc.GetRoot(Root);
        Observer.Observe('no_options', Kinds(Root));
        Opt.PreserveWhitespace(true);
        XmlDocument.ReadFrom(TB.ToText(), Opt, Doc);
        Doc.GetRoot(Root);
        Observer.Observe('preserve_true', Kinds(Root));
        Opt.PreserveWhitespace(false);
        XmlDocument.ReadFrom(TB.ToText(), Opt, Doc);
        Doc.GetRoot(Root);
        Observer.Observe('preserve_false', Kinds(Root));
        Observer.Observe('inner_text', Root.InnerText());
        Observer.Expect('no_options', '5:text [\n  ];element a;text [\n  ];element b;text [\n];');
        Observer.Expect('preserve_true', '5:text [\n  ];element a;text [\n  ];element b;text [\n];');
        Observer.Expect('preserve_false', '5:text [\n  ];element a;text [\n  ];element b;text [\n];');
        Observer.Expect('inner_text', '\n  1\n  \n');
        Observer.Verify();
    end;
}
