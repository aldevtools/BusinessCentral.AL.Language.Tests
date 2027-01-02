// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-setattribute-string-string-string-method
// Scope: in-scope
// Fixtures used: table 99864 "XAP Blob" (in this file, used temporary)
// Probe: measured on BC 28.5 on Linux (al-runner issue 12492), observed first, then asserted.
// Shape: an attribute with a namespace that has no prefix in scope gets its prefix when the element is written.
// Facts:
//   - The prefix is "p" + N. N counts the entries of the namespace stack of the tree that is written: one for each element on
//     the path, plus every other prefix declared on those elements. A root element gives p1, a child p2, a grandchild p3.
//   - When "p" + N is declared already, BC appends "0" (p30).
//   - The new declarations follow the attributes, the newest first, then the element's own xmlns.
//   - A namespace with a prefix in scope reuses that prefix. A default namespace is never used for an attribute.
//   - Writing an element alone numbers from its own level. A prefix that an ancestor declared is still used. A prefix that was
//     generated for an ancestor is not.
//   - The attribute's NamespacePrefix is empty and its Name is ":k", before and after WriteTo. A detached XmlAttribute.Create
//     has the prefix "p0".
// In the expected texts CR is removed, a line feed is "~", and each attribute is listed as
// Name,NamespacePrefix,LocalName,NamespaceUri,Value| .
//   - InnerXml numbers differently (X26 to X37): "d", the depth of the element in the text, "p", the made-up prefixes of
//     that element. A prefix the receiver or an ancestor of it declares is used and declared again at every depth.
//   - InnerXml takes the nearest element's first declaration whose prefix is not bound again closer (X38, X39). The made-up
//     prefix is used also when it is already declared (X40, X41).
// Not measured: Format of the element; the XML namespace as the attribute namespace;"xml:" prefixed attributes; WriteTo with a
//   prefix bound again closer or two declarations; XmlDocument.ReadFrom with PreserveWhitespace.

table 99864 "XAP Blob"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Data; Blob) { }
    }
}

codeunit 99870 "XAP Prefix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        R: Text;

    local procedure W(E: XmlElement) T: Text
    begin
        E.WriteTo(T);
    end;

    local procedure A(Tag: Text; T: Text)
    var
        C: Char;
        L: Char;
    begin
        C := 13;
        L := 10;
        R += ' {' + Tag + '}' + T.Replace(Format(C), '').Replace(Format(L), '~');
    end;

    local procedure Attrs(E: XmlElement) T: Text
    var
        X: XmlAttribute;
    begin
        foreach X in E.Attributes() do
            T += X.Name() + ',' + X.NamespacePrefix() + ',' + X.LocalName() + ',' + X.NamespaceUri() + ',' + X.Value() + '|';
    end;

    local procedure Expect(Cell: Text; Expected: Text)
    var
        Actual: Text;
    begin
        Actual := R;
        R := '';
        Assert.AreEqual(Expected, Actual, Cell);
    end;

    [Test]
    procedure X01_NsElementOtherNs()
    var
        E: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        A('w', W(E));
        A('attrs', Attrs(E));
        Expect('X01 element with a namespace, attribute with another one',
            ' {w}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {attrs}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X02_NsElementSameNs()
    var
        E: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:a', 'v');
        A('w', W(E));
        A('attrs', Attrs(E));
        Expect('X02 attribute in the element''s own default namespace',
            ' {w}<e p1:k="v" xmlns:p1="urn:a" xmlns="urn:a" />' +
            ' {attrs}:k,,k,urn:a,v|');
    end;

    [Test]
    procedure X03_NoNsElement()
    var
        E: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        A('w', W(E));
        A('attrs', Attrs(E));
        Expect('X03 element without a namespace',
            ' {w}<e p1:k="v" xmlns:p1="urn:b" />' +
            ' {attrs}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X04_PrefixedElement()
    var
        D: XmlDocument;
        E: XmlElement;
    begin
        R := '';
        XmlDocument.ReadFrom('<a:e xmlns:a="urn:a"/>', D);
        D.GetRoot(E);
        E.SetAttribute('k', 'urn:b', 'v');
        A('other', W(E));
        XmlDocument.ReadFrom('<a:e xmlns:a="urn:a"/>', D);
        D.GetRoot(E);
        E.SetAttribute('k', 'urn:a', 'v');
        A('same', W(E));
        A('attrs', Attrs(E));
        Expect('X04 prefixed element',
            ' {other}<a:e xmlns:a="urn:a" p1:k="v" xmlns:p1="urn:b" />' +
            ' {same}<a:e xmlns:a="urn:a" a:k="v" />' +
            ' {attrs}xmlns:a,xmlns,a,http://www.w3.org/2000/xmlns/,urn:a|a:k,a,k,urn:a,v|');
    end;

    [Test]
    procedure X05_LoadedDefaultNsElement()
    var
        D: XmlDocument;
        E: XmlElement;
    begin
        R := '';
        XmlDocument.ReadFrom('<e xmlns="urn:a"/>', D);
        D.GetRoot(E);
        E.SetAttribute('k', 'urn:b', 'v');
        A('other', W(E));
        A('attrs', Attrs(E));
        Expect('X05 loaded element with a default namespace',
            ' {other}<e xmlns="urn:a" p1:k="v" xmlns:p1="urn:b" />' +
            ' {attrs}xmlns,,xmlns,,urn:a|:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X06_SetBeforeAddSameDefault()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:a');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        A('alone', W(E));
        A('pre', Attrs(E));
        P.Add(E);
        A('parent', W(P));
        A('child', W(E));
        A('post', Attrs(E));
        Expect('X06 attribute set before the element is added to a parent',
            ' {alone}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {pre}:k,,k,urn:b,v|' +
            ' {parent}<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>' +
            ' {child}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {post}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X07_SetAfterAddSameDefault()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:a');
        E := XmlElement.Create('e', 'urn:a');
        P.Add(E);
        E.SetAttribute('k', 'urn:b', 'v');
        A('parent', W(P));
        A('child', W(E));
        A('attrs', Attrs(E));
        Expect('X07 attribute set after the element is added to a parent',
            ' {parent}<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>' +
            ' {child}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {attrs}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X08_Envelope()
    var
        D: XmlDocument;
        Root: XmlElement;
        S: XmlElement;
        E: XmlElement;
        E2: XmlElement;
        T: Text;
    begin
        R := '';
        D := XmlDocument.Create();
        Root := XmlElement.Create('Env', 'urn:env');
        D.Add(Root);
        S := XmlElement.Create('Sec', 'urn:a');
        Root.Add(S);
        E := XmlElement.Create('before', 'urn:a');
        E.SetAttribute('Id', 'urn:b', 'v1');
        S.Add(E);
        E2 := XmlElement.Create('after', 'urn:a');
        S.Add(E2);
        E2.SetAttribute('Id', 'urn:b', 'v2');
        A('root', W(Root));
        D.WriteTo(T);
        A('doc', T);
        A('before', W(E));
        A('after', W(E2));
        A('sec', W(S));
        A('pbefore', Attrs(E));
        A('pafter', Attrs(E2));
        Expect('X08 grandchildren of the written root',
            ' {root}<Env xmlns="urn:env">~  <Sec xmlns="urn:a">~    <before p3:Id="v1" xmlns:p3="urn:b" />~    <after p3:Id="v2" xmlns:p3="urn:b" />~  </Sec>~</Env>' +
            ' {doc}<?xml version="1.0" encoding="utf-16"?>~<Env xmlns="urn:env">~  <Sec xmlns="urn:a">~    <before p3:Id="v1" xmlns:p3="urn:b" />~    <after p3:Id="v2" xmlns:p3="urn:b" />~  </Sec>~</Env>' +
            ' {before}<before p1:Id="v1" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {after}<after p1:Id="v2" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {sec}<Sec xmlns="urn:a">~  <before p2:Id="v1" xmlns:p2="urn:b" />~  <after p2:Id="v2" xmlns:p2="urn:b" />~</Sec>' +
            ' {pbefore}:Id,,Id,urn:b,v1|' +
            ' {pafter}:Id,,Id,urn:b,v2|');
    end;

    [Test]
    procedure X09_NoNsChain()
    var
        P: XmlElement;
        E: XmlElement;
        E2: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('before');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        E2 := XmlElement.Create('after');
        P.Add(E2);
        E2.SetAttribute('k', 'urn:b', 'v');
        A('parent', W(P));
        A('before', W(E));
        A('after', W(E2));
        Expect('X09 elements without a namespace',
            ' {parent}<p>~  <before p2:k="v" xmlns:p2="urn:b" />~  <after p2:k="v" xmlns:p2="urn:b" />~</p>' +
            ' {before}<before p1:k="v" xmlns:p1="urn:b" />' +
            ' {after}<after p1:k="v" xmlns:p1="urn:b" />');
    end;

    local procedure Ancestor(Xml: Text; Ns: Text; var Root: XmlElement; var Kid: XmlElement; SetFirst: Boolean)
    var
        D: XmlDocument;
        E: XmlElement;
    begin
        XmlDocument.ReadFrom(Xml, D);
        D.GetRoot(Root);
        E := XmlElement.Create('e', Ns);
        if SetFirst then
            E.SetAttribute('k', 'urn:b', 'v');
        Root.Add(E);
        if not SetFirst then
            E.SetAttribute('k', 'urn:b', 'v');
        Kid := E;
    end;

    local procedure AncCase(Tag: Text; Xml: Text; Ns: Text)
    var
        Root: XmlElement;
        Kid: XmlElement;
    begin
        Ancestor(Xml, Ns, Root, Kid, true);
        A(Tag + '-before', W(Root));
        A(Tag + '-beforeAttrs', Attrs(Kid));
        Ancestor(Xml, Ns, Root, Kid, false);
        A(Tag + '-after', W(Root));
        A(Tag + '-afterChild', W(Kid));
        A(Tag + '-afterAttrs', Attrs(Kid));
    end;

    [Test]
    procedure X10_AncestorPrefixSameNs()
    begin
        R := '';
        AncCase('nsElem', '<p xmlns:q="urn:b"/>', 'urn:a');
        AncCase('plainElem', '<p xmlns:q="urn:b"/>', '');
        Expect('X10 an ancestor declares a prefix for the attribute namespace',
            ' {nsElem-before}<p xmlns:q="urn:b">~  <e q:k="v" xmlns="urn:a" />~</p>' +
            ' {nsElem-beforeAttrs}q:k,q,k,urn:b,v|' +
            ' {nsElem-after}<p xmlns:q="urn:b">~  <e q:k="v" xmlns="urn:a" />~</p>' +
            ' {nsElem-afterChild}<e q:k="v" xmlns:q="urn:b" xmlns="urn:a" />' +
            ' {nsElem-afterAttrs}q:k,q,k,urn:b,v|' +
            ' {plainElem-before}<p xmlns:q="urn:b">~  <e q:k="v" />~</p>' +
            ' {plainElem-beforeAttrs}q:k,q,k,urn:b,v|' +
            ' {plainElem-after}<p xmlns:q="urn:b">~  <e q:k="v" />~</p>' +
            ' {plainElem-afterChild}<e q:k="v" xmlns:q="urn:b" />' +
            ' {plainElem-afterAttrs}q:k,q,k,urn:b,v|');
    end;

    [Test]
    procedure X11_AncestorPrefixOtherNs()
    begin
        R := '';
        AncCase('qOther', '<p xmlns:q="urn:x"/>', 'urn:a');
        AncCase('p1Other', '<p xmlns:p1="urn:x"/>', 'urn:a');
        AncCase('p1Plain', '<p xmlns:p1="urn:x"/>', '');
        Expect('X11 an ancestor declares a prefix for another namespace',
            ' {qOther-before}<p xmlns:q="urn:x">~  <e p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />~</p>' +
            ' {qOther-beforeAttrs}:k,,k,urn:b,v|' +
            ' {qOther-after}<p xmlns:q="urn:x">~  <e p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />~</p>' +
            ' {qOther-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {qOther-afterAttrs}:k,,k,urn:b,v|' +
            ' {p1Other-before}<p xmlns:p1="urn:x">~  <e p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />~</p>' +
            ' {p1Other-beforeAttrs}:k,,k,urn:b,v|' +
            ' {p1Other-after}<p xmlns:p1="urn:x">~  <e p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />~</p>' +
            ' {p1Other-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {p1Other-afterAttrs}:k,,k,urn:b,v|' +
            ' {p1Plain-before}<p xmlns:p1="urn:x">~  <e p3:k="v" xmlns:p3="urn:b" />~</p>' +
            ' {p1Plain-beforeAttrs}:k,,k,urn:b,v|' +
            ' {p1Plain-after}<p xmlns:p1="urn:x">~  <e p3:k="v" xmlns:p3="urn:b" />~</p>' +
            ' {p1Plain-afterChild}<e p1:k="v" xmlns:p1="urn:b" />' +
            ' {p1Plain-afterAttrs}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X12_AncestorDefaultNs()
    begin
        R := '';
        AncCase('defIsAttrNs', '<p xmlns="urn:b"/>', 'urn:a');
        AncCase('defOther', '<p xmlns="urn:x"/>', 'urn:a');
        AncCase('defElem', '<p xmlns="urn:a"/>', 'urn:a');
        Expect('X12 an ancestor declares a default namespace',
            ' {defIsAttrNs-before}<p xmlns="urn:b">~  <e p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />~</p>' +
            ' {defIsAttrNs-beforeAttrs}:k,,k,urn:b,v|' +
            ' {defIsAttrNs-after}<p xmlns="urn:b">~  <e p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />~</p>' +
            ' {defIsAttrNs-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {defIsAttrNs-afterAttrs}:k,,k,urn:b,v|' +
            ' {defOther-before}<p xmlns="urn:x">~  <e p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />~</p>' +
            ' {defOther-beforeAttrs}:k,,k,urn:b,v|' +
            ' {defOther-after}<p xmlns="urn:x">~  <e p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />~</p>' +
            ' {defOther-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {defOther-afterAttrs}:k,,k,urn:b,v|' +
            ' {defElem-before}<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>' +
            ' {defElem-beforeAttrs}:k,,k,urn:b,v|' +
            ' {defElem-after}<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>' +
            ' {defElem-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {defElem-afterAttrs}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X13_AncestorPrefixIsP1SameNs()
    begin
        R := '';
        AncCase('p1same', '<p xmlns:p1="urn:b"/>', 'urn:a');
        AncCase('p3same', '<p xmlns:p3="urn:b"/>', 'urn:a');
        AncCase('p3other', '<p xmlns:p3="urn:x"/>', 'urn:a');
        Expect('X13 the ancestor''s prefix looks like a generated one',
            ' {p1same-before}<p xmlns:p1="urn:b">~  <e p1:k="v" xmlns="urn:a" />~</p>' +
            ' {p1same-beforeAttrs}p1:k,p1,k,urn:b,v|' +
            ' {p1same-after}<p xmlns:p1="urn:b">~  <e p1:k="v" xmlns="urn:a" />~</p>' +
            ' {p1same-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {p1same-afterAttrs}p1:k,p1,k,urn:b,v|' +
            ' {p3same-before}<p xmlns:p3="urn:b">~  <e p3:k="v" xmlns="urn:a" />~</p>' +
            ' {p3same-beforeAttrs}p3:k,p3,k,urn:b,v|' +
            ' {p3same-after}<p xmlns:p3="urn:b">~  <e p3:k="v" xmlns="urn:a" />~</p>' +
            ' {p3same-afterChild}<e p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />' +
            ' {p3same-afterAttrs}p3:k,p3,k,urn:b,v|' +
            ' {p3other-before}<p xmlns:p3="urn:x">~  <e p30:k="v" xmlns:p30="urn:b" xmlns="urn:a" />~</p>' +
            ' {p3other-beforeAttrs}:k,,k,urn:b,v|' +
            ' {p3other-after}<p xmlns:p3="urn:x">~  <e p30:k="v" xmlns:p30="urn:b" xmlns="urn:a" />~</p>' +
            ' {p3other-afterChild}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {p3other-afterAttrs}:k,,k,urn:b,v|');
    end;

    [Test]
    procedure X14_TwoLevelAncestorDecl()
    var
        D: XmlDocument;
        Root: XmlElement;
        M: XmlElement;
        E: XmlElement;
        N: XmlNode;
    begin
        R := '';
        XmlDocument.ReadFrom('<r xmlns:q="urn:b"><m/></r>', D);
        D.GetRoot(Root);
        Root.GetChildElements().Get(1, N);
        M := N.AsXmlElement();
        E := XmlElement.Create('e', 'urn:a');
        M.Add(E);
        E.SetAttribute('k', 'urn:b', 'v');
        A('after', W(Root));
        XmlDocument.ReadFrom('<r><m/></r>', D);
        D.GetRoot(Root);
        Root.GetChildElements().Get(1, N);
        M := N.AsXmlElement();
        E := XmlElement.Create('e', 'urn:a');
        M.Add(E);
        E.SetAttribute('k', 'urn:b', 'v');
        A('noDecl2', W(Root));
        XmlDocument.ReadFrom('<r><m><n/></m></r>', D);
        D.GetRoot(Root);
        Root.GetChildElements().Get(1, N);
        N.AsXmlElement().GetChildElements().Get(1, N);
        M := N.AsXmlElement();
        M.SetAttribute('k', 'urn:b', 'v');
        A('depth3', W(Root));
        Expect('X14 two levels below the written root',
            ' {after}<r xmlns:q="urn:b">~  <m>~    <e q:k="v" xmlns="urn:a" />~  </m>~</r>' +
            ' {noDecl2}<r>~  <m>~    <e p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />~  </m>~</r>' +
            ' {depth3}<r>~  <m>~    <n p3:k="v" xmlns:p3="urn:b" />~  </m>~</r>');
    end;

    [Test]
    procedure X15_ElementDeclTaken()
    var
        E: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p1', 'urn:x'));
        E.SetAttribute('k', 'urn:b', 'v');
        A('p1taken', W(E));
        E := XmlElement.Create('e', 'urn:a');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p1', 'urn:x'));
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p2', 'urn:y'));
        E.SetAttribute('k', 'urn:b', 'v');
        A('p12taken', W(E));
        E := XmlElement.Create('e', 'urn:a');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('q', 'urn:b'));
        E.SetAttribute('k', 'urn:b', 'v');
        A('ownDeclQ', W(E));
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('q', 'urn:b'));
        A('declAfter', W(E));
        Expect('X15 the element declares prefixes itself',
            ' {p1taken}<e xmlns:p1="urn:x" p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />' +
            ' {p12taken}<e xmlns:p1="urn:x" xmlns:p2="urn:y" p3:k="v" xmlns:p3="urn:b" xmlns="urn:a" />' +
            ' {ownDeclQ}<e xmlns:q="urn:b" q:k="v" xmlns="urn:a" />' +
            ' {declAfter}<e q:k="v" xmlns:q="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X16_Counts()
    var
        E: XmlElement;
        P: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('i', 'urn:b', '1');
        A('one', W(E));
        E.SetAttribute('j', 'urn:c', '2');
        A('two', W(E));
        E.SetAttribute('o', 'urn:a', '3');
        A('three', W(E));
        E.SetAttribute('o2', 'urn:b', '4');
        E.SetAttribute('plain', '5');
        A('five', W(E));
        A('attrs', Attrs(E));
        P := XmlElement.Create('p');
        P.Add(E);
        A('added', W(P));
        A('alone', W(E));
        Expect('X16 several namespaced attributes',
            ' {one}<e p1:i="1" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {two}<e p1:i="1" p2:j="2" xmlns:p2="urn:c" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {three}<e p1:i="1" p2:j="2" p3:o="3" xmlns:p3="urn:a" xmlns:p2="urn:c" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {five}<e p1:i="1" p2:j="2" p3:o="3" p1:o2="4" plain="5" xmlns:p3="urn:a" xmlns:p2="urn:c" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {attrs}:i,,i,urn:b,1|:j,,j,urn:c,2|:o,,o,urn:a,3|:o2,,o2,urn:b,4|plain,,plain,,5|' +
            ' {added}<p>~  <e p2:i="1" p3:j="2" p4:o="3" p2:o2="4" plain="5" xmlns:p4="urn:a" xmlns:p3="urn:c" xmlns:p2="urn:b" xmlns="urn:a" />~</p>' +
            ' {alone}<e p1:i="1" p2:j="2" p3:o="3" p1:o2="4" plain="5" xmlns:p3="urn:a" xmlns:p2="urn:c" xmlns:p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X17_OwnFirst()
    var
        E: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('o', 'urn:a', '1');
        E.SetAttribute('i', 'urn:b', '2');
        A('w', W(E));
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('plain', '1');
        E.SetAttribute('i', 'urn:b', '2');
        A('plainFirst', W(E));
        Expect('X17 order of the declarations',
            ' {w}<e p1:o="1" p2:i="2" xmlns:p2="urn:b" xmlns:p1="urn:a" xmlns="urn:a" />' +
            ' {plainFirst}<e plain="1" p1:i="2" xmlns:p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X18_Overwrite()
    var
        E: XmlElement;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', '1');
        E.SetAttribute('k', 'urn:b', '2');
        A('sameNs', W(E));
        E.SetAttribute('k', 'urn:c', '3');
        A('otherNs', W(E));
        E.SetAttribute('k', 'urn:b', '4');
        A('again', W(E));
        E.RemoveAttribute('k', 'urn:b');
        A('removed', W(E));
        E.SetAttribute('k', 'urn:b', '5');
        A('readd', W(E));
        Expect('X18 overwrite, remove and add again',
            ' {sameNs}<e p1:k="2" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {otherNs}<e p1:k="2" p2:k="3" xmlns:p2="urn:c" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {again}<e p1:k="4" p2:k="3" xmlns:p2="urn:c" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {removed}<e p1:k="3" xmlns:p1="urn:c" xmlns="urn:a" />' +
            ' {readd}<e p1:k="3" p2:k="5" xmlns:p2="urn:b" xmlns:p1="urn:c" xmlns="urn:a" />');
    end;

    [Test]
    procedure X19_Streams()
    var
        D: XmlDocument;
        P: XmlElement;
        E: XmlElement;
        Tmp: Record "XAP Blob" temporary;
        O: OutStream;
        I: InStream;
        T: Text;
        L: Text;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        Tmp.Data.CreateOutStream(O, TextEncoding::UTF8);
        E.WriteTo(O);
        Tmp.Data.CreateInStream(I, TextEncoding::UTF8);
        T := '';
        while not I.EOS() do begin
            I.ReadText(L);
            T += L + '~';
        end;
        A('elem', T);
        D := XmlDocument.Create();
        P := XmlElement.Create('p', 'urn:a');
        D.Add(P);
        P.Add(E);
        Clear(Tmp);
        Tmp.Data.CreateOutStream(O, TextEncoding::UTF8);
        D.WriteTo(O);
        Tmp.Data.CreateInStream(I, TextEncoding::UTF8);
        T := '';
        while not I.EOS() do begin
            I.ReadText(L);
            T += L + '~';
        end;
        A('doc', T);
        D.WriteTo(T);
        A('docText', T);
        Expect('X19 WriteTo an OutStream',
            ' {elem}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />~' +
            ' {doc}<?xml version="1.0" encoding="utf-8"?>~<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>~' +
            ' {docText}<?xml version="1.0" encoding="utf-16"?>~<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>');
    end;

    [Test]
    procedure X20_CreateAdd()
    var
        E: XmlElement;
        P: XmlElement;
        X: XmlAttribute;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        X := XmlAttribute.Create('k', 'urn:b', 'v');
        A('prefixBefore', X.NamespacePrefix() + ',' + X.Name());
        E.Add(X);
        A('w', W(E));
        A('prefixAfter', X.NamespacePrefix() + ',' + X.Name());
        A('attrs', Attrs(E));
        P := XmlElement.Create('p', 'urn:a');
        E := XmlElement.Create('e', 'urn:a');
        P.Add(E);
        E.Add(XmlAttribute.Create('k', 'urn:b', 'v'));
        A('afterAdd', W(P));
        Expect('X20 XmlAttribute.Create and Add',
            ' {prefixBefore}p0,p0:k' +
            ' {w}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {prefixAfter},:k' +
            ' {attrs}:k,,k,urn:b,v|' +
            ' {afterAdd}<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>');
    end;

    [Test]
    procedure X21_Get()
    var
        E: XmlElement;
        X: XmlAttribute;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        A('byNs', Format(E.Attributes().Get('k', 'urn:b', X)) + ',' + X.NamespacePrefix() + ',' + X.Name() + ',' + X.Value());
        A('byLocal', Format(E.Attributes().Get('k', X)));
        A('before', W(E));
        A('afterRead', W(E));
        Expect('X21 Attributes().Get',
            ' {byNs}Yes,,:k,v' +
            ' {byLocal}No' +
            ' {before}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {afterRead}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X22_RoundTrip()
    var
        D: XmlDocument;
        P: XmlElement;
        E: XmlElement;
        T: Text;
    begin
        R := '';
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        E.SetAttribute('o', 'urn:a', 'w');
        E.WriteTo(T);
        XmlDocument.ReadFrom(T, D);
        D.GetRoot(P);
        A('reread', W(P));
        A('attrs', Attrs(P));
        Expect('X22 read back and written again',
            ' {reread}<e p1:k="v" p2:o="w" xmlns:p2="urn:a" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {attrs}p1:k,p1,k,urn:b,v|p2:o,p2,o,urn:a,w|xmlns:p2,xmlns,p2,http://www.w3.org/2000/xmlns/,urn:a|xmlns:p1,xmlns,p1,http://www.w3.org/2000/xmlns/,urn:b|xmlns,,xmlns,,urn:a|');
    end;

    [Test]
    procedure X23_Remove()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:a');
        E := XmlElement.Create('e', 'urn:a');
        P.Add(E);
        E.SetAttribute('k', 'urn:b', 'v');
        A('in', W(P));
        E.Remove();
        A('alone', W(E));
        Expect('X23 element removed from its parent',
            ' {in}<p xmlns="urn:a">~  <e p2:k="v" xmlns:p2="urn:b" />~</p>' +
            ' {alone}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X24_ParentHasAttr()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:a');
        P.SetAttribute('m', 'urn:b', '1');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        A('alone', W(E));
        P.Add(E);
        A('same', W(P));
        P := XmlElement.Create('p', 'urn:a');
        P.SetAttribute('m', 'urn:c', '1');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('otherNs', W(P));
        P := XmlElement.Create('p', 'urn:b');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('parentNsIsAttrNs', W(P));
        Expect('X24 the parent has a namespaced attribute or namespace',
            ' {alone}<e p1:k="v" xmlns:p1="urn:b" xmlns="urn:a" />' +
            ' {same}<p p1:m="1" xmlns:p1="urn:b" xmlns="urn:a">~  <e p1:k="v" />~</p>' +
            ' {otherNs}<p p1:m="1" xmlns:p1="urn:c" xmlns="urn:a">~  <e p3:k="v" xmlns:p3="urn:b" />~</p>' +
            ' {parentNsIsAttrNs}<p xmlns="urn:b">~  <e p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />~</p>');
    end;

    [Test]
    procedure X25_TwoSiblings()
    var
        P: XmlElement;
        E: XmlElement;
        F: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:env');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        F := XmlElement.Create('f', 'urn:a');
        F.SetAttribute('k', 'urn:c', 'v');
        P.Add(E);
        P.Add(F);
        A('p', W(P));
        Expect('X25 two siblings',
            ' {p}<p xmlns="urn:env">~  <e p2:k="v" xmlns:p2="urn:b" xmlns="urn:a" />~  <f p2:k="v" xmlns:p2="urn:c" xmlns="urn:a" />~</p>');
    end;

    // InnerXml makes its own prefix: "d", the depth of the element in the text, "p", the made-up prefixes of that element.
    [Test]
    procedure X26_InnerDefaultNsChild()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X26 default namespace child', ' {inner}<e d1p1:k="v" xmlns:d1p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X27_InnerPlainChild()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X27 plain child', ' {inner}<e d1p1:k="v" xmlns:d1p1="urn:b" />');
    end;

    [Test]
    procedure X28_InnerNested()
    var
        P: XmlElement;
        M: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        M := XmlElement.Create('m');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        M.Add(E);
        P.Add(M);
        A('inner', P.InnerXml());
        Expect('X28 nested', ' {inner}<m><e d2p1:k="v" xmlns:d2p1="urn:b" xmlns="urn:a" /></m>');
    end;

    [Test]
    procedure X29_InnerCreateAdd()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:a');
        E := XmlElement.Create('e', 'urn:a');
        E.Add(XmlAttribute.Create('k', 'urn:b', 'v'));
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X29 Create and Add', ' {inner}<e d1p1:k="v" xmlns:d1p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X30_InnerPrefixedChild()
    var
        Doc: XmlDocument;
        P: XmlElement;
        N: XmlNode;
    begin
        R := '';
        XmlDocument.ReadFrom('<p><a:e xmlns:a="urn:a" /></p>', Doc);
        Doc.GetRoot(P);
        P.GetChildElements().Get(1, N);
        N.AsXmlElement().SetAttribute('k', 'urn:b', 'v');
        A('inner', P.InnerXml());
        Expect('X30 prefixed child', ' {inner}<a:e xmlns:a="urn:a" d1p1:k="v" xmlns:d1p1="urn:b" />');
    end;

    [Test]
    procedure X31_InnerChildReuses()
    var
        P: XmlElement;
        E: XmlElement;
        C: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        C := XmlElement.Create('c', 'urn:a');
        C.SetAttribute('j', 'urn:b', 'w');
        E.Add(C);
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X31 child reuses', ' {inner}<e d1p1:k="v" xmlns:d1p1="urn:b" xmlns="urn:a"><c d1p1:j="w" /></e>');
    end;

    [Test]
    procedure X32_InnerThreeNamespaces()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('i', 'urn:b', '1');
        E.SetAttribute('j', 'urn:c', '2');
        E.SetAttribute('o', 'urn:a', '3');
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X32 three namespaces',
            ' {inner}<e d1p1:i="1" d1p2:j="2" d1p3:o="3" xmlns:d1p3="urn:a" xmlns:d1p2="urn:c" xmlns:d1p1="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X33_InnerParentAndChildDiffer()
    var
        P: XmlElement;
        E: XmlElement;
        C: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        C := XmlElement.Create('c');
        C.SetAttribute('j', 'urn:c', 'w');
        E.Add(C);
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X33 parent and child differ',
            ' {inner}<e d1p1:k="v" xmlns:d1p1="urn:b"><c d2p1:j="w" xmlns:d2p1="urn:c" /></e>');
    end;

    [Test]
    procedure X34_InnerReceiverDeclares()
    var
        Doc: XmlDocument;
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        XmlDocument.ReadFrom('<p xmlns:q="urn:b" />', Doc);
        Doc.GetRoot(P);
        E := XmlElement.Create('e', 'urn:a');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('inner', P.InnerXml());
        Expect('X34 receiver declares', ' {inner}<e q:k="v" xmlns:q="urn:b" xmlns="urn:a" />');
    end;

    [Test]
    procedure X35_InnerDeclaredAboveReceiver()
    var
        Doc: XmlDocument;
        P: XmlElement;
        M: XmlElement;
        E: XmlElement;
    begin
        R := '';
        XmlDocument.ReadFrom('<p xmlns:q="urn:b" />', Doc);
        Doc.GetRoot(P);
        M := XmlElement.Create('m');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        E.SetAttribute('j', 'urn:c', 'w');
        M.Add(E);
        P.Add(M);
        A('inner', M.InnerXml());
        Expect('X35 declared above the receiver',
            ' {inner}<e q:k="v" d1p1:j="w" xmlns:d1p1="urn:c" xmlns:q="urn:b" />');
    end;

    [Test]
    procedure X36_InnerDepthThree()
    var
        P: XmlElement;
        M: XmlElement;
        N: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        M := XmlElement.Create('m');
        N := XmlElement.Create('n');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        N.Add(E);
        M.Add(N);
        P.Add(M);
        A('inner', P.InnerXml());
        Expect('X36 depth three', ' {inner}<m><n><e d3p1:k="v" xmlns:d3p1="urn:b" /></n></m>');
    end;

    [Test]
    procedure X37_InnerNestedReceiverDeclares()
    var
        Doc: XmlDocument;
        P: XmlElement;
        M: XmlElement;
        E: XmlElement;
    begin
        R := '';
        XmlDocument.ReadFrom('<p xmlns:q="urn:b" />', Doc);
        Doc.GetRoot(P);
        M := XmlElement.Create('m');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        M.Add(E);
        P.Add(M);
        A('inner', P.InnerXml());
        Expect('X37 nested, receiver declares', ' {inner}<m><e q:k="v" xmlns:q="urn:b" /></m>');
    end;

    // Reads Xml, sets the attribute k in urn:b (and j in urn:c) on the node Target, and adds the InnerXml of the node Recv.
    local procedure Inner(Tag: Text; Xml: Text; Recv: Text; Target: Text; Second: Boolean)
    var
        Doc: XmlDocument;
        N: XmlNode;
        E: XmlElement;
    begin
        XmlDocument.ReadFrom(Xml, Doc);
        Doc.SelectSingleNode(Target, N);
        E := N.AsXmlElement();
        E.SetAttribute('k', 'urn:b', 'v');
        if Second then
            E.SetAttribute('j', 'urn:c', 'w');
        Doc.SelectSingleNode(Recv, N);
        A(Tag, N.AsXmlElement().InnerXml());
    end;

    [Test]
    procedure X38_InnerTwoDeclarations()
    begin
        R := '';
        Inner('one', '<r xmlns:q="urn:b" xmlns:s="urn:b"><m><e/></m></r>', '//m', '//e', false);
        Inner('oneReversed', '<r xmlns:s="urn:b" xmlns:q="urn:b"><m><e/></m></r>', '//m', '//e', false);
        Inner('two', '<r xmlns:q="urn:b"><n xmlns:s="urn:b"><m><e/></m></n></r>', '//m', '//e', false);
        Inner('twoReversed', '<r xmlns:s="urn:b"><n xmlns:q="urn:b"><m><e/></m></n></r>', '//m', '//e', false);
        Inner('receiver', '<r xmlns:q="urn:b"><m xmlns:s="urn:b"><e/></m></r>', '//m', '//e', false);
        Expect('X38 above',
            ' {one}<e q:k="v" xmlns:q="urn:b" /> {oneReversed}<e s:k="v" xmlns:s="urn:b" />' +
            ' {two}<e s:k="v" xmlns:s="urn:b" /> {twoReversed}<e q:k="v" xmlns:q="urn:b" />' +
            ' {receiver}<e s:k="v" xmlns:s="urn:b" />');
        Inner('one', '<r><n xmlns:q="urn:b" xmlns:s="urn:b"><e/></n></r>', '/r', '//e', false);
        Inner('two', '<r><n xmlns:q="urn:b"><o xmlns:s="urn:b"><e/></o></n></r>', '/r', '//e', false);
        Expect('X38 inside',
            ' {one}<n xmlns:q="urn:b" xmlns:s="urn:b"><e q:k="v" /></n>' +
            ' {two}<n xmlns:q="urn:b"><o xmlns:s="urn:b"><e s:k="v" /></o></n>');
    end;

    [Test]
    procedure X39_InnerReboundPrefix()
    begin
        R := '';
        Inner('receiver', '<r xmlns:q="urn:b"><m xmlns:q="urn:x"><e/></m></r>', '//m', '//e', false);
        Inner('above', '<r xmlns:q="urn:b"><n xmlns:q="urn:x"><m><e/></m></n></r>', '//m', '//e', false);
        Inner('itself', '<r xmlns:q="urn:b"><m><e xmlns:q="urn:x"/></m></r>', '//m', '//e', false);
        Inner('inside', '<r xmlns:q="urn:b"><n xmlns:q="urn:x"><e/></n></r>', '/r', '//e', false);
        Expect('X39 only one',
            ' {receiver}<e d1p1:k="v" xmlns:d1p1="urn:b" /> {above}<e d1p1:k="v" xmlns:d1p1="urn:b" />' +
            ' {itself}<e xmlns:q="urn:x" d1p1:k="v" xmlns:d1p1="urn:b" />' +
            ' {inside}<n xmlns:q="urn:x"><e d2p1:k="v" xmlns:d2p1="urn:b" /></n>');
        Inner('second', '<r xmlns:q="urn:b" xmlns:s="urn:b"><m xmlns:s="urn:x"><e/></m></r>', '//m', '//e', false);
        Inner('first', '<r xmlns:q="urn:b" xmlns:s="urn:b"><m xmlns:q="urn:x"><e/></m></r>', '//m', '//e', false);
        Inner('again', '<r xmlns:q="urn:b"><n xmlns:q="urn:x"><m xmlns:s="urn:b"><e/></m></n></r>', '//m', '//e', false);
        Expect('X39 another one',
            ' {second}<e q:k="v" xmlns:q="urn:b" /> {first}<e s:k="v" xmlns:s="urn:b" /> {again}<e s:k="v" xmlns:s="urn:b" />');
    end;

    // The made-up prefix is not moved on when it is already declared, so one start tag can declare it twice.
    [Test]
    procedure X40_InnerTakenPrefix()
    begin
        R := '';
        Inner('element', '<p><e xmlns:d1p1="urn:x"/></p>', '/p', '//e', false);
        Inner('elementTwo', '<p><e xmlns:d1p1="urn:x"/></p>', '/p', '//e', true);
        Inner('elementSecond', '<p><e xmlns:d1p2="urn:x"/></p>', '/p', '//e', true);
        Inner('name', '<p><d1p1:e xmlns:d1p1="urn:x"/></p>', '/p', '/p/*', false);
        Expect('X40 on the element',
            ' {element}<e xmlns:d1p1="urn:x" d1p1:k="v" xmlns:d1p1="urn:b" />' +
            ' {elementTwo}<e xmlns:d1p1="urn:x" d1p1:k="v" d1p2:j="w" xmlns:d1p2="urn:c" xmlns:d1p1="urn:b" />' +
            ' {elementSecond}<e xmlns:d1p2="urn:x" d1p1:k="v" d1p2:j="w" xmlns:d1p2="urn:c" xmlns:d1p1="urn:b" />' +
            ' {name}<d1p1:e xmlns:d1p1="urn:x" d1p1:k="v" xmlns:d1p1="urn:b" />');
        Inner('receiver', '<p xmlns:d1p1="urn:x"><e/></p>', '/p', '//e', false);
        Inner('above', '<r xmlns:d1p1="urn:x"><p><e/></p></r>', '//p', '//e', false);
        Inner('inside', '<p><m xmlns:d2p1="urn:x"><e/></m></p>', '/p', '//e', false);
        Inner('receiverDeeper', '<p xmlns:d1p1="urn:x"><m><e/></m></p>', '/p', '//e', false);
        Inner('sameNamespace', '<r xmlns:d1p1="urn:b"><p><e/></p></r>', '//p', '//e', false);
        Expect('X40 on an ancestor',
            ' {receiver}<e d1p1:k="v" xmlns:d1p1="urn:b" /> {above}<e d1p1:k="v" xmlns:d1p1="urn:b" />' +
            ' {inside}<m xmlns:d2p1="urn:x"><e d2p1:k="v" xmlns:d2p1="urn:b" /></m>' +
            ' {receiverDeeper}<m><e d2p1:k="v" xmlns:d2p1="urn:b" /></m>' +
            ' {sameNamespace}<e d1p1:k="v" xmlns:d1p1="urn:b" />');
    end;

    [Test]
    procedure X41_InnerTakenBySetAttribute()
    var
        P: XmlElement;
        E: XmlElement;
    begin
        R := '';
        P := XmlElement.Create('p');
        E := XmlElement.Create('e');
        E.SetAttribute('d1p1', 'http://www.w3.org/2000/xmlns/', 'urn:x');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('declaration', P.InnerXml());
        P := XmlElement.Create('p');
        E := XmlElement.Create('e');
        E.SetAttribute('d1p1', 'x');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        A('plain', P.InnerXml());
        Expect('X41 set attribute',
            ' {declaration}<e xmlns:d1p1="urn:x" d1p1:k="v" xmlns:d1p1="urn:b" /> {plain}<e d1p1="x" d1p1:k="v" xmlns:d1p1="urn:b" />');
    end;

    [Test]
    procedure X42_WriteOptions()
    var
        Doc: XmlDocument;
        P: XmlElement;
        E: XmlElement;
        O: XmlWriteOptions;
        NewOptions: XmlWriteOptions;
        Preserved: Text;
        NotPreserved: Text;
        Whole: Text;
    begin
        R := '';
        P := XmlElement.Create('p', 'urn:a');
        E := XmlElement.Create('e');
        E.SetAttribute('k', 'urn:b', 'v');
        P.Add(E);
        O.PreserveWhitespace(true);
        P.WriteTo(O, Preserved);
        A('preserve', Preserved);
        // A new options value: `false` after `true` on one value writes indented.
        NewOptions.PreserveWhitespace(false);
        P.WriteTo(NewOptions, NotPreserved);
        A('noPreserve', NotPreserved);
        Doc := XmlDocument.Create();
        Doc.Add(P);
        O.PreserveWhitespace(true);
        Doc.WriteTo(O, Whole);
        A('document', Whole);
        Expect('X42 write options',
            ' {preserve}<p xmlns="urn:a"><e p2:k="v" xmlns:p2="urn:b" xmlns="" /></p>' +
            ' {noPreserve}<p xmlns="urn:a"><e p2:k="v" xmlns:p2="urn:b" xmlns="" /></p>' +
            ' {document}<?xml version="1.0" encoding="utf-16"?><p xmlns="urn:a"><e p2:k="v" xmlns:p2="urn:b" xmlns="" /></p>');
    end;
}
