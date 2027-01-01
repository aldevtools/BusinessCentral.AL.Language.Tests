// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clear-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), ALTFixtureCleanup (codeunit 60019), self-contained codeunit 90420
// Probe: values observed on BC 29 (SaaS sandbox, 2026-10-29)
// Facts: Clear(x) on XmlElement / XmlNode / XmlDocument variables: what the cleared variable reads as, and whether a second variable that holds the same node still sees it.
//   ClearXmlNamespaceManager_* and ClearXmlNameTable_* (al-runner 10605): Clear of an XmlNamespaceManager (prefixes, built-in prefixes, default namespace, scope stack, NameTable,
//   a second variable assigned before the Clear or without one, an XPath query with a prefix, a manager never initialised, Clear twice, a manager passed by var and by value,
//   a global manager) and Clear of an XmlNameTable. Values: BC 28.5 (28.5.54976.59776); 27.5 and 29.0 by CI.
//   ClearXmlAttribute_* (al-runner 11212): Clear of an XmlAttribute that holds an attribute (nine kinds of attribute; a local, a global, a value and a var parameter, an array element,
//   an array, ClearAll). The variable reads as never assigned; every other variable, node, element and document keeps the attribute. Values: BC 28.5 (28.5.54976.60419); 27.5 and 29.0 by CI.
// BC versions: 27, 28, 29
codeunit 90420 "LT UL Clear Xml Ref"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryName(E: XmlElement; var Result: Text)
    begin
        Result := E.Name();
    end;

    [TryFunction]
    local procedure TryNodeIsElement(N: XmlNode; var Result: Boolean)
    begin
        Result := N.IsXmlElement();
    end;

    [TryFunction]
    local procedure TryNodeAsElementName(N: XmlNode; var Result: Text)
    var
        E: XmlElement;
    begin
        E := N.AsXmlElement();
        Result := E.Name();
    end;

    [TryFunction]
    local procedure TryDocRoot(D: XmlDocument; var Result: Text)
    var
        R: XmlElement;
    begin
        D.GetRoot(R);
        Result := R.Name();
    end;

    local procedure Probe(Observer: Codeunit "Probe Observer"; Label: Text; E: XmlElement)
    var
        Txt: Text;
    begin
        if TryName(E, Txt) then
            Observer.Observe(Label + '|name', Txt)
        else
            Observer.ObserveError(Label + '|name');
    end;

    [Test]
    procedure ClearXmlElement_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        Alias: XmlElement;
        Doc: XmlDocument;
        Root: XmlElement;
        Child: XmlElement;
        Txt: Text;
    begin
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('root');
        Doc.Add(Root);
        Child := XmlElement.Create('child');
        Root.Add(Child);
        E := Child;
        Alias := Child;
        Clear(E);
        Probe(Observer, 'cleared element', E);
        Probe(Observer, 'alias element', Alias);
        Probe(Observer, 'original variable', Child);
        Doc.GetRoot(Root);
        Observer.Observe('root text after clear', Root.AsXmlNode().AsXmlElement().InnerXml());
        Observer.Observe('child still in doc', Format(Root.GetChildElements().Count()));
        E := XmlElement.Create('again');
        Probe(Observer, 'cleared element reassigned', E);
                Observer.Expect('cleared element|name|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('cleared element|name|code', 'NotInitialized');
        Observer.Expect('alias element|name', 'child');
        Observer.Expect('original variable|name', 'child');
        Observer.Expect('root text after clear', '<child />');
        Observer.Expect('child still in doc', '1');
        Observer.Expect('cleared element reassigned|name', 'again');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlElement_NeverAssigned()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
    begin
        Probe(Observer, 'never assigned', E);
        Clear(E);
        Probe(Observer, 'cleared never assigned', E);
                Observer.Expect('never assigned|name|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('never assigned|name|code', 'NotInitialized');
        Observer.Expect('cleared never assigned|name|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('cleared never assigned|name|code', 'NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNode_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        N: XmlNode;
        Alias: XmlNode;
        B: Boolean;
        Txt: Text;
    begin
        E := XmlElement.Create('elem');
        N := E.AsXmlNode();
        Alias := N;
        Clear(N);
        if TryNodeIsElement(N, B) then
            Observer.Observe('cleared node|is element', Format(B))
        else
            Observer.ObserveError('cleared node|is element');
        if TryNodeAsElementName(N, Txt) then
            Observer.Observe('cleared node|as element name', Txt)
        else
            Observer.ObserveError('cleared node|as element name');
        if TryNodeIsElement(Alias, B) then
            Observer.Observe('alias node|is element', Format(B))
        else
            Observer.ObserveError('alias node|is element');
        if TryNodeAsElementName(Alias, Txt) then
            Observer.Observe('alias node|as element name', Txt)
        else
            Observer.ObserveError('alias node|as element name');
        Observer.Observe('source element name', E.Name());
                Observer.Expect('cleared node|is element', 'No');
        Observer.Expect('cleared node|as element name|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlNode to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('cleared node|as element name|code', 'Conversion');
        Observer.Expect('alias node|is element', 'Yes');
        Observer.Expect('alias node|as element name', 'elem');
        Observer.Expect('source element name', 'elem');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryWrite(D: XmlDocument; var Result: Text)
    begin
        D.WriteTo(Result);
    end;

    [TryFunction]
    local procedure TryAddFresh(D: XmlDocument)
    begin
        D.Add(XmlElement.Create('fresh'));
    end;

    local procedure Write(Observer: Codeunit "Probe Observer"; Label: Text; D: XmlDocument)
    var
        Out: Text;
    begin
        if TryWrite(D, Out) then
            Observer.Observe(Label + '|writeto last tag', Out.Substring(Out.LastIndexOf('<')))
        else
            Observer.ObserveError(Label + '|writeto');
    end;

    [Test]
    procedure ClearXmlDocument_SecondVariable()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        Alias: XmlDocument;
        Txt: Text;
    begin
        D := XmlDocument.Create();
        D.Add(XmlElement.Create('root'));
        Alias := D;
        Clear(D);
        if TryDocRoot(D, Txt) then
            Observer.Observe('cleared doc|root', Txt)
        else
            Observer.ObserveError('cleared doc|root');
        if TryDocRoot(Alias, Txt) then
            Observer.Observe('alias doc|root', Txt)
        else
            Observer.ObserveError('alias doc|root');
        Write(Observer, 'cleared doc', D);
        Write(Observer, 'alias doc', Alias);
        if TryAddFresh(D) then
            Observer.Observe('cleared doc|add', 'ok')
        else
            Observer.ObserveError('cleared doc|add');
        Write(Observer, 'cleared doc after add', D);
        Write(Observer, 'alias doc after add', Alias);
                Observer.Expect('cleared doc|root|text', 'The XML node is not set.');
        Observer.Expect('cleared doc|root|code', 'XmlNodeNotFound');
        Observer.Expect('alias doc|root', 'root');
        Observer.Expect('cleared doc|writeto|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('cleared doc|writeto|code', 'InvalidOperation');
        Observer.Expect('alias doc|writeto last tag', '<root />');
        Observer.Expect('cleared doc|add', 'ok');
        Observer.Expect('cleared doc after add|writeto last tag', '<fresh />');
        Observer.Expect('alias doc after add|writeto last tag', '<root />');
        Observer.Verify();
    end;

    var
        GlobalMgr: XmlNamespaceManager;

    local procedure NewManager(var Mgr: XmlNamespaceManager; var Doc: XmlDocument)
    begin
        Doc := XmlDocument.Create();
        Mgr.NameTable(Doc.NameTable());
    end;

    // A Boolean as '1' or '0': independent of the UI language and of what Format(x, 0, 9) writes on a BC version.
    local procedure BoolText(Value: Boolean): Text
    begin
        if Value then
            exit('1');
        exit('0');
    end;

    // The Boolean of LookupNamespace and the Uri it hands back, as '<1 or 0>, uri=[<uri>]'.
    local procedure NsLookup(var Mgr: XmlNamespaceManager; Prefix: Text): Text
    var
        Uri: Text;
        Found: Boolean;
    begin
        Found := Mgr.LookupNamespace(Prefix, Uri);
        exit(BoolText(Found) + ', uri=[' + Uri + ']');
    end;

    // The Boolean of LookupPrefix and the prefix it hands back, as '<1 or 0>, prefix=[<prefix>]'.
    local procedure PrefixLookup(var Mgr: XmlNamespaceManager; Uri: Text): Text
    var
        Prefix: Text;
        Found: Boolean;
    begin
        Found := Mgr.LookupPrefix(Uri, Prefix);
        exit(BoolText(Found) + ', prefix=[' + Prefix + ']');
    end;

    // The Boolean of SelectNodes and the node count, as '<1 or 0>, count=<n>'.
    local procedure SelectCount(var Doc: XmlDocument; var Mgr: XmlNamespaceManager; XPath: Text): Text
    var
        Nodes: XmlNodeList;
        Found: Boolean;
    begin
        Found := Doc.SelectNodes(XPath, Mgr, Nodes);
        exit(BoolText(Found) + ', count=' + Format(Nodes.Count()));
    end;

    // The Boolean of XmlNameTable.Get and the atomized name it hands back, as '<1 or 0>, [<name>]'.
    local procedure NameLookup(var Table: XmlNameTable; Name: Text): Text
    var
        Atomized: Text;
        Found: Boolean;
    begin
        Found := Table.Get(Name, Atomized);
        exit(BoolText(Found) + ', [' + Atomized + ']');
    end;

    local procedure ClearByVar(var Mgr: XmlNamespaceManager)
    begin
        Clear(Mgr);
    end;

    local procedure ClearByValue(Mgr: XmlNamespaceManager)
    begin
        Clear(Mgr);
    end;

    [Test]
    procedure ClearXmlNamespaceManager_AfterAddNamespace_PrefixIsGone()
    // CLAIM: Clear(Mgr) removes a prefix added with AddNamespace: the lookup of the prefix and of its URI find nothing afterwards.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Observer.Observe('before|LookupNamespace a', NsLookup(Mgr, 'a'));
        Observer.Observe('before|HasNamespace a', BoolText(Mgr.HasNamespace('a')));
        Observer.Observe('before|LookupPrefix urn:a', PrefixLookup(Mgr, 'urn:a'));
        Clear(Mgr);
        Observer.Observe('after|LookupNamespace a', NsLookup(Mgr, 'a'));
        Observer.Observe('after|HasNamespace a', BoolText(Mgr.HasNamespace('a')));
        Observer.Observe('after|LookupPrefix urn:a', PrefixLookup(Mgr, 'urn:a'));
        Observer.Expect('before|LookupNamespace a', '1, uri=[urn:a]');
        Observer.Expect('before|HasNamespace a', '1');
        Observer.Expect('before|LookupPrefix urn:a', '1, prefix=[a]');
        Observer.Expect('after|LookupNamespace a', '0, uri=[]');
        Observer.Expect('after|HasNamespace a', '0');
        Observer.Expect('after|LookupPrefix urn:a', '0, prefix=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_BuiltInPrefixes_StayKnown()
    // CLAIM: Clear(Mgr) keeps the built-in prefixes xml and xmlns and the empty prefix known.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Observer.Observe('before|xml', NsLookup(Mgr, 'xml'));
        Observer.Observe('before|xmlns', NsLookup(Mgr, 'xmlns'));
        Observer.Observe('before|empty prefix', NsLookup(Mgr, ''));
        Clear(Mgr);
        Observer.Observe('after|xml', NsLookup(Mgr, 'xml'));
        Observer.Observe('after|xmlns', NsLookup(Mgr, 'xmlns'));
        Observer.Observe('after|empty prefix', NsLookup(Mgr, ''));
        Observer.Expect('before|xml', '1, uri=[http://www.w3.org/XML/1998/namespace]');
        Observer.Expect('before|xmlns', '1, uri=[http://www.w3.org/2000/xmlns/]');
        Observer.Expect('before|empty prefix', '1, uri=[]');
        Observer.Expect('after|xml', '1, uri=[http://www.w3.org/XML/1998/namespace]');
        Observer.Expect('after|xmlns', '1, uri=[http://www.w3.org/2000/xmlns/]');
        Observer.Expect('after|empty prefix', '1, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_AddNamespaceAfter_NewPrefixIsFound()
    // CLAIM: After Clear(Mgr), AddNamespace adds a prefix that is found again.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Clear(Mgr);
        Mgr.AddNamespace('b', 'urn:b');
        Observer.Observe('after Clear and add b|b', NsLookup(Mgr, 'b'));
        Observer.Expect('after Clear and add b|b', '1, uri=[urn:b]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_AddNamespaceAfter_OldPrefixCanBeAddedAgain()
    // CLAIM: After Clear(Mgr), a prefix that was added before Clear can be added again.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Clear(Mgr);
        Mgr.AddNamespace('a', 'urn:a2');
        Observer.Observe('after Clear and add a again|a', NsLookup(Mgr, 'a'));
        Observer.Expect('after Clear and add a again|a', '1, uri=[urn:a2]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_NameTable_NameAddedBeforeIsNotInTableAfter()
    // CLAIM: Clear(Mgr) empties the NameTable of the manager: a name added before is not found afterwards.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
        MgrTable: XmlNameTable;
    begin
        NewManager(Mgr, Doc);
        MgrTable := Mgr.NameTable();
        MgrTable.Add('p');
        MgrTable := Mgr.NameTable();
        Observer.Observe('before Clear|Get p', NameLookup(MgrTable, 'p'));
        Clear(Mgr);
        MgrTable := Mgr.NameTable();
        Observer.Observe('after Clear|Get p', NameLookup(MgrTable, 'p'));
        Observer.Expect('before Clear|Get p', '1, [p]');
        Observer.Expect('after Clear|Get p', '0, []');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_NameTable_AfterClearAcceptsNamesAndFindsThem()
    // CLAIM: After Clear(Mgr), the NameTable accepts new names and finds them.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
        MgrTable: XmlNameTable;
    begin
        NewManager(Mgr, Doc);
        Clear(Mgr);
        MgrTable := Mgr.NameTable();
        Observer.Observe('after Clear|Add r', MgrTable.Add('r'));
        MgrTable := Mgr.NameTable();
        Observer.Observe('after Clear|Get r', NameLookup(MgrTable, 'r'));
        Observer.Expect('after Clear|Add r', 'r');
        Observer.Expect('after Clear|Get r', '1, [r]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_SecondVariableAssignedBefore_ClearOfOriginalLeavesCopy()
    // CLAIM: Clear of the original manager does not change a second variable that was assigned from it before the Clear.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Other := Mgr;
        Clear(Mgr);
        Observer.Observe('original|a', NsLookup(Mgr, 'a'));
        Observer.Observe('other|a', NsLookup(Other, 'a'));
        Observer.Expect('original|a', '0, uri=[]');
        Observer.Expect('other|a', '1, uri=[urn:a]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_SecondVariableAssignedBefore_ClearOfCopyLeavesOriginal()
    // CLAIM: Clear of the second variable does not change the original manager it was assigned from.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Other := Mgr;
        Clear(Other);
        Observer.Observe('original|a', NsLookup(Mgr, 'a'));
        Observer.Observe('other|a', NsLookup(Other, 'a'));
        Observer.Expect('original|a', '1, uri=[urn:a]');
        Observer.Expect('other|a', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_SecondVariableAssignedBefore_PrefixAddedToOriginalAfterClearOfCopyIsNotSeenInCopy()
    // CLAIM: After Clear of the copy, a prefix added to the original is not seen in the copy.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Other := Mgr;
        Clear(Other);
        Mgr.AddNamespace('c', 'urn:c');
        Observer.Observe('original|c', NsLookup(Mgr, 'c'));
        Observer.Observe('other|c', NsLookup(Other, 'c'));
        Observer.Expect('original|c', '1, uri=[urn:c]');
        Observer.Expect('other|c', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_AssignmentWithoutClear_PrefixAddedToOriginalIsSeenInCopy()
    // CLAIM: Without a Clear, a prefix added to the original after the assignment is seen in the second variable.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Other := Mgr;
        Mgr.AddNamespace('c', 'urn:c');
        Observer.Observe('other|c', NsLookup(Other, 'c'));
        Observer.Expect('other|c', '1, uri=[urn:c]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_AssignmentWithoutClear_PrefixAddedToCopyIsSeenInOriginal()
    // CLAIM: Without a Clear, a prefix added to the second variable is seen in the original.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Other := Mgr;
        Other.AddNamespace('d', 'urn:d');
        Observer.Observe('original|d', NsLookup(Mgr, 'd'));
        Observer.Expect('original|d', '1, uri=[urn:d]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_XPathWithPrefix_FindsNothingUntilPrefixIsAddedAgain()
    // CLAIM: After Clear(Mgr), an XPath query with a prefix finds nothing until the prefix is added again.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        if not XmlDocument.ReadFrom('<r xmlns:a="urn:a"><a:x/></r>', Doc) then
            Error('the document must parse');
        Mgr.NameTable(Doc.NameTable());
        Mgr.AddNamespace('a', 'urn:a');
        Observer.Observe('before Clear', SelectCount(Doc, Mgr, '//a:x'));
        Clear(Mgr);
        Observer.Observe('after Clear', SelectCount(Doc, Mgr, '//a:x'));
        Mgr.AddNamespace('a', 'urn:a');
        Observer.Observe('after Clear and AddNamespace', SelectCount(Doc, Mgr, '//a:x'));
        Observer.Expect('before Clear', '1, count=1');
        Observer.Expect('after Clear', '0, count=0');
        Observer.Expect('after Clear and AddNamespace', '1, count=1');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_NeverInitialised_RaisesNothing()
    // CLAIM: Clear of an XmlNamespaceManager that was never initialised raises no error.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Observer.Observe('before Clear|a', NsLookup(Mgr, 'a'));
        Clear(Mgr);
        Observer.Observe('after Clear|a', NsLookup(Mgr, 'a'));
        Observer.Expect('before Clear|a', '0, uri=[]');
        Observer.Expect('after Clear|a', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_NeverInitialised_AddNamespaceAfter_PrefixIsFound()
    // CLAIM: AddNamespace after Clear of a never initialised manager adds a prefix that is found.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Clear(Mgr);
        Mgr.AddNamespace('a', 'urn:a');
        Observer.Observe('after Clear and add a|a', NsLookup(Mgr, 'a'));
        Observer.Expect('after Clear and add a|a', '1, uri=[urn:a]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_PushedScope_PrefixesOfBothScopesAreGone()
    // CLAIM: Clear(Mgr) removes the prefixes of the outer and of the pushed scope.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Mgr.PushScope();
        Mgr.AddNamespace('s', 'urn:s');
        Observer.Observe('before Clear|s', NsLookup(Mgr, 's'));
        Clear(Mgr);
        Observer.Observe('after Clear|a', NsLookup(Mgr, 'a'));
        Observer.Observe('after Clear|s', NsLookup(Mgr, 's'));
        Observer.Expect('before Clear|s', '1, uri=[urn:s]');
        Observer.Expect('after Clear|a', '0, uri=[]');
        Observer.Expect('after Clear|s', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_PushedScope_PopScopeAfterClearRaisesNothingAndBringsNothingBack()
    // CLAIM: PopScope after Clear(Mgr) raises no error and brings no prefix back.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Mgr.PushScope();
        Mgr.AddNamespace('s', 'urn:s');
        Observer.Observe('before Clear|s', NsLookup(Mgr, 's'));
        Clear(Mgr);
        Mgr.PopScope();
        Observer.Observe('after PopScope|a', NsLookup(Mgr, 'a'));
        Observer.Observe('after PopScope|s', NsLookup(Mgr, 's'));
        Observer.Expect('before Clear|s', '1, uri=[urn:s]');
        Observer.Expect('after PopScope|a', '0, uri=[]');
        Observer.Expect('after PopScope|s', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_DefaultNamespace_EmptyPrefixIsResetToEmptyUri()
    // CLAIM: Clear(Mgr) resets the empty prefix from the default namespace URI to an empty URI, and the lookup still finds the empty prefix.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('', 'urn:d');
        Observer.Observe('before|empty prefix', NsLookup(Mgr, ''));
        Clear(Mgr);
        Observer.Observe('after|empty prefix', NsLookup(Mgr, ''));
        Observer.Expect('before|empty prefix', '1, uri=[urn:d]');
        Observer.Expect('after|empty prefix', '1, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_DefaultNamespace_OldUriHasNoPrefixAfter()
    // CLAIM: After Clear(Mgr), the URI of the old default namespace has no prefix.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('', 'urn:d');
        Observer.Observe('before|LookupPrefix urn:d', PrefixLookup(Mgr, 'urn:d'));
        Clear(Mgr);
        Observer.Observe('after|LookupPrefix urn:d', PrefixLookup(Mgr, 'urn:d'));
        Observer.Expect('before|LookupPrefix urn:d', '1, prefix=[]');
        Observer.Expect('after|LookupPrefix urn:d', '0, prefix=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_Twice_RaisesNothingAndPrefixStaysGone()
    // CLAIM: A second Clear(Mgr) raises no error and the prefix stays gone.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Clear(Mgr);
        Clear(Mgr);
        Observer.Observe('after Clear twice|a', NsLookup(Mgr, 'a'));
        Observer.Expect('after Clear twice|a', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_PassedByVar_ClearInProcedureClearsCallersManager()
    // CLAIM: Clear of a manager passed by var clears the caller's manager.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        ClearByVar(Mgr);
        Observer.Observe('caller|a', NsLookup(Mgr, 'a'));
        Observer.Expect('caller|a', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_PassedByValue_ClearInProcedureLeavesCallersManager()
    // CLAIM: Clear of a manager passed by value leaves the caller's manager unchanged.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        ClearByValue(Mgr);
        Observer.Observe('caller|a', NsLookup(Mgr, 'a'));
        Observer.Expect('caller|a', '1, uri=[urn:a]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_GlobalVariable_PrefixIsGone()
    // CLAIM: Clear(Mgr) of a global manager variable removes its prefix.
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
    begin
        Clear(GlobalMgr);
        NewManager(GlobalMgr, Doc);
        GlobalMgr.AddNamespace('a', 'urn:a');
        Observer.Observe('before|a', NsLookup(GlobalMgr, 'a'));
        Clear(GlobalMgr);
        Observer.Observe('after|a', NsLookup(GlobalMgr, 'a'));
        Observer.Expect('before|a', '1, uri=[urn:a]');
        Observer.Expect('after|a', '0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNameTable_NameAddedBeforeIsNotFoundAfter()
    // CLAIM: Clear of an XmlNameTable variable empties it: a name added before is not found afterwards.
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Table: XmlNameTable;
    begin
        Doc := XmlDocument.Create();
        Table := Doc.NameTable();
        Table.Add('k');
        Observer.Observe('before Clear|Get k', NameLookup(Table, 'k'));
        Clear(Table);
        Observer.Observe('after Clear|Get k', NameLookup(Table, 'k'));
        Observer.Expect('before Clear|Get k', '1, [k]');
        Observer.Expect('after Clear|Get k', '0, []');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNameTable_AfterClearAcceptsNamesAndFindsThem()
    // CLAIM: After Clear of an XmlNameTable, it accepts new names and finds them.
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Table: XmlNameTable;
    begin
        Doc := XmlDocument.Create();
        Table := Doc.NameTable();
        Table.Add('k');
        Clear(Table);
        Observer.Observe('after Clear|Add n', Table.Add('n'));
        Observer.Observe('after Clear|Get n', NameLookup(Table, 'n'));
        Observer.Expect('after Clear|Add n', 'n');
        Observer.Expect('after Clear|Get n', '1, [n]');
        Observer.Verify();
    end;

    // XmlAttribute (al-runner issue 11212). Kinds of attribute a variable can hold before the Clear:
    // 1 on the root of a document, 2 the same with a prefix, 3 a namespace declaration, 4 an xml: attribute, 5 on a nested element,
    // 6 on an element of no document, 7 made by Create and on no element, 8 the same with a namespace, 9 taken off its element.
    local procedure GetAttr(Kind: Integer; var Doc: XmlDocument; var Owner: XmlElement; var A: XmlAttribute)
    var
        Node: XmlNode;
    begin
        XmlDocument.ReadFrom('<r xmlns:n="urn:n" p="1" x="2" n:q="3" xml:lang="en"><c k="4"/></r>', Doc);
        Doc.GetRoot(Owner);
        case Kind of
            1, 9:
                Owner.Attributes().Get('x', A);
            2:
                Owner.Attributes().Get('q', 'urn:n', A);
            3:
                Owner.Attributes().Get(1, A);
            4:
                Owner.Attributes().Get('lang', 'http://www.w3.org/XML/1998/namespace', A);
            5:
                begin
                    Doc.SelectSingleNode('/r/c', Node);
                    Owner := Node.AsXmlElement();
                    Owner.Attributes().Get('k', A);
                end;
            6:
                begin
                    Owner := XmlElement.Create('e');
                    Owner.SetAttribute('x', '2');
                    Owner.Attributes().Get('x', A);
                end;
            7:
                A := XmlAttribute.Create('x', '2');
            8:
                A := XmlAttribute.Create('x', 'urn:n', '2');
        end;
        if Kind = 9 then
            A.Remove();
    end;

    [TryFunction]
    local procedure TryAttrMember(A: XmlAttribute; Member: Integer; var Result: Text)
    var
        Parent: XmlElement;
        Doc: XmlDocument;
        L: XmlNodeList;
        N: XmlNode;
        Ok: Boolean;
    begin
        case Member of
            1:
                Result := A.Name();
            2:
                Result := A.LocalName();
            3:
                Result := A.NamespacePrefix();
            4:
                Result := A.NamespaceUri();
            5:
                Result := A.Value();
            6:
                Result := Format(A.IsNamespaceDeclaration());
            7:
                Result := Format(A.GetParent(Parent));
            8:
                Result := Format(A.GetDocument(Doc));
            9:
                A.WriteTo(Result);
            10:
                begin
                    Ok := A.SelectNodes('.', L);
                    Result := Format(Ok);
                end;
            11:
                begin
                    Ok := A.SelectSingleNode('.', N);
                    Result := Format(Ok);
                end;
            12:
                Result := Format(A.AsXmlNode().IsXmlAttribute());
            13:
                begin
                    A.Value := 'new';
                    Result := 'set';
                end;
            14:
                begin
                    A.Remove();
                    Result := 'removed';
                end;
        end;
    end;

    local procedure AttrMember(A: XmlAttribute; Member: Integer): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryAttrMember(A, Member, Result) then
            exit(Result);
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Show(A: XmlAttribute): Text
    begin
        exit(AttrMember(A, 1) + '=' + AttrMember(A, 5));
    end;

    local procedure ClearParameter(A: XmlAttribute)
    begin
        Clear(A);
    end;

    local procedure ClearVarParameter(var A: XmlAttribute)
    begin
        Clear(A);
    end;

    // Every member of the cleared variable, for an attribute on the root of a document.
    [Test]
    procedure ClearXmlAttribute_MembersOfClearedVariable_RaiseNotInitializedExceptAsXmlNode()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Owner: XmlElement;
        A: XmlAttribute;
        Member: Integer;
    begin
        Initialize();
        for Member := 1 to 14 do begin
            GetAttr(1, Doc, Owner, A);
            Clear(A);
            Observer.Observe('member' + Format(Member), AttrMember(A, Member));
        end;
        Observer.Expect('member1', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member2', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member3', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member4', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member5', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member6', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member7', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('member8', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('member9', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('member10', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('member11', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Expect('member12', 'Yes');
        Observer.Expect('member13', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('member14', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    // Name and Value of the cleared variable, for every kind of attribute it held.
    [Test]
    procedure ClearXmlAttribute_EveryKindOfAttribute_VariableIsNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Owner: XmlElement;
        A: XmlAttribute;
        Kind: Integer;
    begin
        Initialize();
        for Kind := 1 to 9 do begin
            GetAttr(Kind, Doc, Owner, A);
            Observer.Observe('held' + Format(Kind), Show(A));
            Clear(A);
            Observer.Observe('cleared' + Format(Kind), Show(A));
        end;
        Observer.Expect('held1', 'x=2');
        Observer.Expect('cleared1', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held2', 'n:q=3');
        Observer.Expect('cleared2', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held3', 'xmlns:n=urn:n');
        Observer.Expect('cleared3', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held4', 'xml:lang=en');
        Observer.Expect('cleared4', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held5', 'k=4');
        Observer.Expect('cleared5', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held6', 'x=2');
        Observer.Expect('cleared6', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held7', 'x=2');
        Observer.Expect('cleared7', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held8', 'p0:x=2');
        Observer.Expect('cleared8', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('held9', 'x=2');
        Observer.Expect('cleared9', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    // A second variable and an XmlNode that hold the same attribute, for every kind of attribute.
    [Test]
    procedure ClearXmlAttribute_SecondVariableAndNode_KeepTheAttribute()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Owner: XmlElement;
        A: XmlAttribute;
        Alias: XmlAttribute;
        N: XmlNode;
        Kind: Integer;
    begin
        Initialize();
        for Kind := 1 to 9 do begin
            GetAttr(Kind, Doc, Owner, A);
            Alias := A;
            N := A.AsXmlNode();
            Clear(A);
            Observer.Observe('alias' + Format(Kind), Show(Alias) + '|parent ' + AttrMember(Alias, 7) + '|doc ' + AttrMember(Alias, 8));
            Observer.Observe('node' + Format(Kind), Format(N.IsXmlAttribute()) + '|' + Show(N.AsXmlAttribute()));
        end;
        Observer.Expect('alias1', 'x=2|parent Yes|doc Yes');
        Observer.Expect('node1', 'Yes|x=2');
        Observer.Expect('alias2', 'n:q=3|parent Yes|doc Yes');
        Observer.Expect('node2', 'Yes|n:q=3');
        Observer.Expect('alias3', 'xmlns:n=urn:n|parent Yes|doc Yes');
        Observer.Expect('node3', 'Yes|xmlns:n=urn:n');
        Observer.Expect('alias4', 'xml:lang=en|parent Yes|doc Yes');
        Observer.Expect('node4', 'Yes|xml:lang=en');
        Observer.Expect('alias5', 'k=4|parent Yes|doc Yes');
        Observer.Expect('node5', 'Yes|k=4');
        Observer.Expect('alias6', 'x=2|parent Yes|doc No');
        Observer.Expect('node6', 'Yes|x=2');
        Observer.Expect('alias7', 'x=2|parent No|doc No');
        Observer.Expect('node7', 'Yes|x=2');
        Observer.Expect('alias8', 'p0:x=2|parent No|doc No');
        Observer.Expect('node8', 'Yes|p0:x=2');
        Observer.Expect('alias9', 'x=2|parent No|doc No');
        Observer.Expect('node9', 'Yes|x=2');
        Observer.Verify();
    end;

    // The element and the document keep the attribute, and Get finds it again.
    [Test]
    procedure ClearXmlAttribute_AttributeOnElement_StaysOnTheElement()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Owner: XmlElement;
        A: XmlAttribute;
        Txt: Text;
        Kind: Integer;
    begin
        Initialize();
        for Kind := 1 to 6 do begin
            GetAttr(Kind, Doc, Owner, A);
            Clear(A);
            Owner.WriteTo(Txt);
            Observer.Observe('element' + Format(Kind), Txt);
            Observer.Observe('count' + Format(Kind), Format(Owner.Attributes().Count()));
        end;
        GetAttr(1, Doc, Owner, A);
        Clear(A);
        Observer.Observe('get again', Format(Owner.Attributes().Get('x', A)) + '|' + Show(A));
        Clear(A);
        Observer.Observe('get missing', Format(Owner.Attributes().Get('zz', A)) + '|' + Show(A));
        Observer.Expect('element1', '<r xmlns:n="urn:n" p="1" x="2" n:q="3" xml:lang="en">\r\n  <c k="4" />\r\n</r>');
        Observer.Expect('count1', '5');
        Observer.Expect('element2', '<r xmlns:n="urn:n" p="1" x="2" n:q="3" xml:lang="en">\r\n  <c k="4" />\r\n</r>');
        Observer.Expect('count2', '5');
        Observer.Expect('element3', '<r xmlns:n="urn:n" p="1" x="2" n:q="3" xml:lang="en">\r\n  <c k="4" />\r\n</r>');
        Observer.Expect('count3', '5');
        Observer.Expect('element4', '<r xmlns:n="urn:n" p="1" x="2" n:q="3" xml:lang="en">\r\n  <c k="4" />\r\n</r>');
        Observer.Expect('count4', '5');
        Observer.Expect('element5', '<c k="4" />');
        Observer.Expect('count5', '1');
        Observer.Expect('element6', '<e x="2" />');
        Observer.Expect('count6', '1');
        Observer.Expect('get again', 'Yes|x=2');
        Observer.Expect('get missing', 'No|Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    // The other holders stay the same attribute: a value set through one shows in the others and in the element.
    [Test]
    procedure ClearXmlAttribute_ValueSetThroughSecondVariable_ShowsInNodeAndElement()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Owner: XmlElement;
        A: XmlAttribute;
        Alias: XmlAttribute;
        N: XmlNode;
        Txt: Text;
    begin
        Initialize();
        GetAttr(6, Doc, Owner, A);
        Alias := A;
        N := A.AsXmlNode();
        Clear(A);
        Alias.Value := '9';
        Owner.WriteTo(Txt);
        Observer.Observe('element after set', Txt);
        Observer.Observe('node after set', N.AsXmlAttribute().Value());
        Observer.Observe('cleared after set', Show(A));
        A := XmlAttribute.Create('y', '5');
        Observer.Observe('reassigned', Show(A));
        Observer.Observe('alias after reassign', Show(Alias));
        A := Alias;
        Observer.Observe('assigned back', Show(A));
        GetAttr(7, Doc, Owner, A);
        Alias := A;
        Clear(A);
        Owner := XmlElement.Create('e');
        Owner.Add(Alias);
        Owner.WriteTo(Txt);
        Observer.Observe('detached alias added', Txt);
        Observer.Expect('element after set', '<e x="9" />');
        Observer.Expect('node after set', '9');
        Observer.Expect('cleared after set', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('reassigned', 'y=5');
        Observer.Expect('alias after reassign', 'x=9');
        Observer.Expect('assigned back', 'x=9');
        Observer.Expect('detached alias added', '<e x="2" />');
        Observer.Verify();
    end;

    // Where the cleared variable lives: a value and a var parameter, an array element, an array, a global, ClearAll.
    [Test]
    procedure ClearXmlAttribute_ParameterArrayAndGlobal_ClearsOnlyThatVariable()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Owner: XmlElement;
        A: XmlAttribute;
        Items: array[2] of XmlAttribute;
    begin
        Initialize();
        GetAttr(1, Doc, Owner, A);
        ClearParameter(A);
        Observer.Observe('value parameter', Show(A));
        ClearVarParameter(A);
        Observer.Observe('var parameter', Show(A));
        GetAttr(1, Doc, Owner, Items[1]);
        Items[2] := Items[1];
        Clear(Items[1]);
        Observer.Observe('array element', Show(Items[1]) + '/' + Show(Items[2]));
        Items[1] := Items[2];
        A := Items[2];
        Clear(Items);
        Observer.Observe('array', Show(Items[1]) + '/' + Show(Items[2]) + '/' + Show(A));
        GetAttr(1, Doc, Owner, HeldAttribute);
        A := HeldAttribute;
        Clear(HeldAttribute);
        Observer.Observe('global', Show(HeldAttribute) + '/' + Show(A));
        HeldAttribute := A;
        ClearAll();
        Observer.Observe('clearall', Show(HeldAttribute) + '/' + Show(A));
        Observer.Expect('value parameter', 'x=2');
        Observer.Expect('var parameter', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized');
        Observer.Expect('array element', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized/x=2');
        Observer.Expect('array', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized/Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized/x=2');
        Observer.Expect('global', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized/x=2');
        Observer.Expect('clearall', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized=Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|NotInitialized/x=2');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_UsedWithoutFill_ReadsAsNeverUsed()
    // CLAIM: after Clear, HasNamespace('xml') is false while LookupNamespace finds xml and the empty prefix; the manager's
    // NameTable holds xml and the empty name, not a prefix or URI added before.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Table: XmlNameTable;
        Doc: XmlDocument;
    begin
        NewManager(Mgr, Doc);
        Mgr.AddNamespace('a', 'urn:a');
        Clear(Mgr);
        Observer.Observe('has xml', BoolText(Mgr.HasNamespace('xml')));
        Observer.Observe('xml', NsLookup(Mgr, 'xml'));
        Observer.Observe('empty prefix', NsLookup(Mgr, ''));
        Table := Mgr.NameTable();
        Observer.Observe('table', NameLookup(Table, 'xml') + '/' + NameLookup(Table, '') + '/' + NameLookup(Table, 'a') + '/' + NameLookup(Table, 'urn:a'));
        Observer.Expect('has xml', '0');
        Observer.Expect('xml', '1, uri=[http://www.w3.org/XML/1998/namespace]');
        Observer.Expect('empty prefix', '1, uri=[]');
        Observer.Expect('table', '1, [xml]/1, []/0, []/0, []');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_TableVariableAndCopy_KeepTheOldNames()
    // CLAIM: Clear(Mgr) leaves the table a variable took before, and a manager assigned before, as they were.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        Before: XmlNameTable;
        After: XmlNameTable;
    begin
        Mgr.AddNamespace('p', 'urn:p');
        Other := Mgr;
        Before := Mgr.NameTable();
        Clear(Mgr);
        Mgr.AddNamespace('z', 'urn:z');
        After := Mgr.NameTable();
        Observer.Observe('before', NameLookup(Before, 'p') + '/' + NameLookup(Before, 'z'));
        Observer.Observe('after', NameLookup(After, 'p') + '/' + NameLookup(After, 'z'));
        Before := Other.NameTable();
        Observer.Observe('other', NsLookup(Other, 'p') + '/' + NameLookup(Before, 'p'));
        Observer.Expect('before', '1, [p]/0, []');
        Observer.Expect('after', '0, []/1, [z]');
        Observer.Expect('other', '1, uri=[urn:p]/1, [p]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_DocumentTable_KeepsItsNames()
    // CLAIM: Clear(Mgr) leaves the document table the manager was given as it was, and the cleared manager no longer writes to it.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Table: XmlNameTable;
        Doc: XmlDocument;
    begin
        Doc := XmlDocument.Create();
        Table := Doc.NameTable();
        Mgr.NameTable(Table);
        Mgr.AddNamespace('p', 'urn:p');
        Clear(Mgr);
        Mgr.AddNamespace('z', 'urn:z');
        Observer.Observe('table', NameLookup(Table, 'p') + '/' + NameLookup(Table, 'z'));
        Observer.Expect('table', '1, [p]/0, []');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_CopiesAfterAndCollections()
    // CLAIM: a copy made after Clear shares the new manager; a List and a Variant filled before keep the old one.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        FromList: XmlNamespaceManager;
        FromVariant: XmlNamespaceManager;
        Managers: List of [XmlNamespaceManager];
        Held: Variant;
    begin
        Mgr.AddNamespace('a', 'urn:a');
        Managers.Add(Mgr);
        Held := Mgr;
        Clear(Mgr);
        Other := Mgr;
        Mgr.AddNamespace('c', 'urn:c');
        Managers.Get(1, FromList);
        FromVariant := Held;
        Observer.Observe('copy', NsLookup(Other, 'c') + '/' + NsLookup(Other, 'a'));
        Observer.Observe('list', NsLookup(FromList, 'a'));
        Observer.Observe('variant', NsLookup(FromVariant, 'a'));
        Observer.Expect('copy', '1, uri=[urn:c]/0, uri=[]');
        Observer.Expect('list', '1, uri=[urn:a]');
        Observer.Expect('variant', '1, uri=[urn:a]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_VarParameter_ClearAndFillReachesTheCaller()
    // CLAIM: a procedure that clears and fills its var parameter changes the caller's variable, not a copy made before.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Other: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('a', 'urn:a');
        Other := Mgr;
        ClearAndAdd(Mgr);
        Observer.Observe('caller', NsLookup(Mgr, 'a') + '/' + NsLookup(Mgr, 'b'));
        Observer.Observe('copy', NsLookup(Other, 'a') + '/' + NsLookup(Other, 'b'));
        Observer.Expect('caller', '0, uri=[]/1, uri=[urn:b]');
        Observer.Expect('copy', '1, uri=[urn:a]/0, uri=[]');
        Observer.Verify();
    end;

    local procedure ClearAndAdd(var Mgr: XmlNamespaceManager)
    begin
        Clear(Mgr);
        Mgr.AddNamespace('b', 'urn:b');
    end;

    [Test]
    procedure ClearXmlNamespaceManager_ClearAll_ClearsGlobalsNotALocalCopy()
    // CLAIM: ClearAll clears global managers, also two that share one, and a local assigned from one keeps the old manager.
    var
        Observer: Codeunit "Probe Observer";
        Kept: XmlNamespaceManager;
    begin
        Clear(GlobalMgr);
        GlobalMgr.AddNamespace('a', 'urn:a');
        SecondGlobalMgr := GlobalMgr;
        Kept := GlobalMgr;
        ClearAll();
        Observer.Observe('first', NsLookup(GlobalMgr, 'a'));
        Observer.Observe('second', NsLookup(SecondGlobalMgr, 'a'));
        Observer.Observe('local', NsLookup(Kept, 'a'));
        GlobalMgr.AddNamespace('c', 'urn:c');
        Observer.Observe('first filled', NsLookup(GlobalMgr, 'c') + '/' + NsLookup(SecondGlobalMgr, 'c'));
        Observer.Expect('first', '0, uri=[]');
        Observer.Expect('second', '0, uri=[]');
        Observer.Expect('local', '1, uri=[urn:a]');
        Observer.Expect('first filled', '1, uri=[urn:c]/0, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_ScopesAndSelectAfterClear()
    // CLAIM: after Clear, PushScope, RemoveNamespace and PopScope work as on a new manager, and an XPath query without a prefix finds its node.
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
        Node: XmlNode;
    begin
        if not XmlDocument.ReadFrom('<r xmlns:a="urn:a"><a:x/><y/></r>', Doc) then
            Error('the document must parse');
        Mgr.NameTable(Doc.NameTable());
        Mgr.AddNamespace('a', 'urn:a');
        Mgr.PushScope();
        Clear(Mgr);
        Mgr.RemoveNamespace('a', 'urn:a');
        Mgr.PopScope();
        Observer.Observe('select', SelectCount(Doc, Mgr, '//y') + '/' + SelectCount(Doc, Mgr, '//a:x') + '/' + BoolText(Doc.SelectSingleNode('//y', Mgr, Node)));
        Mgr.PushScope();
        Mgr.AddNamespace('s', 'urn:s');
        Observer.Observe('pushed', NsLookup(Mgr, 's'));
        Mgr.PopScope();
        Observer.Observe('popped', NsLookup(Mgr, 's'));
        Observer.Expect('select', '1, count=1/0, count=0/1');
        Observer.Expect('pushed', '1, uri=[urn:s]');
        Observer.Expect('popped', '0, uri=[]');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
    end;

    var
        HeldAttribute: XmlAttribute;
        SecondGlobalMgr: XmlNamespaceManager;
}
