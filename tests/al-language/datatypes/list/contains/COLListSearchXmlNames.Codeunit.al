// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-contains-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 60019 ALTFixtureCleanup
// Probe: written for aldevtools/BusinessCentral.AL.Runner#8173, next to codeunits 76810 "COL List Search Xml" and 76837 "COL List Search Xml
//   States"; measured with a small standalone app on BC 28.5, then by the CI run of this pull request.
//
// The area: List.Contains, IndexOf, LastIndexOf and Remove on a List of XmlAttribute, XmlElement or XmlNode whose nodes have a namespace, and
// namespace declarations. The two codeunits above have only nodes without a namespace.
// Each search is one fact "Contains|IndexOf|LastIndexOf|Remove|Count after Remove". Find searches the list Other, V, V; FindOnly the list V.
//
// Result: as without a namespace. The same node is found when it is read again: an attribute by Attributes().Get with an index, a name, or a name
//   and a namespace, an element by GetChildElements().Get or GetRoot. Another node with the same content is not found.
//   - An attribute keeps its node when its value is written. An attribute added to a second element is copied there.
// BC versions: 27.5, 28.5, 29.0

codeunit 77374 "COL List Search Xml Names"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    [TryFunction]
    local procedure TryNode(var L: List of [XmlNode]; var V: XmlNode; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
        end;
    end;

    local procedure SearchNode(var L: List of [XmlNode]; var V: XmlNode) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryNode(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindNode(var Other: XmlNode; var V: XmlNode; var S: XmlNode): Text
    var
        L: List of [XmlNode];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchNode(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyNode(var V: XmlNode; var S: XmlNode): Text
    var
        L: List of [XmlNode];
    begin
        L.Add(V);
        exit(SearchNode(L, S));
    end;

    [TryFunction]
    local procedure TryElement(var L: List of [XmlElement]; var V: XmlElement; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
        end;
    end;

    local procedure SearchElement(var L: List of [XmlElement]; var V: XmlElement) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryElement(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindElement(var Other: XmlElement; var V: XmlElement; var S: XmlElement): Text
    var
        L: List of [XmlElement];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchElement(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyElement(var V: XmlElement; var S: XmlElement): Text
    var
        L: List of [XmlElement];
    begin
        L.Add(V);
        exit(SearchElement(L, S));
    end;

    [TryFunction]
    local procedure TryAttribute(var L: List of [XmlAttribute]; var V: XmlAttribute; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
        end;
    end;

    local procedure SearchAttribute(var L: List of [XmlAttribute]; var V: XmlAttribute) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryAttribute(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindAttribute(var Other: XmlAttribute; var V: XmlAttribute; var S: XmlAttribute): Text
    var
        L: List of [XmlAttribute];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchAttribute(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyAttribute(var V: XmlAttribute; var S: XmlAttribute): Text
    var
        L: List of [XmlAttribute];
    begin
        L.Add(V);
        exit(SearchAttribute(L, S));
    end;

    /// Code and text of the error; 'same error' when the member before raised the same one.
    local procedure Failed(var LastError: Text): Text
    var
        Error: Text;
    begin
        Error := 'ERR ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        if Error = LastError then
            exit('same error|');
        LastError := Error;
        exit(Error + '|');
    end;

    [Test]
    procedure XmlAttributeList_Search_WithNamespace_Detached_FindsTheNodeOnly()
    // CLAIM: an attribute with a namespace that has no parent is found through a copy, another one with the same content is not.
    var
        Observer: Codeunit "Probe Observer";
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
    begin
        Initialize();

        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1');
        S := V;
        Observer.Observe('same', FindAttribute(O, V, V));
        Observer.Observe('copy', FindAttribute(O, V, S));
        Observer.Observe('same content, other attribute', FindOnlyAttribute(V, O));
        S := V.AsXmlNode().AsXmlAttribute();
        Observer.Observe('through a node', FindAttribute(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other attribute', 'No|0|0|No|1');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_WithNamespace_Attached_FoundWhenReadAgain()
    // CLAIM: an attribute with a namespace of an element is found when it is read again by name, by index or in a loop.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
        I: Integer;
    begin
        Initialize();

        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1');
        E.Add(V);
        Observer.Observe('added to an element', FindAttribute(O, V, V));
        Found := E.Attributes().Get('a', 'urn:p', S);
        Observer.Observe('get by name', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := E.Attributes().Get(2, S);
        Observer.Observe('get by index', Format(Found) + ' ' + FindAttribute(O, V, S));
        foreach S in E.Attributes() do begin
            I += 1;
            Observer.Observe('foreach ' + Format(I), FindAttribute(O, V, S));
        end;
        Observer.Expect('added to an element', 'Yes|2|3|Yes|2');
        Observer.Expect('get by name', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('get by index', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('foreach 1', 'No|0|0|No|3');
        Observer.Expect('foreach 2', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfWithNamespaceAttribute_FoundWhenReadAgain()
    // CLAIM: an attribute with a namespace held in an XmlNode is found when it is read again.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlNode;
        L: XmlNode;
        N: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1').AsXmlNode();
        E.Add(V);
        L := V.AsXmlNode();
        Observer.Observe('same', FindNode(O, L, L));
        Found := E.Attributes().Get(2, S);
        N := S.AsXmlNode();
        Observer.Observe('read again', Format(Found) + ' ' + FindNode(O, L, N));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('read again', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_WithNamespace_SecondElement_HoldsACopy()
    // CLAIM: an attribute with a namespace added to a second element is a copy there, which is not found; the one of the first element is.
    var
        Observer: Codeunit "Probe Observer";
        Q: XmlElement;
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        Q := XmlElement.Create('q');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        Q.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1');
        E.Add(V);
        Q.Add(V);
        Found := E.Attributes().Get(2, S);
        Observer.Observe('read from the first', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := Q.Attributes().Get(2, S);
        Observer.Observe('read from the second', Format(Found) + ' ' + FindAttribute(O, V, S) + ' ' + S.Value());
        Observer.Expect('read from the first', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read from the second', 'Yes No|0|0|No|3 1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_NamespaceDeclaration_Detached_FindsTheNodeOnly()
    // CLAIM: a namespace declaration that has no parent is found through a copy, another one with the same content is not.
    var
        Observer: Codeunit "Probe Observer";
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
    begin
        Initialize();

        V := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        O := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        S := V;
        Observer.Observe('same', FindAttribute(O, V, V));
        Observer.Observe('copy', FindAttribute(O, V, S));
        Observer.Observe('same content, other attribute', FindOnlyAttribute(V, O));
        S := V.AsXmlNode().AsXmlAttribute();
        Observer.Observe('through a node', FindAttribute(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other attribute', 'No|0|0|No|1');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_NamespaceDeclaration_Attached_FoundWhenReadAgain()
    // CLAIM: a namespace declaration of an element is found when it is read again by name, by index or in a loop.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
        I: Integer;
    begin
        Initialize();

        E := XmlElement.Create('e');
        V := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        O := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        E.Add(V);
        Observer.Observe('added to an element', FindAttribute(O, V, V));
        Found := E.Attributes().Get('p', 'http://www.w3.org/2000/xmlns/', S);
        Observer.Observe('get by name', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := E.Attributes().Get(1, S);
        Observer.Observe('get by index', Format(Found) + ' ' + FindAttribute(O, V, S));
        foreach S in E.Attributes() do begin
            I += 1;
            Observer.Observe('foreach ' + Format(I), FindAttribute(O, V, S));
        end;
        Observer.Expect('added to an element', 'Yes|2|3|Yes|2');
        Observer.Expect('get by name', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('get by index', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('foreach 1', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfNamespaceDeclarationAttribute_FoundWhenReadAgain()
    // CLAIM: a namespace declaration held in an XmlNode is found when it is read again.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlNode;
        L: XmlNode;
        N: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        V := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        O := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p').AsXmlNode();
        E.Add(V);
        L := V.AsXmlNode();
        Observer.Observe('same', FindNode(O, L, L));
        Found := E.Attributes().Get(1, S);
        N := S.AsXmlNode();
        Observer.Observe('read again', Format(Found) + ' ' + FindNode(O, L, N));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('read again', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_NamespaceDeclaration_SecondElement_HoldsACopy()
    // CLAIM: a namespace declaration added to a second element is a copy there, which is not found; the one of the first element is.
    var
        Observer: Codeunit "Probe Observer";
        Q: XmlElement;
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        Q := XmlElement.Create('q');
        V := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        O := XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p');
        E.Add(V);
        Q.Add(V);
        Found := E.Attributes().Get(1, S);
        Observer.Observe('read from the first', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := Q.Attributes().Get(1, S);
        Observer.Observe('read from the second', Format(Found) + ' ' + FindAttribute(O, V, S) + ' ' + S.Value());
        Observer.Expect('read from the first', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read from the second', 'Yes No|0|0|No|3 urn:p');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_WithNamespace_AfterValueWrite_KeepsTheNode()
    // CLAIM: an attribute with a namespace is still found after its value was written.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1');
        E.Add(V);
        V.Value := '3';
        Found := E.Attributes().Get('a', 'urn:p', S);
        Observer.Observe('read again', S.Value() + ' ' + FindAttribute(O, V, S));
        Observer.Expect('read again', '3 Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_WithNamespace_AfterSetAttribute_KeepsTheNode()
    // CLAIM: an attribute with a namespace is still found after SetAttribute wrote it again.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1');
        E.Add(V);
        E.SetAttribute('a', 'urn:p', '2');
        Found := E.Attributes().Get('a', 'urn:p', S);
        Observer.Observe('read again', S.Value() + ' ' + FindAttribute(O, V, S));
        Observer.Expect('read again', '2 Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_WithNamespace_SameNameWithout_IsAnotherNode()
    // CLAIM: the attribute with the same name and no namespace is another node.
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        V := XmlAttribute.Create('a', 'urn:p', '1');
        O := XmlAttribute.Create('a', 'urn:p', '1');
        E.Add(V);
        E.SetAttribute('a', '1');
        Found := E.Attributes().Get('a', S);
        Observer.Observe('without a namespace', Format(Found) + ' ' + FindAttribute(O, V, S));
        Observer.Observe('with the namespace', FindAttribute(O, V, V));
        Observer.Expect('without a namespace', 'Yes No|0|0|No|3');
        Observer.Expect('with the namespace', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_WithNamespace_FindsTheNodeOnly()
    // CLAIM: an element with a namespace is found when it is read again, another one with the same content is not.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        Root: XmlElement;
        V: XmlElement;
        S: XmlElement;
        O: XmlElement;
        N: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        Root := XmlElement.Create('root', 'urn:p');
        D.Add(Root);
        V := XmlElement.Create('a', 'urn:p', 'x');
        O := XmlElement.Create('a', 'urn:p', 'x');
        Observer.Observe('detached', FindElement(O, V, V));
        Root.Add(V);
        Found := Root.GetChildElements().Get(1, N);
        S := N.AsXmlElement();
        Observer.Observe('read again', Format(Found) + ' ' + FindElement(O, V, S));
        Observer.Observe('same content, other element', FindOnlyElement(V, O));
        Found := D.GetRoot(S);
        Observer.Observe('root', Format(Found) + ' ' + FindElement(V, Root, S));
        Observer.Expect('detached', 'Yes|2|3|Yes|2');
        Observer.Expect('read again', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('same content, other element', 'No|0|0|No|1');
        Observer.Expect('root', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;
}
