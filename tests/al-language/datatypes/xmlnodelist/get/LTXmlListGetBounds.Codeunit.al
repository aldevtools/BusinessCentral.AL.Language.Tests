// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnodelist/xmlnodelist-get-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 76821
// Probe: written against a BC service tier (standalone extension first, then the corpus CI legs); every literal asserted below is what that tier produced.
//   BC 27.5, 28.5 and 29.0 gave the same result for every observation.
// Facts: XmlNodeList.Get(Index, Node) and XmlAttributeCollection.Get(Index, Attribute) with the indexes -1, 0, 1, Count, Count + 1, Count + 2 and the
//   largest Integer, on a list from SelectNodes (one node, no match), from GetChildNodes of an empty element and from GetChildElements, and on the
//   attributes of an element with two attributes and with none. Each index is observed as a statement (result unused) and as a Boolean expression:
//   - Statement form: XmlNodeList raises 'Index out of bounds.' (code IndexOutOfBounds) for -1 and for every index past the end, and
//     'The parameter index must have a value greater than zero.' (same code) for 0. XmlAttributeCollection raises an error whose text is the
//     index itself ('3') with code IndexOutOfBounds, for -1, 0 and every index past the end.
//   - Boolean form: no error for any index; the result is false and the out variable keeps the value it had.
//   - SelectNodes with no match returns true and a list with Count 0.
//   datatypes/xmldocument/data-type/DeXmlSelectLeads.al:241 pins the statement form for a list from GetChildElements (indexes -1, 0, 4) and for an empty list (index 1);
//   language/namespaces/general/AttrCollectionGetMissing.al and datatypes/xmlelement/attributes/XmlAttributes.al:187 pin Get by name of a missing attribute.
// BC versions: 27, 28, 29

codeunit 76821 "LT Xml List Get Bounds"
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
                Stmt := 'ok ' + Format(N.IsXmlElement()) + ' ' + Format(N.AsXmlElement().Name())
            else
                Stmt := Err();
            N := Prior.AsXmlNode();
            Got := false;
            if TryNodeBool(L, Index, N, Got) then
                Bool := 'ok ' + Format(Got) + ' ' + Format(N.AsXmlElement().Name())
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
                Stmt := 'ok ' + X.Name() + '=' + X.Value()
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

    [Test]
    procedure NodeList_SelectNodes_OneNode()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
    begin
        XmlDocument.ReadFrom('<r><c>z</c></r>', Doc);
        Doc.SelectNodes('//c', L);
        NodeCell('select1', L);
        Observer.Expect('select1 count', '1');
        Observer.Expect('select1 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select1 get -1 bool', 'ok No prior');
        Observer.Expect('select1 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('select1 get 0 bool', 'ok No prior');
        Observer.Expect('select1 get 1 stmt', 'ok Yes c');
        Observer.Expect('select1 get 1 bool', 'ok Yes c');
        Observer.Expect('select1 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select1 get 2 bool', 'ok No prior');
        Observer.Expect('select1 get 3 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select1 get 3 bool', 'ok No prior');
        Observer.Expect('select1 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select1 get 2147483647 bool', 'ok No prior');
        Observer.Verify();
    end;

    [Test]
    procedure NodeList_SelectNodes_NoMatch()
    var
        Doc: XmlDocument;
        L: XmlNodeList;
        Found: Boolean;
    begin
        XmlDocument.ReadFrom('<r><c>z</c></r>', Doc);
        Found := Doc.SelectNodes('//nothing', L);
        Observer.Observe('select0 found', Format(Found));
        NodeCell('select0', L);
        Observer.Expect('select0 found', 'Yes');
        Observer.Expect('select0 count', '0');
        Observer.Expect('select0 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select0 get -1 bool', 'ok No prior');
        Observer.Expect('select0 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('select0 get 0 bool', 'ok No prior');
        Observer.Expect('select0 get 1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select0 get 1 bool', 'ok No prior');
        Observer.Expect('select0 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select0 get 2 bool', 'ok No prior');
        Observer.Expect('select0 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('select0 get 2147483647 bool', 'ok No prior');
        Observer.Verify();
    end;

    [Test]
    procedure NodeList_GetChildNodes_Empty()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<a/>', Doc);
        Doc.GetRoot(Root);
        NodeCell('children0', Root.GetChildNodes());
        Observer.Expect('children0 count', '0');
        Observer.Expect('children0 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('children0 get -1 bool', 'ok No prior');
        Observer.Expect('children0 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('children0 get 0 bool', 'ok No prior');
        Observer.Expect('children0 get 1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('children0 get 1 bool', 'ok No prior');
        Observer.Expect('children0 get 2 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('children0 get 2 bool', 'ok No prior');
        Observer.Expect('children0 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('children0 get 2147483647 bool', 'ok No prior');
        Observer.Verify();
    end;

    [Test]
    procedure NodeList_GetChildElements_Three()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<a><b>1</b><b>2</b><b>3</b></a>', Doc);
        Doc.GetRoot(Root);
        NodeCell('elements3', Root.GetChildElements('b'));
        Observer.Expect('elements3 count', '3');
        Observer.Expect('elements3 get -1 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get -1 bool', 'ok No prior');
        Observer.Expect('elements3 get 0 stmt', 'E[The parameter index must have a value greater than zero.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 0 bool', 'ok No prior');
        Observer.Expect('elements3 get 1 stmt', 'ok Yes b');
        Observer.Expect('elements3 get 1 bool', 'ok Yes b');
        Observer.Expect('elements3 get 3 stmt', 'ok Yes b');
        Observer.Expect('elements3 get 3 bool', 'ok Yes b');
        Observer.Expect('elements3 get 4 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 4 bool', 'ok No prior');
        Observer.Expect('elements3 get 5 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 5 bool', 'ok No prior');
        Observer.Expect('elements3 get 2147483647 stmt', 'E[Index out of bounds.|IndexOutOfBounds]');
        Observer.Expect('elements3 get 2147483647 bool', 'ok No prior');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeCollection_TwoAttributes()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<r a="1" b="2"/>', Doc);
        Doc.GetRoot(Root);
        AttrCell('attrs2', Root.Attributes());
        Observer.Expect('attrs2 count', '2');
        Observer.Expect('attrs2 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('attrs2 get -1 bool', 'ok No prior=p');
        Observer.Expect('attrs2 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('attrs2 get 0 bool', 'ok No prior=p');
        Observer.Expect('attrs2 get 1 stmt', 'ok a=1');
        Observer.Expect('attrs2 get 1 bool', 'ok Yes a=1');
        Observer.Expect('attrs2 get 2 stmt', 'ok b=2');
        Observer.Expect('attrs2 get 2 bool', 'ok Yes b=2');
        Observer.Expect('attrs2 get 3 stmt', 'E[3|IndexOutOfBounds]');
        Observer.Expect('attrs2 get 3 bool', 'ok No prior=p');
        Observer.Expect('attrs2 get 4 stmt', 'E[4|IndexOutOfBounds]');
        Observer.Expect('attrs2 get 4 bool', 'ok No prior=p');
        Observer.Expect('attrs2 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('attrs2 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeCollection_NoAttributes()
    var
        Doc: XmlDocument;
        Root: XmlElement;
    begin
        XmlDocument.ReadFrom('<r/>', Doc);
        Doc.GetRoot(Root);
        AttrCell('attrs0', Root.Attributes());
        Observer.Expect('attrs0 count', '0');
        Observer.Expect('attrs0 get -1 stmt', 'E[-1|IndexOutOfBounds]');
        Observer.Expect('attrs0 get -1 bool', 'ok No prior=p');
        Observer.Expect('attrs0 get 0 stmt', 'E[0|IndexOutOfBounds]');
        Observer.Expect('attrs0 get 0 bool', 'ok No prior=p');
        Observer.Expect('attrs0 get 1 stmt', 'E[1|IndexOutOfBounds]');
        Observer.Expect('attrs0 get 1 bool', 'ok No prior=p');
        Observer.Expect('attrs0 get 2 stmt', 'E[2|IndexOutOfBounds]');
        Observer.Expect('attrs0 get 2 bool', 'ok No prior=p');
        Observer.Expect('attrs0 get 2147483647 stmt', 'E[2147483647|IndexOutOfBounds]');
        Observer.Expect('attrs0 get 2147483647 bool', 'ok No prior=p');
        Observer.Verify();
    end;
}
