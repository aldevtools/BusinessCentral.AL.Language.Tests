// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattributecollection/xmlattributecollection-get-string-xmlattribute-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 60019 ALTFixtureCleanup
// Probe: written for aldevtools/BusinessCentral.AL.Runner#8173, found by codeunit 77374 "COL List Search Xml Names" (#2758); measured with a small
//   standalone app on BC 28.5, then by the CI run of this pull request.
//
// The area: XmlAttributeCollection.Get(Name, var Attribute), the result used and as a statement, on an element that has attributes with the same
// local name in a namespace, for every way to make such an attribute, before and after the attribute without a namespace, and on a copy.
// Each observation is "<result> <value of the variable> | <statement> <value of the variable>"; the variable holds `held` before each call.
//
// Result: Get(Name) finds only an attribute without a namespace. Where the one with a namespace stands, how it was made and which prefix it
//   has play no part. A miss gives No, or XmlNodeNotFound as a statement, and leaves the variable.
//   - A default namespace declaration is found as xmlns. The declaration of a prefix and xml:lang are not found by their local name.
//   - A name in the form {namespace}name finds the attribute of that namespace, also xml:lang and the declaration of a prefix. The default
//     declaration is in no namespace, also for Get with a namespace argument.
//   - XmlAttribute.Create and SetAttribute raise an error for an attribute xmlns in the xmlns namespace.
//   - A letter with a combining mark is a name.
// Not in a test: a name that is no XML name stops the test in BC with an exception that no TryFunction or asserterror catches (measured on a local
//   BC 28.5: p:a, a:, :a, {}a, {urn:p}, {urn:p, 1a, @a, a name with a space, a name with a superscript 2 and the empty name).
//   So does Attributes().Set of xmlns in the xmlns namespace.
// BC versions: 27.5, 28.5, 29.0

codeunit 77375 "XML Attribute Get By Name"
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
    local procedure TryUsed(E: XmlElement; Name: Text; var A: XmlAttribute; var Found: Boolean)
    begin
        Found := E.Attributes().Get(Name, A);
    end;

    [TryFunction]
    local procedure TryStatement(E: XmlElement; Name: Text; var A: XmlAttribute)
    begin
        E.Attributes().Get(Name, A);
    end;

    /// The answer of Get with its result used and as a statement, each with the value of the variable after it; it holds `held` before.
    local procedure GetByName(E: XmlElement; Name: Text) Result: Text
    var
        A: XmlAttribute;
        Found: Boolean;
    begin
        A := XmlAttribute.Create('h', 'held');
        if TryUsed(E, Name, A, Found) then
            Result := Format(Found)
        else
            Result := Failed();
        Result += ' ' + A.Value() + ' | ';
        A := XmlAttribute.Create('h', 'held');
        if TryStatement(E, Name, A) then
            Result += 'ok'
        else
            Result += Failed();
        Result += ' ' + A.Value();
    end;

    [TryFunction]
    local procedure TryUsedNamespace(E: XmlElement; Name: Text; Uri: Text; var A: XmlAttribute; var Found: Boolean)
    begin
        Found := E.Attributes().Get(Name, Uri, A);
    end;

    [TryFunction]
    local procedure TryStatementNamespace(E: XmlElement; Name: Text; Uri: Text; var A: XmlAttribute)
    begin
        E.Attributes().Get(Name, Uri, A);
    end;

    /// The same for Get with a namespace argument.
    local procedure GetByNamespace(E: XmlElement; Name: Text; Uri: Text) Result: Text
    var
        A: XmlAttribute;
        Found: Boolean;
    begin
        A := XmlAttribute.Create('h', 'held');
        if TryUsedNamespace(E, Name, Uri, A, Found) then
            Result := Format(Found)
        else
            Result := Failed();
        Result += ' ' + A.Value() + ' | ';
        A := XmlAttribute.Create('h', 'held');
        if TryStatementNamespace(E, Name, Uri, A) then
            Result += 'ok'
        else
            Result += Failed();
        Result += ' ' + A.Value();
    end;

    local procedure Failed(): Text
    begin
        exit('ERR ' + GetLastErrorCode() + ': ' + GetLastErrorText());
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Parsed_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p" p:a="ns"/>', D);
        D.GetRoot(E);
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Parsed_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p" p:a="ns"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Parsed_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p" a="plain" p:a="ns"/>', D);
        D.GetRoot(E);
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Parsed_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p" p:a="ns"/>', D);
        D.GetRoot(E);
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Created_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Created_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Created_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_Created_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedDeclared_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (CreatedDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedDeclared_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (CreatedDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedDeclared_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (CreatedDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedDeclared_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (CreatedDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedInDefault_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (CreatedInDefault).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:p"/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedInDefault_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (CreatedInDefault).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:p"/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedInDefault_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (CreatedInDefault).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CreatedInDefault_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (CreatedInDefault).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:p"/>', D);
        D.GetRoot(E);
        E.Add(XmlAttribute.Create('a', 'urn:p', 'ns'));
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSet_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (CollectionSet).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.Attributes().Set('a', 'urn:p', 'ns');
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSet_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (CollectionSet).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.Attributes().Set('a', 'urn:p', 'ns');
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSet_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (CollectionSet).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.Attributes().Set('a', 'urn:p', 'ns');
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSet_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (CollectionSet).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.Attributes().Set('a', 'urn:p', 'ns');
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSetDeclared_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (CollectionSetDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.Attributes().Set('a', 'urn:p', 'ns');
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSetDeclared_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (CollectionSetDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.Attributes().Set('a', 'urn:p', 'ns');
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSetDeclared_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (CollectionSetDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.Attributes().Set('a', 'urn:p', 'ns');
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CollectionSetDeclared_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (CollectionSetDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.Attributes().Set('a', 'urn:p', 'ns');
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttribute_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'urn:p', 'ns');
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttribute_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'urn:p', 'ns');
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttribute_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.SetAttribute('a', 'urn:p', 'ns');
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttribute_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'urn:p', 'ns');
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttributeDeclared_NamespaceOnly_NotFoundByLocalName()
    // CLAIM: Get by the plain local name does not find an attribute that is only in a namespace (SetAttributeDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'urn:p', 'ns');
        Observer.Observe('local name', GetByName(E, 'a'));
        Observer.Expect('local name', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttributeDeclared_NamespaceFirst_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace, also when one with a namespace stands before it (SetAttributeDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'urn:p', 'ns');
        E.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(E, 'a'));
        E.RemoveAttribute('a');
        Observer.Observe('the plain one removed', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Expect('the plain one removed', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttributeDeclared_NamespaceLast_FindsTheOneWithout()
    // CLAIM: Get by name takes the attribute without a namespace when it stands first (SetAttributeDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'plain');
        E.SetAttribute('a', 'urn:p', 'ns');
        Observer.Observe('both', GetByName(E, 'a'));
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_SetAttributeDeclared_CopiedElement_NotFoundByLocalName()
    // CLAIM: The same on a copy of the element (SetAttributeDeclared).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        Q: XmlElement;
        C: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        E.SetAttribute('a', 'urn:p', 'ns');
        Q := XmlElement.Create('q');
        Q.Add(E);
        Q.Add(E);
        Q.GetChildElements().Get(2, N);
        C := N.AsXmlElement();
        Observer.Observe('namespace only', GetByName(C, 'a'));
        C.SetAttribute('a', 'plain');
        Observer.Observe('both', GetByName(C, 'a'));
        Observer.Expect('namespace only', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('both', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_ParsedPrefixes_FindsTheOneWithout()
    // CLAIM: In parsed text Get by name takes the attribute without a prefix, wherever it stands.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p" xmlns:q="urn:q" p:a="p" q:a="q" a="plain" p:b="pb"/>', D);
        D.GetRoot(E);
        Observer.Observe('a', GetByName(E, 'a'));
        Observer.Observe('b', GetByName(E, 'b'));
        Observer.Expect('a', 'Yes plain | ok plain');
        Observer.Expect('b', 'No held | ERR XmlNodeNotFound: The XML node with the name ''b'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_ElementNamespace_FindsTheOneWithout()
    // CLAIM: The default namespace and the prefix of the element play no part.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<p:r xmlns:p="urn:p" p:a="ns" b="plain"/>', D);
        D.GetRoot(E);
        Observer.Observe('a', GetByName(E, 'a'));
        Observer.Observe('b', GetByName(E, 'b'));
        XmlDocument.ReadFrom('<r xmlns="urn:d" a="plain"/>', D);
        D.GetRoot(E);
        Observer.Observe('default namespace', GetByName(E, 'a'));
        Observer.Expect('a', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Expect('b', 'Yes plain | ok plain');
        Observer.Expect('default namespace', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DeclarationParsed_FoundAsXmlnsOnly()
    // CLAIM: A default declaration is found by xmlns, a declaration of a prefix is not found by the prefix (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:d" xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        Observer.Observe('xmlns', GetByName(E, 'xmlns'));
        Observer.Observe('p', GetByName(E, 'p'));
        E.SetAttribute('p', 'plain');
        Observer.Observe('p beside the declaration', GetByName(E, 'p'));
        Observer.Expect('xmlns', 'Yes urn:d | ok urn:d');
        Observer.Expect('p', 'No held | ERR XmlNodeNotFound: The XML node with the name ''p'' could not be found. held');
        Observer.Expect('p beside the declaration', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DeclarationCreated_NotFoundByPrefix()
    // CLAIM: A declaration of a prefix is not found by the prefix (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:p'));
        Observer.Observe('xmlns', GetByName(E, 'xmlns'));
        Observer.Observe('p', GetByName(E, 'p'));
        E.SetAttribute('p', 'plain');
        Observer.Observe('p beside the declaration', GetByName(E, 'p'));
        Observer.Expect('xmlns', 'No held | ERR XmlNodeNotFound: The XML node with the name ''xmlns'' could not be found. held');
        Observer.Expect('p', 'No held | ERR XmlNodeNotFound: The XML node with the name ''p'' could not be found. held');
        Observer.Expect('p beside the declaration', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DeclarationSetAttributeXmlns_NotFoundByPrefix()
    // CLAIM: A declaration of a prefix is not found by the prefix (SetAttributeXmlns).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.SetAttribute('p', 'http://www.w3.org/2000/xmlns/', 'urn:p');
        Observer.Observe('xmlns', GetByName(E, 'xmlns'));
        Observer.Observe('p', GetByName(E, 'p'));
        E.SetAttribute('p', 'plain');
        Observer.Observe('p beside the declaration', GetByName(E, 'p'));
        Observer.Expect('xmlns', 'No held | ERR XmlNodeNotFound: The XML node with the name ''xmlns'' could not be found. held');
        Observer.Expect('p', 'No held | ERR XmlNodeNotFound: The XML node with the name ''p'' could not be found. held');
        Observer.Expect('p beside the declaration', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_XmlLangParsed_NotFoundByLocalName()
    // CLAIM: xml:lang is not found by lang (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xml:lang="en"/>', D);
        D.GetRoot(E);
        Observer.Observe('lang', GetByName(E, 'lang'));
        E.SetAttribute('lang', 'plain');
        Observer.Observe('lang beside xml:lang', GetByName(E, 'lang'));
        Observer.Expect('lang', 'No held | ERR XmlNodeNotFound: The XML node with the name ''lang'' could not be found. held');
        Observer.Expect('lang beside xml:lang', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_XmlLangCreated_NotFoundByLocalName()
    // CLAIM: xml:lang is not found by lang (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.Add(XmlAttribute.Create('lang', 'http://www.w3.org/XML/1998/namespace', 'en'));
        Observer.Observe('lang', GetByName(E, 'lang'));
        E.SetAttribute('lang', 'plain');
        Observer.Observe('lang beside xml:lang', GetByName(E, 'lang'));
        Observer.Expect('lang', 'No held | ERR XmlNodeNotFound: The XML node with the name ''lang'' could not be found. held');
        Observer.Expect('lang beside xml:lang', 'Yes plain | ok plain');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_OtherName_NotFound()
    // CLAIM: Get compares the name with its case, and answers No for a name no attribute has.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.SetAttribute('a', 'plain');
        Observer.Observe('upper case', GetByName(E, 'A'));
        Observer.Observe('missing', GetByName(E, 'zz'));
        Observer.Observe('xmlns without a declaration', GetByName(E, 'xmlns'));
        Observer.Expect('upper case', 'No held | ERR XmlNodeNotFound: The XML node with the name ''A'' could not be found. held');
        Observer.Expect('missing', 'No held | ERR XmlNodeNotFound: The XML node with the name ''zz'' could not be found. held');
        Observer.Expect('xmlns without a declaration', 'No held | ERR XmlNodeNotFound: The XML node with the name ''xmlns'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_ExpandedName_FindsByNamespace()
    // CLAIM: A name in the form {namespace}name is an expanded name.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns:p="urn:p" p:a="ns" a="plain"/>', D);
        D.GetRoot(E);
        Observer.Observe('with the namespace', GetByName(E, '{urn:p}a'));
        Observer.Observe('other namespace', GetByName(E, '{urn:x}a'));
        Observer.Expect('with the namespace', 'Yes ns | ok ns');
        Observer.Expect('other namespace', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{urn:x}a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_OtherElement()
    // CLAIM: The attributes of a parent or a child are not found.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        N: XmlNode;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r a="root"><c b="child"/></r>', D);
        D.GetRoot(E);
        Observer.Observe('of the child', GetByName(E, 'b'));
        E.GetChildElements().Get(1, N);
        Observer.Observe('of the parent', GetByName(N.AsXmlElement(), 'a'));
        Observer.Expect('of the child', 'No held | ERR XmlNodeNotFound: The XML node with the name ''b'' could not be found. held');
        Observer.Expect('of the parent', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_NoAttributes()
    // CLAIM: An element without attributes finds none.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        Observer.Observe('a', GetByName(E, 'a'));
        Observer.Expect('a', 'No held | ERR XmlNodeNotFound: The XML node with the name ''a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_ExpandedName_XmlNamespace_FindsXmlLang()
    // CLAIM: An expanded name in the xml namespace finds xml:lang.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xml:lang="en" lang="plain"/>', D);
        D.GetRoot(E);
        Observer.Observe('lang', GetByName(E, '{http://www.w3.org/XML/1998/namespace}lang'));
        Observer.Observe('space', GetByName(E, '{http://www.w3.org/XML/1998/namespace}space'));
        Observer.Expect('lang', 'Yes en | ok en');
        Observer.Expect('space', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/XML/1998/namespace}space'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_ExpandedName_XmlnsNamespace_FindsTheDeclaration()
    // CLAIM: An expanded name in the xmlns namespace finds the declaration of a prefix.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:d" xmlns:p="urn:p" p="plain"/>', D);
        D.GetRoot(E);
        Observer.Observe('p', GetByName(E, '{http://www.w3.org/2000/xmlns/}p'));
        Observer.Observe('q', GetByName(E, '{http://www.w3.org/2000/xmlns/}q'));
        Observer.Observe('xmlns', GetByName(E, '{http://www.w3.org/2000/xmlns/}xmlns'));
        Observer.Expect('p', 'Yes urn:p | ok urn:p');
        Observer.Expect('q', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}q'' could not be found. held');
        Observer.Expect('xmlns', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}xmlns'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_ExpandedName_Created_FindsByNamespace()
    // CLAIM: An expanded name finds an attribute that a call made.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.SetAttribute('a', 'plain');
        E.Add(XmlAttribute.Create('a', 'urn:p', 'created'));
        E.Attributes().Set('a', 'urn:q', 'set');
        E.SetAttribute('a', 'urn:s', 'element');
        Observer.Observe('created', GetByName(E, '{urn:p}a'));
        Observer.Observe('set', GetByName(E, '{urn:q}a'));
        Observer.Observe('element', GetByName(E, '{urn:s}a'));
        Observer.Observe('missing', GetByName(E, '{urn:x}a'));
        Observer.Expect('created', 'Yes created | ok created');
        Observer.Expect('set', 'Yes set | ok set');
        Observer.Expect('element', 'Yes element | ok element');
        Observer.Expect('missing', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{urn:x}a'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DefaultDeclarationCreated_FoundAsXmlns()
    // CLAIM: A default declaration that a call made is found by xmlns (Created).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r', 'urn:d');
        E.Add(XmlAttribute.Create('xmlns', 'urn:d'));
        Observer.Observe('xmlns', GetByName(E, 'xmlns'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/2000/xmlns/}xmlns'));
        Observer.Expect('xmlns', 'Yes urn:d | ok urn:d');
        Observer.Expect('expanded', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}xmlns'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DefaultDeclarationCollectionSet_FoundAsXmlns()
    // CLAIM: A default declaration that a call made is found by xmlns (CollectionSet).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r', 'urn:d');
        E.Attributes().Set('xmlns', 'urn:d');
        Observer.Observe('xmlns', GetByName(E, 'xmlns'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/2000/xmlns/}xmlns'));
        Observer.Expect('xmlns', 'Yes urn:d | ok urn:d');
        Observer.Expect('expanded', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}xmlns'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DefaultDeclarationSetAttribute_FoundAsXmlns()
    // CLAIM: A default declaration that a call made is found by xmlns (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r', 'urn:d');
        E.SetAttribute('xmlns', 'urn:d');
        Observer.Observe('xmlns', GetByName(E, 'xmlns'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/2000/xmlns/}xmlns'));
        Observer.Expect('xmlns', 'Yes urn:d | ok urn:d');
        Observer.Expect('expanded', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}xmlns'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_CombiningMark_Found()
    // CLAIM: A letter with a combining mark is a name, and another name than the one letter for both.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r é="plain"/>', D);
        D.GetRoot(E);
        Observer.Observe('two characters', GetByName(E, 'é'));
        Observer.Observe('one character', GetByName(E, 'é'));
        Observer.Expect('two characters', 'Yes plain | ok plain');
        Observer.Expect('one character', 'No held | ERR XmlNodeNotFound: The XML node with the name ''é'' could not be found. held');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_XmlLangCollectionSet_NotFoundByLocalName()
    // CLAIM: xml:lang is not found by lang (CollectionSet).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.Attributes().Set('lang', 'http://www.w3.org/XML/1998/namespace', 'en');
        Observer.Observe('alone', GetByName(E, 'lang'));
        E.SetAttribute('lang', 'plain');
        Observer.Observe('beside the plain one', GetByName(E, 'lang'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/XML/1998/namespace}lang'));
        Observer.Expect('alone', 'No held | ERR XmlNodeNotFound: The XML node with the name ''lang'' could not be found. held');
        Observer.Expect('beside the plain one', 'Yes plain | ok plain');
        Observer.Expect('expanded', 'Yes en | ok en');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_XmlLangSetAttribute_NotFoundByLocalName()
    // CLAIM: xml:lang is not found by lang (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.SetAttribute('lang', 'http://www.w3.org/XML/1998/namespace', 'en');
        Observer.Observe('alone', GetByName(E, 'lang'));
        E.SetAttribute('lang', 'plain');
        Observer.Observe('beside the plain one', GetByName(E, 'lang'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/XML/1998/namespace}lang'));
        Observer.Expect('alone', 'No held | ERR XmlNodeNotFound: The XML node with the name ''lang'' could not be found. held');
        Observer.Expect('beside the plain one', 'Yes plain | ok plain');
        Observer.Expect('expanded', 'Yes en | ok en');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DeclarationCreatedXmlns_NotFoundByPrefix()
    // CLAIM: An attribute p created in the xmlns namespace is not found by p.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.Add(XmlAttribute.Create('p', 'http://www.w3.org/2000/xmlns/', 'urn:p'));
        Observer.Observe('alone', GetByName(E, 'p'));
        E.SetAttribute('p', 'plain');
        Observer.Observe('beside the plain one', GetByName(E, 'p'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/2000/xmlns/}p'));
        Observer.Expect('alone', 'No held | ERR XmlNodeNotFound: The XML node with the name ''p'' could not be found. held');
        Observer.Expect('beside the plain one', 'Yes plain | ok plain');
        Observer.Expect('expanded', 'Yes urn:p | ok urn:p');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_Get_DeclarationCollectionSetXmlns_NotFoundByPrefix()
    // CLAIM: An attribute p set in the xmlns namespace is not found by p.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        E.Attributes().Set('p', 'http://www.w3.org/2000/xmlns/', 'urn:p');
        Observer.Observe('alone', GetByName(E, 'p'));
        E.SetAttribute('p', 'plain');
        Observer.Observe('beside the plain one', GetByName(E, 'p'));
        Observer.Observe('expanded', GetByName(E, '{http://www.w3.org/2000/xmlns/}p'));
        Observer.Expect('alone', 'No held | ERR XmlNodeNotFound: The XML node with the name ''p'' could not be found. held');
        Observer.Expect('beside the plain one', 'Yes plain | ok plain');
        Observer.Expect('expanded', 'Yes urn:p | ok urn:p');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_Create_XmlnsInTheXmlnsNamespace_Throws()
    // CLAIM: No attribute xmlns can be created in the xmlns namespace, whatever its value is.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
        A: XmlAttribute;
    begin
        Initialize();

        E := XmlElement.Create('r');
        ClearLastError();
        asserterror A := XmlAttribute.Create('xmlns', 'http://www.w3.org/2000/xmlns/', 'urn:d');
        Observer.Observe('urn:d', GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
        asserterror A := XmlAttribute.Create('xmlns', 'http://www.w3.org/2000/xmlns/', '');
        Observer.Observe('empty value', GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
        asserterror A := XmlAttribute.Create('xmlns', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        Observer.Observe('xml namespace', GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
        asserterror A := XmlAttribute.Create('xmlns', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/2000/xmlns/');
        Observer.Observe('xmlns namespace', GetLastErrorCode() + ': ' + GetLastErrorText());
        Observer.Observe('attributes', Format(E.Attributes().Count()));
        Observer.Expect('urn:d', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('empty value', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('xml namespace', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('xmlns namespace', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('attributes', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElement_SetAttribute_XmlnsInTheXmlnsNamespace_Throws()
    // CLAIM: SetAttribute makes no attribute xmlns in the xmlns namespace, whatever its value is.
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r');
        ClearLastError();
        asserterror E.SetAttribute('xmlns', 'http://www.w3.org/2000/xmlns/', 'urn:d');
        Observer.Observe('urn:d', GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
        asserterror E.SetAttribute('xmlns', 'http://www.w3.org/2000/xmlns/', '');
        Observer.Observe('empty value', GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
        asserterror E.SetAttribute('xmlns', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/XML/1998/namespace');
        Observer.Observe('xml namespace', GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
        asserterror E.SetAttribute('xmlns', 'http://www.w3.org/2000/xmlns/', 'http://www.w3.org/2000/xmlns/');
        Observer.Observe('xmlns namespace', GetLastErrorCode() + ': ' + GetLastErrorText());
        Observer.Observe('attributes', Format(E.Attributes().Count()));
        Observer.Expect('urn:d', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('empty value', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('xml namespace', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('xmlns namespace', 'Argument: Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('attributes', '0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_GetWithNamespace_DefaultDeclarationParsed_IsInNoNamespace()
    // CLAIM: Get with a namespace argument finds the default declaration in no namespace, not in the xmlns namespace (Parsed).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        XmlDocument.ReadFrom('<r xmlns="urn:d" xmlns:p="urn:p"/>', D);
        D.GetRoot(E);
        Observer.Observe('no namespace', GetByNamespace(E, 'xmlns', ''));
        Observer.Observe('xmlns namespace', GetByNamespace(E, 'xmlns', 'http://www.w3.org/2000/xmlns/'));
        Observer.Observe('prefix, no namespace', GetByNamespace(E, 'p', ''));
        Observer.Observe('prefix, xmlns namespace', GetByNamespace(E, 'p', 'http://www.w3.org/2000/xmlns/'));
        Observer.Expect('no namespace', 'Yes urn:d | ok urn:d');
        Observer.Expect('xmlns namespace', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}xmlns'' could not be found. held');
        Observer.Expect('prefix, no namespace', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{}p'' could not be found. held');
        Observer.Expect('prefix, xmlns namespace', 'Yes urn:p | ok urn:p');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollection_GetWithNamespace_DefaultDeclarationSetAttribute_IsInNoNamespace()
    // CLAIM: Get with a namespace argument finds the default declaration in no namespace, not in the xmlns namespace (SetAttribute).
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        E: XmlElement;
    begin
        Initialize();

        E := XmlElement.Create('r', 'urn:d');
        E.SetAttribute('xmlns', 'urn:d');
        Observer.Observe('no namespace', GetByNamespace(E, 'xmlns', ''));
        Observer.Observe('xmlns namespace', GetByNamespace(E, 'xmlns', 'http://www.w3.org/2000/xmlns/'));
        Observer.Observe('prefix, no namespace', GetByNamespace(E, 'p', ''));
        Observer.Observe('prefix, xmlns namespace', GetByNamespace(E, 'p', 'http://www.w3.org/2000/xmlns/'));
        Observer.Expect('no namespace', 'Yes urn:d | ok urn:d');
        Observer.Expect('xmlns namespace', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}xmlns'' could not be found. held');
        Observer.Expect('prefix, no namespace', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{}p'' could not be found. held');
        Observer.Expect('prefix, xmlns namespace', 'No held | ERR XmlNodeNotFound: The XML node with the name ''{http://www.w3.org/2000/xmlns/}p'' could not be found. held');
        Observer.Verify();
    end;
}
