// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnodelist/xmlnodelist-get-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 76822
// Probe: written against a BC service tier (standalone extension first, then the corpus CI legs); every literal asserted below is what that tier produced.
//   BC 27.5, 28.5 and 29.0 gave the same result for every observation.
// Facts: the receivers and creators that xml/XmlListGetBounds.al does not cover. XmlNodeList.Get(Index, Node) and XmlAttributeCollection.Get(Index, Attribute)
//   with the indexes -1, 0, 1, Count, Count + 1, Count + 2 and the largest Integer, each as a statement and as a Boolean expression:
//   - XmlNodeList from the unnamed GetChildElements(), GetChildNodes() of an element and of a document, GetDescendantElements(), and SelectNodes of an element,
//     of an XmlNode and of a document with a namespace manager.
//   - XmlAttributeCollection of an element built with SetAttribute and with Add(XmlAttribute), of parsed elements with namespace declarations
//     (a declaration counts as an attribute) and of an element with a namespace declaration added.
//   The statement and Boolean results are the ones xml/XmlListGetBounds.al pins for its lists (see the observations below for every receiver).
// BC versions: 27, 28, 29

codeunit 76822 "LT Xml List Get Receivers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryNodeStmt(L: XmlNodeList; Index: Integer; var N: XmlNode)
    begin
        L.Get(Index, N);
    end;

    [TryFunction]
    local procedure TryNodeBool(L: XmlNodeList; Index: Integer; var N: XmlNode; var Got: Boolean)
    begin
        Got := L.Get(Index, N);
    end;

    [TryFunction]
    local procedure TryAttrStmt(A: XmlAttributeCollection; Index: Integer; var X: XmlAttribute)
    begin
        A.Get(Index, X);
    end;

    [TryFunction]
    local procedure TryAttrBool(A: XmlAttributeCollection; Index: Integer; var X: XmlAttribute; var Got: Boolean)
    begin
        Got := A.Get(Index, X);
    end;

    local procedure Err(): Text
    var
        T: Text;
    begin
        T := 'E[' + CopyStr(GetLastErrorText(), 1, 160) + '|' + GetLastErrorCode() + ']';
        ClearLastError();
        exit(T);
    end;

    local procedure AddIndexes(var Indexes: List of [Integer]; Count: Integer)
    var
        Index: Integer;
        Wanted: List of [Integer];
    begin
        Wanted.AddRange(-1, 0, 1, Count, Count + 1, Count + 2, 2147483647);
        foreach Index in Wanted do
            if not Indexes.Contains(Index) then
                Indexes.Add(Index);
    end;

    local procedure Describe(N: XmlNode): Text
    begin
        if N.IsXmlElement() then
            exit('element ' + N.AsXmlElement().Name());
        if N.IsXmlText() then
            exit('text ' + N.AsXmlText().Value());
        if N.IsXmlComment() then
            exit('comment');
        exit('other');
    end;

    local procedure NodeCell(Name: Text; L: XmlNodeList)
    var
        Index: Integer;
        Indexes: List of [Integer];
        N: XmlNode;
        Prior: XmlElement;
        Got: Boolean;
        Stmt: Text;
        Bool: Text;
    begin
        AddIndexes(Indexes, L.Count());
        Observer.Observe(Name + ' count', Format(L.Count()));
        foreach Index in Indexes do begin
            Prior := XmlElement.Create('prior');
            N := Prior.AsXmlNode();
            ClearLastError();
            if TryNodeStmt(L, Index, N) then
                Stmt := 'ok ' + Describe(N)
            else
                Stmt := Err();
            N := Prior.AsXmlNode();
            Got := false;
            if TryNodeBool(L, Index, N, Got) then
                Bool := 'ok ' + Format(Got) + ' ' + Describe(N)
            else
                Bool := Err();
            Observer.Observe(Name + ' get ' + Format(Index) + ' stmt', Stmt);
            Observer.Observe(Name + ' get ' + Format(Index) + ' bool', Bool);
        end;
    end;

    local procedure AttrCell(Name: Text; A: XmlAttributeCollection)
    var
        Index: Integer;
        Indexes: List of [Integer];
        X: XmlAttribute;
        Prior: XmlAttribute;
        Got: Boolean;
        Stmt: Text;
        Bool: Text;
    begin
        AddIndexes(Indexes, A.Count());
        Observer.Observe(Name + ' count', Format(A.Count()));
        foreach Index in Indexes do begin
            Prior := XmlAttribute.Create('prior', 'p');
            X := Prior;
            ClearLastError();
            if TryAttrStmt(A, Index, X) then
                Stmt := 'ok ' + X.Name() + '=' + X.Value() + ' ns=' + X.NamespaceUri()
            else
                Stmt := Err();
            X := Prior;
            Got := false;
            if TryAttrBool(A, Index, X, Got) then
                Bool := 'ok ' + Format(Got) + ' ' + X.Name() + '=' + X.Value()
            else
                Bool := Err();
            Observer.Observe(Name + ' get ' + Format(Index) + ' stmt', Stmt);
            Observer.Observe(Name + ' get ' + Format(Index) + ' bool', Bool);
        end;
    end;

    local procedure Root(Xml: Text) Result: XmlElement
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Xml, Doc);
        Doc.GetRoot(Result);
    end;

    [Test]
    procedure Element_GetChildElements_Unnamed_Three()
    begin
        NodeCell('elements3', Root('<a><b>1</b><c>2</c><b>3</b></a>').GetChildElements());
        Observer.Expect('elements3 count', '3');
        Observer.Expect('elements3 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get -1 bool', 'ok No element prior');
        Observer.Expect('elements3 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 0 bool', 'ok No element prior');
        Observer.Expect('elements3 get 1 stmt', 'ok element b');
        Observer.Expect('elements3 get 1 bool', 'ok Yes element b');
        Observer.Expect('elements3 get 3 stmt', 'ok element b');
        Observer.Expect('elements3 get 3 bool', 'ok Yes element b');
        Observer.Expect('elements3 get 4 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 4 bool', 'ok No element prior');
        Observer.Expect('elements3 get 5 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 5 bool', 'ok No element prior');
        Observer.Expect('elements3 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_GetChildElements_Unnamed_Empty()
    begin
        NodeCell('elements0', Root('<a/>').GetChildElements());
        Observer.Expect('elements0 count', '0');
        Observer.Expect('elements0 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements0 get -1 bool', 'ok No element prior');
        Observer.Expect('elements0 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('elements0 get 0 bool', 'ok No element prior');
        Observer.Expect('elements0 get 1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements0 get 1 bool', 'ok No element prior');
        Observer.Expect('elements0 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements0 get 2 bool', 'ok No element prior');
        Observer.Expect('elements0 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements0 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_GetChildElements_Unnamed_One()
    begin
        NodeCell('elements1', Root('<a>t<b/>u</a>').GetChildElements());
        Observer.Expect('elements1 count', '1');
        Observer.Expect('elements1 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements1 get -1 bool', 'ok No element prior');
        Observer.Expect('elements1 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('elements1 get 0 bool', 'ok No element prior');
        Observer.Expect('elements1 get 1 stmt', 'ok element b');
        Observer.Expect('elements1 get 1 bool', 'ok Yes element b');
        Observer.Expect('elements1 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements1 get 2 bool', 'ok No element prior');
        Observer.Expect('elements1 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements1 get 3 bool', 'ok No element prior');
        Observer.Expect('elements1 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements1 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_GetChildNodes_Mixed_Three()
    begin
        NodeCell('nodes3', Root('<a>t<b/>u</a>').GetChildNodes());
        Observer.Expect('nodes3 count', '3');
        Observer.Expect('nodes3 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes3 get -1 bool', 'ok No element prior');
        Observer.Expect('nodes3 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('nodes3 get 0 bool', 'ok No element prior');
        Observer.Expect('nodes3 get 1 stmt', 'ok text t');
        Observer.Expect('nodes3 get 1 bool', 'ok Yes text t');
        Observer.Expect('nodes3 get 3 stmt', 'ok text u');
        Observer.Expect('nodes3 get 3 bool', 'ok Yes text u');
        Observer.Expect('nodes3 get 4 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes3 get 4 bool', 'ok No element prior');
        Observer.Expect('nodes3 get 5 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes3 get 5 bool', 'ok No element prior');
        Observer.Expect('nodes3 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes3 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_GetChildNodes_One()
    begin
        NodeCell('nodes1', Root('<a><b/></a>').GetChildNodes());
        Observer.Expect('nodes1 count', '1');
        Observer.Expect('nodes1 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes1 get -1 bool', 'ok No element prior');
        Observer.Expect('nodes1 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('nodes1 get 0 bool', 'ok No element prior');
        Observer.Expect('nodes1 get 1 stmt', 'ok element b');
        Observer.Expect('nodes1 get 1 bool', 'ok Yes element b');
        Observer.Expect('nodes1 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes1 get 2 bool', 'ok No element prior');
        Observer.Expect('nodes1 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes1 get 3 bool', 'ok No element prior');
        Observer.Expect('nodes1 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodes1 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Document_GetChildNodes_OneRoot()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<r/>', Doc);
        NodeCell('docnodes1', Doc.GetChildNodes());
        Observer.Expect('docnodes1 count', '1');
        Observer.Expect('docnodes1 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes1 get -1 bool', 'ok No element prior');
        Observer.Expect('docnodes1 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('docnodes1 get 0 bool', 'ok No element prior');
        Observer.Expect('docnodes1 get 1 stmt', 'ok element r');
        Observer.Expect('docnodes1 get 1 bool', 'ok Yes element r');
        Observer.Expect('docnodes1 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes1 get 2 bool', 'ok No element prior');
        Observer.Expect('docnodes1 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes1 get 3 bool', 'ok No element prior');
        Observer.Expect('docnodes1 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes1 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Document_GetChildNodes_Empty()
    var
        Doc: XmlDocument;
    begin
        Doc := XmlDocument.Create();
        NodeCell('docnodes0', Doc.GetChildNodes());
        Observer.Expect('docnodes0 count', '0');
        Observer.Expect('docnodes0 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes0 get -1 bool', 'ok No element prior');
        Observer.Expect('docnodes0 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('docnodes0 get 0 bool', 'ok No element prior');
        Observer.Expect('docnodes0 get 1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes0 get 1 bool', 'ok No element prior');
        Observer.Expect('docnodes0 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes0 get 2 bool', 'ok No element prior');
        Observer.Expect('docnodes0 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes0 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Document_GetChildNodes_Comment_And_Root()
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<!--c--><r/>', Doc);
        NodeCell('docnodes2', Doc.GetChildNodes());
        Observer.Expect('docnodes2 count', '2');
        Observer.Expect('docnodes2 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes2 get -1 bool', 'ok No element prior');
        Observer.Expect('docnodes2 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('docnodes2 get 0 bool', 'ok No element prior');
        Observer.Expect('docnodes2 get 1 stmt', 'ok comment');
        Observer.Expect('docnodes2 get 1 bool', 'ok Yes comment');
        Observer.Expect('docnodes2 get 2 stmt', 'ok element r');
        Observer.Expect('docnodes2 get 2 bool', 'ok Yes element r');
        Observer.Expect('docnodes2 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes2 get 3 bool', 'ok No element prior');
        Observer.Expect('docnodes2 get 4 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes2 get 4 bool', 'ok No element prior');
        Observer.Expect('docnodes2 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('docnodes2 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_SelectNodes_OneMatch()
    var
        L: XmlNodeList;
        Found: Boolean;
    begin
        Found := Root('<r><c>z</c></r>').SelectNodes('c', L);
        Observer.Observe('elselect1 found', Format(Found));
        NodeCell('elselect1', L);
        Observer.Expect('elselect1 found', 'Yes');
        Observer.Expect('elselect1 count', '1');
        Observer.Expect('elselect1 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect1 get -1 bool', 'ok No element prior');
        Observer.Expect('elselect1 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('elselect1 get 0 bool', 'ok No element prior');
        Observer.Expect('elselect1 get 1 stmt', 'ok element c');
        Observer.Expect('elselect1 get 1 bool', 'ok Yes element c');
        Observer.Expect('elselect1 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect1 get 2 bool', 'ok No element prior');
        Observer.Expect('elselect1 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect1 get 3 bool', 'ok No element prior');
        Observer.Expect('elselect1 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect1 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_SelectNodes_NoMatch()
    var
        L: XmlNodeList;
        Found: Boolean;
    begin
        Found := Root('<r><c>z</c></r>').SelectNodes('zzz', L);
        Observer.Observe('elselect0 found', Format(Found));
        NodeCell('elselect0', L);
        Observer.Expect('elselect0 found', 'Yes');
        Observer.Expect('elselect0 count', '0');
        Observer.Expect('elselect0 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect0 get -1 bool', 'ok No element prior');
        Observer.Expect('elselect0 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('elselect0 get 0 bool', 'ok No element prior');
        Observer.Expect('elselect0 get 1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect0 get 1 bool', 'ok No element prior');
        Observer.Expect('elselect0 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect0 get 2 bool', 'ok No element prior');
        Observer.Expect('elselect0 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elselect0 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Node_SelectNodes_OneMatch()
    var
        L: XmlNodeList;
        N: XmlNode;
        Found: Boolean;
    begin
        N := Root('<r><c>z</c></r>').AsXmlNode();
        Found := N.SelectNodes('c', L);
        Observer.Observe('nodeselect1 found', Format(Found));
        NodeCell('nodeselect1', L);
        Observer.Expect('nodeselect1 found', 'Yes');
        Observer.Expect('nodeselect1 count', '1');
        Observer.Expect('nodeselect1 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect1 get -1 bool', 'ok No element prior');
        Observer.Expect('nodeselect1 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('nodeselect1 get 0 bool', 'ok No element prior');
        Observer.Expect('nodeselect1 get 1 stmt', 'ok element c');
        Observer.Expect('nodeselect1 get 1 bool', 'ok Yes element c');
        Observer.Expect('nodeselect1 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect1 get 2 bool', 'ok No element prior');
        Observer.Expect('nodeselect1 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect1 get 3 bool', 'ok No element prior');
        Observer.Expect('nodeselect1 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect1 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Node_SelectNodes_NoMatch()
    var
        L: XmlNodeList;
        N: XmlNode;
        Found: Boolean;
    begin
        N := Root('<r><c>z</c></r>').AsXmlNode();
        Found := N.SelectNodes('zzz', L);
        Observer.Observe('nodeselect0 found', Format(Found));
        NodeCell('nodeselect0', L);
        Observer.Expect('nodeselect0 found', 'Yes');
        Observer.Expect('nodeselect0 count', '0');
        Observer.Expect('nodeselect0 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect0 get -1 bool', 'ok No element prior');
        Observer.Expect('nodeselect0 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('nodeselect0 get 0 bool', 'ok No element prior');
        Observer.Expect('nodeselect0 get 1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect0 get 1 bool', 'ok No element prior');
        Observer.Expect('nodeselect0 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect0 get 2 bool', 'ok No element prior');
        Observer.Expect('nodeselect0 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nodeselect0 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Document_SelectNodes_NamespaceManager()
    var
        Doc: XmlDocument;
        NsMgr: XmlNamespaceManager;
        L: XmlNodeList;
        Found: Boolean;
    begin
        XmlDocument.ReadFrom('<r xmlns:p="urn:p"><p:c/><p:c/></r>', Doc);
        NsMgr.NameTable(Doc.NameTable());
        NsMgr.AddNamespace('p', 'urn:p');
        Found := Doc.SelectNodes('//p:c', NsMgr, L);
        Observer.Observe('nsselect2 found', Format(Found));
        NodeCell('nsselect2', L);
        Observer.Expect('nsselect2 found', 'Yes');
        Observer.Expect('nsselect2 count', '2');
        Observer.Expect('nsselect2 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nsselect2 get -1 bool', 'ok No element prior');
        Observer.Expect('nsselect2 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('nsselect2 get 0 bool', 'ok No element prior');
        Observer.Expect('nsselect2 get 1 stmt', 'ok element p:c');
        Observer.Expect('nsselect2 get 1 bool', 'ok Yes element p:c');
        Observer.Expect('nsselect2 get 2 stmt', 'ok element p:c');
        Observer.Expect('nsselect2 get 2 bool', 'ok Yes element p:c');
        Observer.Expect('nsselect2 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nsselect2 get 3 bool', 'ok No element prior');
        Observer.Expect('nsselect2 get 4 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nsselect2 get 4 bool', 'ok No element prior');
        Observer.Expect('nsselect2 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('nsselect2 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Element_GetDescendantElements_Three()
    begin
        NodeCell('desc3', Root('<a><b><c/></b><b/></a>').GetDescendantElements());
        Observer.Expect('desc3 count', '3');
        Observer.Expect('desc3 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('desc3 get -1 bool', 'ok No element prior');
        Observer.Expect('desc3 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('desc3 get 0 bool', 'ok No element prior');
        Observer.Expect('desc3 get 1 stmt', 'ok element b');
        Observer.Expect('desc3 get 1 bool', 'ok Yes element b');
        Observer.Expect('desc3 get 3 stmt', 'ok element b');
        Observer.Expect('desc3 get 3 bool', 'ok Yes element b');
        Observer.Expect('desc3 get 4 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('desc3 get 4 bool', 'ok No element prior');
        Observer.Expect('desc3 get 5 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('desc3 get 5 bool', 'ok No element prior');
        Observer.Expect('desc3 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('desc3 get 2147483647 bool', 'ok No element prior');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Created_SetAttribute_Two()
    var
        Elem: XmlElement;
    begin
        Elem := XmlElement.Create('r');
        Elem.SetAttribute('a', '1');
        Elem.SetAttribute('b', '2');
        AttrCell('created2', Elem.Attributes());
        Observer.Expect('created2 count', '2');
        Observer.Expect('created2 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('created2 get -1 bool', 'ok No prior=p');
        Observer.Expect('created2 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('created2 get 0 bool', 'ok No prior=p');
        Observer.Expect('created2 get 1 stmt', 'ok a=1 ns=');
        Observer.Expect('created2 get 1 bool', 'ok Yes a=1');
        Observer.Expect('created2 get 2 stmt', 'ok b=2 ns=');
        Observer.Expect('created2 get 2 bool', 'ok Yes b=2');
        Observer.Expect('created2 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('created2 get 3 bool', 'ok No prior=p');
        Observer.Expect('created2 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('created2 get 4 bool', 'ok No prior=p');
        Observer.Expect('created2 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('created2 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Created_Add_Two()
    var
        Elem: XmlElement;
    begin
        Elem := XmlElement.Create('r');
        Elem.Add(XmlAttribute.Create('a', '1'));
        Elem.Add(XmlAttribute.Create('b', '2'));
        AttrCell('added2', Elem.Attributes());
        Observer.Expect('added2 count', '2');
        Observer.Expect('added2 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('added2 get -1 bool', 'ok No prior=p');
        Observer.Expect('added2 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('added2 get 0 bool', 'ok No prior=p');
        Observer.Expect('added2 get 1 stmt', 'ok a=1 ns=');
        Observer.Expect('added2 get 1 bool', 'ok Yes a=1');
        Observer.Expect('added2 get 2 stmt', 'ok b=2 ns=');
        Observer.Expect('added2 get 2 bool', 'ok Yes b=2');
        Observer.Expect('added2 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('added2 get 3 bool', 'ok No prior=p');
        Observer.Expect('added2 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('added2 get 4 bool', 'ok No prior=p');
        Observer.Expect('added2 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('added2 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Created_Namespaced_Two()
    var
        Elem: XmlElement;
    begin
        Elem := XmlElement.Create('r');
        Elem.SetAttribute('a', 'urn:x', '1');
        Elem.SetAttribute('b', 'urn:x', '2');
        AttrCell('createdns2', Elem.Attributes());
        Observer.Expect('createdns2 count', '2');
        Observer.Expect('createdns2 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('createdns2 get -1 bool', 'ok No prior=p');
        Observer.Expect('createdns2 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('createdns2 get 0 bool', 'ok No prior=p');
        Observer.Expect('createdns2 get 1 stmt', 'ok :a=1 ns=urn:x');
        Observer.Expect('createdns2 get 1 bool', 'ok Yes :a=1');
        Observer.Expect('createdns2 get 2 stmt', 'ok :b=2 ns=urn:x');
        Observer.Expect('createdns2 get 2 bool', 'ok Yes :b=2');
        Observer.Expect('createdns2 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('createdns2 get 3 bool', 'ok No prior=p');
        Observer.Expect('createdns2 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('createdns2 get 4 bool', 'ok No prior=p');
        Observer.Expect('createdns2 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('createdns2 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Created_NamespaceDeclaration_Added()
    var
        Elem: XmlElement;
    begin
        Elem := XmlElement.Create('r');
        Elem.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        Elem.SetAttribute('a', '1');
        AttrCell('createddecl2', Elem.Attributes());
        Observer.Expect('createddecl2 count', '2');
        Observer.Expect('createddecl2 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('createddecl2 get -1 bool', 'ok No prior=p');
        Observer.Expect('createddecl2 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('createddecl2 get 0 bool', 'ok No prior=p');
        Observer.Expect('createddecl2 get 1 stmt', 'ok xmlns:p=urn:p ns=http://www.w3.org/2000/xmlns/');
        Observer.Expect('createddecl2 get 1 bool', 'ok Yes xmlns:p=urn:p');
        Observer.Expect('createddecl2 get 2 stmt', 'ok a=1 ns=');
        Observer.Expect('createddecl2 get 2 bool', 'ok Yes a=1');
        Observer.Expect('createddecl2 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('createddecl2 get 3 bool', 'ok No prior=p');
        Observer.Expect('createddecl2 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('createddecl2 get 4 bool', 'ok No prior=p');
        Observer.Expect('createddecl2 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('createddecl2 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Parsed_PrefixDeclaration_And_Attribute()
    begin
        AttrCell('parseddecl2', Root('<r xmlns:p="urn:p" a="1"/>').Attributes());
        Observer.Expect('parseddecl2 count', '2');
        Observer.Expect('parseddecl2 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('parseddecl2 get -1 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('parseddecl2 get 0 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2 get 1 stmt', 'ok xmlns:p=urn:p ns=http://www.w3.org/2000/xmlns/');
        Observer.Expect('parseddecl2 get 1 bool', 'ok Yes xmlns:p=urn:p');
        Observer.Expect('parseddecl2 get 2 stmt', 'ok a=1 ns=');
        Observer.Expect('parseddecl2 get 2 bool', 'ok Yes a=1');
        Observer.Expect('parseddecl2 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('parseddecl2 get 3 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('parseddecl2 get 4 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('parseddecl2 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Parsed_PrefixDeclaration_Only()
    begin
        AttrCell('parseddecl1', Root('<r xmlns:p="urn:p"/>').Attributes());
        Observer.Expect('parseddecl1 count', '1');
        Observer.Expect('parseddecl1 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('parseddecl1 get -1 bool', 'ok No prior=p');
        Observer.Expect('parseddecl1 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('parseddecl1 get 0 bool', 'ok No prior=p');
        Observer.Expect('parseddecl1 get 1 stmt', 'ok xmlns:p=urn:p ns=http://www.w3.org/2000/xmlns/');
        Observer.Expect('parseddecl1 get 1 bool', 'ok Yes xmlns:p=urn:p');
        Observer.Expect('parseddecl1 get 2 stmt', 'E[2|IndexOutOfBounds]');
        Observer.Expect('parseddecl1 get 2 bool', 'ok No prior=p');
        Observer.Expect('parseddecl1 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('parseddecl1 get 3 bool', 'ok No prior=p');
        Observer.Expect('parseddecl1 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('parseddecl1 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Parsed_DefaultAndPrefixDeclaration()
    begin
        AttrCell('parseddecl2only', Root('<r xmlns="urn:d" xmlns:p="urn:p"/>').Attributes());
        Observer.Expect('parseddecl2only count', '2');
        Observer.Expect('parseddecl2only get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('parseddecl2only get -1 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2only get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('parseddecl2only get 0 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2only get 1 stmt', 'ok xmlns=urn:d ns=');
        Observer.Expect('parseddecl2only get 1 bool', 'ok Yes xmlns=urn:d');
        Observer.Expect('parseddecl2only get 2 stmt', 'ok xmlns:p=urn:p ns=http://www.w3.org/2000/xmlns/');
        Observer.Expect('parseddecl2only get 2 bool', 'ok Yes xmlns:p=urn:p');
        Observer.Expect('parseddecl2only get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('parseddecl2only get 3 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2only get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('parseddecl2only get 4 bool', 'ok No prior=p');
        Observer.Expect('parseddecl2only get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('parseddecl2only get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure Attributes_Parsed_Declaration_PrefixedAttribute_Plain()
    begin
        AttrCell('parseddecl3', Root('<r xmlns:p="urn:p" p:a="1" b="2"/>').Attributes());
        Observer.Expect('parseddecl3 count', '3');
        Observer.Expect('parseddecl3 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('parseddecl3 get -1 bool', 'ok No prior=p');
        Observer.Expect('parseddecl3 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('parseddecl3 get 0 bool', 'ok No prior=p');
        Observer.Expect('parseddecl3 get 1 stmt', 'ok xmlns:p=urn:p ns=http://www.w3.org/2000/xmlns/');
        Observer.Expect('parseddecl3 get 1 bool', 'ok Yes xmlns:p=urn:p');
        Observer.Expect('parseddecl3 get 3 stmt', 'ok b=2 ns=');
        Observer.Expect('parseddecl3 get 3 bool', 'ok Yes b=2');
        Observer.Expect('parseddecl3 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('parseddecl3 get 4 bool', 'ok No prior=p');
        Observer.Expect('parseddecl3 get 5 stmt', 'E[5|IndexOutOfBounds]');
        Observer.Expect('parseddecl3 get 5 bool', 'ok No prior=p');
        Observer.Expect('parseddecl3 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('parseddecl3 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;
}
