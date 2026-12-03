// Observe-only probes (writer A). Rows: XML WriteTo shape, whitespace, adjacent text, add parent copy/share, root/parent,
// XPath, ReadFrom invalid, DocumentType, ReadFrom(InStream).
codeunit 69802 "PA Xml Contracts"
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
    procedure Whitespace_PreservedInAndOutsideRoot()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        Nodes: XmlNodeList;
        Lf: Text;
    begin
        Lf[1] := 10;
        XmlDocument.ReadFrom(Lf + '  <r>' + Lf + '    <a>x</a>' + Lf + '  </r>' + Lf, Doc);
        Doc.GetRoot(Root);
        O.Observe('written', Written(Doc));
        Nodes := Doc.GetChildNodes();
        O.Observe('doc_childnodes_count', Format(Nodes.Count()));
        Nodes := Root.GetChildNodes();
        O.Observe('root_childnodes_count', Format(Nodes.Count()));
        O.Observe('root_innerxml', Vis(Root.InnerXml()));
        O.Observe('root_innertext', Vis(Root.InnerText()));
        O.Expect('written', '<?xml version="1.0" encoding="utf-16"?><CR><LF>  <r><CR><LF>    <a>x</a><CR><LF>  </r><CR><LF>');
        O.Expect('doc_childnodes_count', '3');
        O.Expect('root_childnodes_count', '3');
        O.Expect('root_innerxml', '<LF>    <a>x</a><LF>  ');
        O.Expect('root_innertext', '<LF>    x<LF>  ');
        O.Verify();
    end;

    [Test]
    procedure AdjacentTextNodes_NotMerged()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        Root := XmlElement.Create('r');
        Root.Add('a');
        Root.Add(XmlText.Create('b'));
        Root.Add('c');
        Doc.Add(Root);
        O.Observe('children_count', Format(Root.GetChildNodes().Count()));
        O.Observe('written', Written(Doc));
        O.Observe('innertext', Root.InnerText());
        O.Expect('children_count', '2');
        O.Expect('written', '<?xml version="1.0" encoding="utf-16"?><CR><LF><r>abc</r>');
        O.Expect('innertext', 'abc');
        O.Verify();
    end;

    [Test]
    procedure GetParent_RootAndDetached_ResultUsed()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        Detached: XmlElement;
        P: XmlElement;
        D: XmlDocument;
        Ns: Text;
    begin
        XmlDocument.ReadFrom('<r xmlns:p="urn:p"><c/></r>', Doc);
        Doc.GetRoot(Root);
        O.Observe('root_getparent', Format(Root.GetParent(P)));
        Detached := XmlElement.Create('d');
        O.Observe('detached_getdocument', Format(Detached.GetDocument(D)));
        O.Observe('root_getdocument', Format(Root.GetDocument(D)));
        O.Observe('ns_of_prefix_p', Format(Root.GetNamespaceOfPrefix('p', Ns)) + ' ' + Ns);
        O.Observe('ns_of_prefix_unknown', Format(Root.GetNamespaceOfPrefix('zz', Ns)) + ' ' + Ns);
        O.Observe('ns_of_prefix_empty', Format(Root.GetNamespaceOfPrefix('', Ns)) + ' ' + Ns);
        O.Expect('root_getparent', 'No');
        O.Expect('detached_getdocument', 'No');
        O.Expect('root_getdocument', 'Yes');
        O.Expect('ns_of_prefix_p', 'Yes urn:p');
        O.Expect('ns_of_prefix_unknown', 'No urn:p');
        O.Expect('ns_of_prefix_empty', 'No urn:p');
        O.Verify();
    end;

    [Test]
    procedure GetParent_Root_Statement()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        P: XmlElement;
    begin
        XmlDocument.ReadFrom('<r/>', Doc);
        Doc.GetRoot(Root);
        asserterror Root.GetParent(P);
        O.ObserveError('root_getparent_statement');
        O.Expect('root_getparent_statement|text', 'The XML node is not set.');
        O.Expect('root_getparent_statement|code', 'XmlNodeNotFound');
        O.Verify();
    end;

    [Test]
    procedure GetDocument_Detached_Statement()
    var
        O: Codeunit "Probe Observer";
        E: XmlElement;
        D: XmlDocument;
    begin
        E := XmlElement.Create('d');
        asserterror E.GetDocument(D);
        O.ObserveError('detached_getdocument_statement');
        O.Expect('detached_getdocument_statement|text', 'The XML node is not set.');
        O.Expect('detached_getdocument_statement|code', 'XmlNodeNotFound');
        O.Verify();
    end;

    [Test]
    procedure XPath_CountsForPaths()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Paths: List of [Text];
        P: Text;
    begin
        XmlDocument.ReadFrom('<r a="1"><x a="v">t1</x><x a="w">t2</x><y><x a="v">t3</x></y><z/>tail</r>', Doc);
        Paths.Add('/r');
        Paths.Add('/r/*');
        Paths.Add('/r/x');
        Paths.Add('//x');
        Paths.Add('/r/x[1]');
        Paths.Add('/r/x[last()]');
        Paths.Add('/r/x[@a=''v'']');
        Paths.Add('//x[@a=''v'']');
        Paths.Add('/r/@a');
        Paths.Add('/r/x/text()');
        Paths.Add('/r/text()');
        Paths.Add('/r/y/..');
        Paths.Add('/r/.');
        Paths.Add('//*[local-name()=''x'']');
        Paths.Add('/r/x[0]');
        Paths.Add('/r/x[position()=2]');
        Paths.Add('/r/x[2]/@a');
        Paths.Add('/r/following-sibling::z');
        Paths.Add('/r/x | /r/z');
        Paths.Add('/r/x[text()=''t2'']');
        Paths.Add('count(/r/x)');
        Paths.Add('/r/x/..');
        Paths.Add('//comment()');
        Paths.Add('//node()');
        foreach P in Paths do
            O.Observe('xpath_[' + P + ']', XPathCount(Doc, P));
        O.Expect('xpath_[/r]', 'count=1 r');
        O.Expect('xpath_[/r/*]', 'count=4 x');
        O.Expect('xpath_[/r/x]', 'count=2 x');
        O.Expect('xpath_[//x]', 'count=3 x');
        O.Expect('xpath_[/r/x[1]]', 'count=1 x');
        O.Expect('xpath_[/r/x[last()]]', 'count=1 x');
        O.Expect('xpath_[/r/x[@a=''v'']]', 'count=1 x');
        O.Expect('xpath_[//x[@a=''v'']]', 'count=2 x');
        O.Expect('xpath_[/r/@a]', 'ERR:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute to Microsoft.Dynamics.Nav.Runtime.NavXmlElement./Conversion');
        O.Expect('xpath_[/r/x/text()]', 'ERR:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlText to Microsoft.Dynamics.Nav.Runtime.NavXmlElement./Conversion');
        O.Expect('xpath_[/r/text()]', 'ERR:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlText to Microsoft.Dynamics.Nav.Runtime.NavXmlElement./Conversion');
        O.Expect('xpath_[/r/y/..]', 'count=1 r');
        O.Expect('xpath_[/r/.]', 'count=1 r');
        O.Expect('xpath_[//*[local-name()=''x'']]', 'count=3 x');
        O.Expect('xpath_[/r/x[0]]', 'count=0');
        O.Expect('xpath_[/r/x[position()=2]]', 'count=1 x');
        O.Expect('xpath_[/r/x[2]/@a]', 'ERR:Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute to Microsoft.Dynamics.Nav.Runtime.NavXmlElement./Conversion');
        O.Expect('xpath_[/r/following-sibling::z]', 'count=0');
        O.Expect('xpath_[/r/x | /r/z]', 'count=3 x');
        O.Expect('xpath_[/r/x[text()=''t2'']]', 'count=1 x');
        O.Expect('xpath_[count(/r/x)]', 'count=0');
        O.Expect('xpath_[/r/x/..]', 'count=1 r');
        O.Expect('xpath_[//comment()]', 'count=0');
        O.Expect('xpath_[//node()]', 'count=10 r');
        O.Verify();
    end;

    local procedure XPathCount(Doc: XmlDocument; P: Text): Text
    var
        R: Text;
    begin
        if XPathCountF(Doc, P, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure XPathCountF(Doc: XmlDocument; P: Text; var R: Text)
    var
        Nodes: XmlNodeList;
        N: XmlNode;
        I: Integer;
    begin
        if not Doc.SelectNodes(P, Nodes) then begin
            R := 'selectnodes=false';
            exit;
        end;
        R := 'count=' + Format(Nodes.Count());
        for I := 1 to Nodes.Count() do begin
            Nodes.Get(I, N);
            R += ' ' + N.AsXmlElement().Name();
            exit;
        end;
    end;

    [Test]
    procedure XPath_MalformedStatement()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Paths: List of [Text];
        P: Text;
    begin
        XmlDocument.ReadFrom('<r><x/></r>', Doc);
        Paths.Add('/r/@@@');
        Paths.Add('/r[');
        Paths.Add('');
        Paths.Add('//');
        Paths.Add('/r/x[');
        Paths.Add('p:x');
        Paths.Add('/r/p:x');
        Paths.Add('count(');
        Paths.Add('/r/x[1');
        Paths.Add('1+');
        Paths.Add('/r/unknownfunc()');
        Paths.Add('$var');
        foreach P in Paths do
            O.Observe('xpath_error_[' + P + ']', XPathStatement(Doc, P));
        O.Expect('xpath_error_[/r/@@@]', 'no error');
        O.Expect('xpath_error_[/r[]', 'no error');
        O.Expect('xpath_error_[]', 'no error');
        O.Expect('xpath_error_[//]', 'no error');
        O.Expect('xpath_error_[/r/x[]', 'no error');
        O.Expect('xpath_error_[p:x]', 'no error');
        O.Expect('xpath_error_[/r/p:x]', 'no error');
        O.Expect('xpath_error_[count(]', 'no error');
        O.Expect('xpath_error_[/r/x[1]', 'no error');
        O.Expect('xpath_error_[1+]', 'no error');
        O.Expect('xpath_error_[/r/unknownfunc()]', 'no error');
        O.Expect('xpath_error_[$var]', 'no error');
        O.Verify();
    end;

    local procedure XPathStatement(Doc: XmlDocument; P: Text): Text
    var
        Nodes: XmlNodeList;
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TrySelect(Doc, P);
        if Ok then
            exit('no error');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TrySelect(Doc: XmlDocument; P: Text)
    var
        Nodes: XmlNodeList;
        Ok: Boolean;
    begin
        Ok := Doc.SelectNodes(P, Nodes);
    end;

    [Test]
    procedure DocumentType_WithoutDoctype()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Dt: XmlDocumentType;
    begin
        XmlDocument.ReadFrom('<a/>', Doc);
        O.Observe('getdocumenttype_bool', Format(Doc.GetDocumentType(Dt)));
        asserterror Doc.GetDocumentType(Dt);
        O.ObserveError('getdocumenttype_statement');
        O.Expect('getdocumenttype_bool', 'No');
        O.Expect('getdocumenttype_statement|text', 'The XML node is not set.');
        O.Expect('getdocumenttype_statement|code', 'XmlNodeNotFound');
        O.Verify();
    end;

    [Test]
    procedure DocumentType_ReadWithDoctype()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Dt: XmlDocumentType;
        Ok: Boolean;
    begin
        Ok := XmlDocument.ReadFrom('<!DOCTYPE a [<!ELEMENT a EMPTY>]><a/>', Doc);
        O.Observe('readfrom_with_doctype_bool', Format(Ok));
        if Ok then begin
            O.Observe('getdocumenttype_bool', Format(Doc.GetDocumentType(Dt)));
            O.Observe('written', Written(Doc));
        end else
            O.Observe('last_error', GetLastErrorText());
        Ok := XmlDocument.ReadFrom('<!DOCTYPE html><html/>', Doc);
        O.Observe('readfrom_with_simple_doctype_bool', Format(Ok));
        O.Expect('readfrom_with_doctype_bool', 'Yes');
        O.Expect('getdocumenttype_bool', 'No');
        O.Expect('written', '<?xml version="1.0" encoding="utf-16"?><CR><LF><a />');
        O.Expect('readfrom_with_simple_doctype_bool', 'Yes');
        O.Verify();
    end;
}
