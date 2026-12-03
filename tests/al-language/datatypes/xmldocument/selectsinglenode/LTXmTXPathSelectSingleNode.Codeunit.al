// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73404
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57136 "LT XmT XPath SelectSingleNode"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Load(Src: Text; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(Src, Doc);
    end;

    [Test]
    procedure SelectSingleNode_Basic()
    var
        Doc: XmlDocument;
        N: XmlNode;
    begin
        Load('<a><b>1</b><b>2</b></a>', Doc);
        Observer.Observe('found', Format(Doc.SelectSingleNode('/a/b', N)));
        Observer.Observe('first', N.AsXmlElement().InnerText());
        Observer.Observe('second', Format(Doc.SelectSingleNode('/a/b[2]', N)));
        Observer.Observe('second_text', N.AsXmlElement().InnerText());
        Observer.Observe('missing', Format(Doc.SelectSingleNode('/a/zz', N)));
        Observer.Observe('attr_missing', Format(Doc.SelectSingleNode('/a/@x', N)));
        Observer.Observe('text', Format(Doc.SelectSingleNode('/a/b/text()', N)));
        Observer.Observe('text_kind', Format(N.IsXmlText()));
        asserterror Doc.SelectSingleNode('/a/[', N);
        Observer.ObserveError('invalid');
        Observer.Expect('found', 'Yes');
        Observer.Expect('first', '1');
        Observer.Expect('second', 'Yes');
        Observer.Expect('second_text', '2');
        Observer.Expect('missing', 'No');
        Observer.Expect('attr_missing', 'No');
        Observer.Expect('text', 'Yes');
        Observer.Expect('text_kind', 'Yes');
        Observer.Expect('invalid|text', 'Expression must evaluate to a node-set.');
        Observer.Expect('invalid|code', 'Xml:XPath');
        Observer.Verify();
    end;

    [Test]
    procedure SelectSingleNode_Missing_KeepsPrevious()
    var
        Doc: XmlDocument;
        N: XmlNode;
        Txt: Text;
    begin
        Load('<a><b>1</b></a>', Doc);
        Doc.SelectSingleNode('/a/b', N);
        asserterror Doc.SelectSingleNode('/a/zz', N);
        Observer.ObserveError('af186');
        Observer.Observe('after_miss_is_element', Format(N.IsXmlElement()));
        N.WriteTo(Txt);
        Observer.Observe('after_miss', Txt);
        Observer.Expect('af186|text', 'The XPath query ''/a/zz'' does not match any nodes.');
        Observer.Expect('af186|code', 'InvalidXPathSelection');
        Observer.Expect('after_miss_is_element', 'Yes');
        Observer.Expect('after_miss', '<b>1</b>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryIsText(N: XmlNode; var Result: Boolean)
    begin
        Result := N.IsXmlText();
    end;

    [TryFunction]
    local procedure TryWriteNode(N: XmlNode; var Result: Text)
    begin
        N.WriteTo(Result);
    end;

    // Corpus issue 671 item 100 (microsoft/AL#554): SelectSingleNode that finds nothing, into a node variable that was never assigned.
    [Test]
    procedure SelectSingleNode_Missing_Into_Unassigned()
    var
        Doc: XmlDocument;
        N: XmlNode;
        IsText: Boolean;
        Txt: Text;
    begin
        Load('<a><b>1</b></a>', Doc);
        Observer.Observe('found', Format(Doc.SelectSingleNode('/a/zz', N)));
        Observer.Observe('is_text_ok', Format(TryIsText(N, IsText)));
        Observer.ObserveError('is_text');
        Observer.Observe('is_text', Format(IsText));
        Observer.Observe('write_ok', Format(TryWriteNode(N, Txt)));
        Observer.ObserveError('write');
        Observer.Observe('write', '[' + Txt + ']');
        Observer.Expect('found', 'No');
        Observer.Expect('is_text_ok', 'Yes');
        Observer.Expect('is_text|text', '');
        Observer.Expect('is_text|code', '');
        Observer.Expect('is_text', 'No');
        Observer.Expect('write_ok', 'No');
        Observer.Expect('write|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('write|code', 'NotInitialized');
        Observer.Expect('write', '[]');
        Observer.Verify();
    end;

    // Corpus issue 671 item 101 (microsoft/AL#7955): from a node that SelectNodes returned, a path with a leading slash starts at the
    // document root, not at the node.
    [Test]
    procedure SelectSingleNode_From_Node_Leading_Slash()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
        Line: XmlNode;
        N: XmlNode;
    begin
        Load('<Header><Lines><Line><LineNumber>1</LineNumber></Line><Line><LineNumber>2</LineNumber></Line></Lines></Header>', Doc);
        Doc.SelectNodes('/Header/Lines/Line', L);
        Observer.Observe('lines', Format(L.Count()));
        L.Get(2, Line);
        Observer.Observe('abs_from_line', Format(Line.SelectSingleNode('/Line/LineNumber', N)));
        Observer.Observe('dot_rel', Format(Line.SelectSingleNode('./LineNumber', N)) + '|' + N.AsXmlElement().InnerText());
        Observer.Observe('plain_rel', Format(Line.SelectSingleNode('LineNumber', N)) + '|' + N.AsXmlElement().InnerText());
        Observer.Observe('abs_full', Format(Line.SelectSingleNode('/Header/Lines/Line/LineNumber', N)) + '|' + N.AsXmlElement().InnerText());
        Observer.Observe('descendant', Format(Line.SelectSingleNode('//LineNumber', N)) + '|' + N.AsXmlElement().InnerText());
        Observer.Observe('abs_nodes_from_line', Format(Line.SelectNodes('/Line/LineNumber', L)) + '|' + Format(L.Count()));
        Observer.Expect('lines', '2');
        Observer.Expect('abs_from_line', 'No');
        Observer.Expect('dot_rel', 'Yes|2');
        Observer.Expect('plain_rel', 'Yes|2');
        Observer.Expect('abs_full', 'Yes|1');
        Observer.Expect('descendant', 'Yes|1');
        Observer.Expect('abs_nodes_from_line', 'Yes|0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryTextValue(N: XmlNode; var Result: Text)
    begin
        Result := N.AsXmlText().Value();
    end;

    // Corpus issue 671 item 92 (microsoft/AL#596): text() on an empty element (<value/> and <value></value>).
    [Test]
    procedure SelectSingleNode_Text_Of_Empty_Element()
    var
        Doc: XmlDocument;
        Root: XmlElement;
        N: XmlNode;
        V: Text;
    begin
        Load('<keyvalueid><key>KEYNAME</key><value/></keyvalueid>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('key_text', Format(Root.SelectSingleNode('key/text()', N)) + '|' + Format(N.IsXmlText()) + '|' + N.AsXmlText().Value());
        Observer.Observe('self_closing', Format(Root.SelectSingleNode('value/text()', N)));
        Observer.Observe('self_closing_node_kind', Format(N.IsXmlText()) + '|' + Format(N.IsXmlElement()));
        Observer.Observe('self_closing_value_ok', Format(TryTextValue(N, V)) + '|[' + V + ']');
        Observer.ObserveError('self_closing_value');
        asserterror Root.SelectSingleNode('value/text()', N);
        Observer.ObserveError('self_closing_unused');
        Load('<keyvalueid><key>KEYNAME</key><value></value></keyvalueid>', Doc);
        Doc.GetRoot(Root);
        Observer.Observe('open_close', Format(Root.SelectSingleNode('value/text()', N)));
        Root.SelectSingleNode('value', N);
        Observer.Observe('element_inner', '[' + N.AsXmlElement().InnerText() + ']|' + Format(N.AsXmlElement().GetChildNodes().Count()));
        Observer.Expect('key_text', 'Yes|Yes|KEYNAME');
        Observer.Expect('self_closing', 'No');
        Observer.Expect('self_closing_node_kind', 'Yes|No');
        Observer.Expect('self_closing_value_ok', 'Yes|[KEYNAME]');
        Observer.Expect('self_closing_value|text', '');
        Observer.Expect('self_closing_value|code', '');
        Observer.Expect('self_closing_unused|text', 'The XPath query ''value/text()'' does not match any nodes.');
        Observer.Expect('self_closing_unused|code', 'InvalidXPathSelection');
        Observer.Expect('open_close', 'No');
        Observer.Expect('element_inner', '[]|0');
        Observer.Verify();
    end;
}
