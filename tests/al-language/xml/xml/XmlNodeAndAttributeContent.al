// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-addfirst-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021)
// Facts: AddFirst, AddBeforeSelf, AddAfterSelf and ReplaceWith with a node next to an attribute and no value; a document type given to
//        XmlElement with the result used; a string joined with the text before a CDATA section, comment or processing instruction
//        (al-runner issue 11782).
//        A state is the child nodes of element r (E[name] element, T[value] text, K[value] CDATA, M[value] comment, P processing
//        instruction) and the number of attributes of r.
// BC versions: 27, 28, 29

codeunit 69911 "LT XmT Node And Attribute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure XmlElement_AddFirst_NodeAndAttribute_RaisesAfterWritingTheNodesBeforeTheAttribute()
    // CLAIM: AddFirst with a node and an attribute raises; the nodes before the attribute are written and the attribute is not
    var
        E: XmlElement;
    begin
        E := RootWithChild();
        asserterror E.AddFirst(XmlElement.Create('d'), XmlAttribute.Create('n', 'v'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[d]E[c]@0', State(E), 'element before attribute');

        E := RootWithChild();
        asserterror E.AddFirst(XmlAttribute.Create('n', 'v'), XmlElement.Create('d'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[c]@0', State(E), 'attribute before element');

        E := RootWithChild();
        asserterror E.AddFirst(XmlText.Create('t'), XmlAttribute.Create('n', 'v'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('T[t]E[c]@0', State(E), 'text before attribute');

        E := RootWithChild();
        asserterror E.AddFirst('s', XmlAttribute.Create('n', 'v'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[c]@0', State(E), 'string before attribute');
    end;

    [Test]
    procedure XmlElement_AddFirst_NodeAndAttributeResultUsed_ReturnsFalse()
    // CLAIM: with the result used, AddFirst with an element before an attribute returns false and the element is written
    var
        E: XmlElement;
        Ok: Boolean;
    begin
        E := RootWithChild();
        Ok := E.AddFirst(XmlElement.Create('d'), XmlAttribute.Create('n', 'v'));
        Assert.IsFalse(Ok, 'element before attribute');
        Assert.AreEqual('E[d]E[c]@0', State(E), 'element before attribute');
    end;

    [Test]
    procedure XmlElement_Add_NodeAndAttribute_AddsBoth()
    // CLAIM: Add and ReplaceNodes take a node and an attribute
    var
        E: XmlElement;
    begin
        E := RootWithChild();
        Assert.IsTrue(E.Add(XmlElement.Create('d'), XmlAttribute.Create('n', 'v')), 'Add');
        Assert.AreEqual('E[c]E[d]@1', State(E), 'Add');

        E := RootWithChild();
        Assert.IsTrue(E.ReplaceNodes(XmlElement.Create('d'), XmlAttribute.Create('n', 'v')), 'ReplaceNodes');
        Assert.AreEqual('E[d]@1', State(E), 'ReplaceNodes');
    end;

    [Test]
    procedure XmlElement_SiblingCall_NodeAndAttribute_RaisesAfterWritingTheNodesBeforeTheAttribute()
    // CLAIM: AddBeforeSelf, AddAfterSelf and ReplaceWith on an element raise for an attribute; the nodes before it are written, and
    // ReplaceWith has already removed the element
    var
        E: XmlElement;
        C: XmlElement;
    begin
        E := RootWithChild(C);
        asserterror C.AddBeforeSelf(XmlElement.Create('d'), XmlAttribute.Create('n', 'v'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[d]E[c]@0', State(E), 'AddBeforeSelf element, attribute');

        E := RootWithChild(C);
        asserterror C.AddBeforeSelf(XmlAttribute.Create('n', 'v'), XmlElement.Create('d'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[c]@0', State(E), 'AddBeforeSelf attribute, element');

        E := RootWithChild(C);
        asserterror C.AddAfterSelf(XmlElement.Create('d'), XmlAttribute.Create('n', 'v'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[c]E[d]@0', State(E), 'AddAfterSelf element, attribute');

        E := RootWithChild(C);
        asserterror C.ReplaceWith(XmlElement.Create('d'), XmlAttribute.Create('n', 'v'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('E[d]@0', State(E), 'ReplaceWith element, attribute');

        E := RootWithChild(C);
        asserterror C.ReplaceWith(XmlAttribute.Create('n', 'v'), XmlElement.Create('d'));
        Assert.ExpectedErrorCode('Argument');
        Assert.AreEqual('@0', State(E), 'ReplaceWith attribute, element');
    end;

    [Test]
    procedure XmlElement_SiblingCall_NodeAndAttributeResultUsed_ReturnsFalse()
    // CLAIM: with the result used, the three sibling calls with an element before an attribute return false and write the element
    var
        E: XmlElement;
        C: XmlElement;
    begin
        E := RootWithChild(C);
        Assert.IsFalse(C.AddBeforeSelf(XmlElement.Create('d'), XmlAttribute.Create('n', 'v')), 'AddBeforeSelf');
        Assert.AreEqual('E[d]E[c]@0', State(E), 'AddBeforeSelf');

        E := RootWithChild(C);
        Assert.IsFalse(C.AddAfterSelf(XmlElement.Create('d'), XmlAttribute.Create('n', 'v')), 'AddAfterSelf');
        Assert.AreEqual('E[c]E[d]@0', State(E), 'AddAfterSelf');

        E := RootWithChild(C);
        Assert.IsFalse(C.ReplaceWith(XmlElement.Create('d'), XmlAttribute.Create('n', 'v')), 'ReplaceWith');
        Assert.AreEqual('E[d]@0', State(E), 'ReplaceWith');
    end;

    [Test]
    procedure XmlElement_AddWithDocumentTypeResultUsed_ReturnsFalse()
    // CLAIM: with the result used, Add, AddFirst and ReplaceNodes return false for a document type; a value before it stays written
    // in Add and ReplaceNodes, and ReplaceNodes has removed the old content
    var
        E: XmlElement;
    begin
        E := RootWithChild();
        Assert.IsFalse(E.Add(XmlDocumentType.Create('r')), 'Add');
        Assert.AreEqual('E[c]@0', State(E), 'Add');

        E := RootWithChild();
        Assert.IsFalse(E.Add(XmlDocumentType.Create('r'), 5), 'Add doctype, value');
        Assert.AreEqual('E[c]@0', State(E), 'Add doctype, value');

        E := RootWithChild();
        Assert.IsFalse(E.Add(5, XmlDocumentType.Create('r')), 'Add value, doctype');
        Assert.AreEqual('E[c]T[5]@0', State(E), 'Add value, doctype');

        E := RootWithChild();
        Assert.IsFalse(E.AddFirst(XmlDocumentType.Create('r')), 'AddFirst');
        Assert.AreEqual('E[c]@0', State(E), 'AddFirst');

        E := RootWithChild();
        Assert.IsFalse(E.ReplaceNodes(XmlDocumentType.Create('r')), 'ReplaceNodes');
        Assert.AreEqual('@0', State(E), 'ReplaceNodes');

        E := RootWithChild();
        Assert.IsFalse(E.ReplaceNodes(5, XmlDocumentType.Create('r')), 'ReplaceNodes value, doctype');
        Assert.AreEqual('T[5]@0', State(E), 'ReplaceNodes value, doctype');
    end;

    [Test]
    procedure XmlElement_SiblingCallWithDocumentTypeResultUsed_ReturnsFalse()
    // CLAIM: with the result used, the three sibling calls return false for a document type, and ReplaceWith has removed the element
    var
        E: XmlElement;
        C: XmlElement;
    begin
        E := RootWithChild(C);
        Assert.IsFalse(C.AddBeforeSelf(XmlDocumentType.Create('r')), 'AddBeforeSelf');
        Assert.AreEqual('E[c]@0', State(E), 'AddBeforeSelf');

        E := RootWithChild(C);
        Assert.IsFalse(C.AddAfterSelf(XmlDocumentType.Create('r')), 'AddAfterSelf');
        Assert.AreEqual('E[c]@0', State(E), 'AddAfterSelf');

        E := RootWithChild(C);
        Assert.IsFalse(C.ReplaceWith(XmlDocumentType.Create('r')), 'ReplaceWith');
        Assert.AreEqual('@0', State(E), 'ReplaceWith');
    end;

    [Test]
    procedure XmlElement_SiblingString_BehindTextNode_JoinsIt()
    // CLAIM: one string that lands behind a text node is appended to it, and a string before a text node stays a node of its own
    var
        E: XmlElement;
        C: XmlElement;
    begin
        E := TextAndChild(C);
        C.AddBeforeSelf('s');
        Assert.AreEqual('T[xs]E[c]@0', State(E), 'AddBeforeSelf');

        E := TextAndChild(C);
        C.ReplaceWith('s');
        Assert.AreEqual('T[xs]@0', State(E), 'ReplaceWith');

        E := RootWithChild(C);
        E.Add(XmlText.Create('y'));
        C.AddAfterSelf('s');
        Assert.AreEqual('E[c]T[s]T[y]@0', State(E), 'AddAfterSelf before a text node');
    end;

    [Test]
    procedure XmlNode_SiblingStrings_NextToCDataCommentOrInstruction_JoinOnlyText()
    // CLAIM: next to a CDATA section, a comment or a processing instruction, two strings make one text node and a string before the
    // node joins the text node before it
    var
        CData: XmlCData;
        Comment: XmlComment;
        Instruction: XmlProcessingInstruction;
    begin
        CData := XmlCData.Create('k');
        Comment := XmlComment.Create('m');
        Instruction := XmlProcessingInstruction.Create('p', 'q');
        AssertNeighbor(CData.AsXmlNode(), 'K[k]');
        AssertNeighbor(Comment.AsXmlNode(), 'M[m]');
        AssertNeighbor(Instruction.AsXmlNode(), 'P');
    end;

    local procedure AssertNeighbor(Neighbor: XmlNode; Shown: Text)
    var
        E: XmlElement;
        N: XmlNode;
        L: XmlNodeList;
    begin
        E := XmlElement.Create('r');
        E.Add(Neighbor);
        L := E.GetChildNodes();
        L.Get(1, N);
        N.AddAfterSelf('s', 't');
        Assert.AreEqual(Shown + 'T[st]@0', State(E), 'AddAfterSelf ' + Shown);

        E := XmlElement.Create('r');
        E.Add(XmlText.Create('x'));
        E.Add(Neighbor);
        L := E.GetChildNodes();
        L.Get(2, N);
        N.AddBeforeSelf('s');
        Assert.AreEqual('T[xs]' + Shown + '@0', State(E), 'AddBeforeSelf ' + Shown);

        E := XmlElement.Create('r');
        E.Add(XmlText.Create('x'));
        E.Add(Neighbor);
        L := E.GetChildNodes();
        L.Get(2, N);
        N.ReplaceWith('s');
        Assert.AreEqual('T[xs]@0', State(E), 'ReplaceWith ' + Shown);
    end;

    local procedure RootWithChild() E: XmlElement
    var
        C: XmlElement;
    begin
        E := RootWithChild(C);
    end;

    local procedure RootWithChild(var C: XmlElement) E: XmlElement
    begin
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(C);
    end;

    local procedure TextAndChild(var C: XmlElement) E: XmlElement
    begin
        E := XmlElement.Create('r');
        C := XmlElement.Create('c');
        E.Add(XmlText.Create('x'));
        E.Add(C);
    end;

    local procedure State(E: XmlElement): Text
    var
        L: XmlNodeList;
        N: XmlNode;
        R: Text;
    begin
        L := E.GetChildNodes();
        foreach N in L do
            case true of
                N.IsXmlCData():
                    R += 'K[' + N.AsXmlCData().Value() + ']';
                N.IsXmlText():
                    R += 'T[' + N.AsXmlText().Value() + ']';
                N.IsXmlElement():
                    R += 'E[' + N.AsXmlElement().Name() + ']';
                N.IsXmlComment():
                    R += 'M[' + N.AsXmlComment().Value() + ']';
                N.IsXmlProcessingInstruction():
                    R += 'P';
                N.IsXmlDocumentType():
                    R += 'D';
                else
                    R += '?';
            end;
        exit(R + '@' + Format(E.Attributes().Count()));
    end;
}
