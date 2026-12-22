// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clear-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 90420
// Probe: values observed on BC 29 (SaaS sandbox, 2026-10-29)
// Facts: Clear(x) on XmlElement / XmlNode / XmlDocument variables: what the cleared variable reads as, and whether a second variable that holds the same node still sees it.
//   ClearXmlNamespaceManager_* and ClearXmlNameTable_* (al-runner 10605): Clear of an XmlNamespaceManager (prefixes, built-in prefixes, default namespace, scope stack, NameTable,
//   a second variable assigned before the Clear or without one, an XPath query with a prefix, a manager never initialised, Clear twice, a manager passed by var and by value,
//   a global manager) and Clear of an XmlNameTable. Values: BC 28.5 (28.5.54976.59776); 27.5 and 29.0 by CI.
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
}
