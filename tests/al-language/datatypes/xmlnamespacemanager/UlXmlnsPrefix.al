// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-lookupnamespace-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Facts: LookupNamespace('xmlns') of an XmlNamespaceManager answers true with the xmlns namespace in every state asked here
//   (never given a table, given any table, after scopes, removals, declarations of other prefixes and declarations lost to a
//   table), HasNamespace('xmlns') answers false there, and the prefix is matched with case. A global manager that an earlier
//   test cleared (al-runner 10605) is used again like a never-used one.
//   Values: BC 28.5 (28.5.54976.62001 leg of a standalone app); 27 and 29 by CI.
// BC versions: 27, 28, 29
codeunit 90498 "LT UL Xmlns Prefix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        GlobalMgr: XmlNamespaceManager;

    local procedure Xmlns(var Manager: XmlNamespaceManager): Text
    var
        Uri: Text;
        Found: Boolean;
        Has: Boolean;
    begin
        Uri := 'kept';
        Found := Manager.LookupNamespace('xmlns', Uri);
        Has := Manager.HasNamespace('xmlns');
        exit(Format(Found, 0, 9) + ', uri=[' + Uri + '], has=' + Format(Has, 0, 9));
    end;

    local procedure Lookup(var Manager: XmlNamespaceManager; Prefix: Text): Text
    var
        Uri: Text;
        Found: Boolean;
    begin
        Found := Manager.LookupNamespace(Prefix, Uri);
        exit(Format(Found, 0, 9) + ', uri=[' + Uri + ']');
    end;

    local procedure Known(): Text
    begin
        exit('true, uri=[http://www.w3.org/2000/xmlns/], has=false');
    end;

    [Test]
    procedure XmlnsPrefix_AfterScopesAndRemovals_IsKnown()
    // CLAIM: scopes, removals and declarations of other prefixes leave the xmlns prefix known.
    var
        Observer: Codeunit "Probe Observer";
        NeverGiven: XmlNamespaceManager;
        PushPop: XmlNamespaceManager;
        PushAddPop: XmlNamespaceManager;
        UnbalancedPop: XmlNamespaceManager;
        RemoveUnknown: XmlNamespaceManager;
        RemoveXmlns: XmlNamespaceManager;
        Declared: XmlNamespaceManager;
        DeclaredDefault: XmlNamespaceManager;
        Removed: XmlNamespaceManager;
        Pushed: XmlNamespaceManager;
        PushedDeclared: XmlNamespaceManager;
        Assigned: XmlNamespaceManager;
        Elements: array[2] of XmlNamespaceManager;
    begin
        Observer.Observe('neverGiven', Xmlns(NeverGiven));

        PushPop.PushScope();
        PushPop.PopScope();
        Observer.Observe('pushPop', Xmlns(PushPop));

        PushAddPop.PushScope();
        PushAddPop.AddNamespace('p', 'urn:p');
        PushAddPop.PopScope();
        Observer.Observe('pushAddPop', Xmlns(PushAddPop));

        UnbalancedPop.PopScope();
        Observer.Observe('unbalancedPop', Xmlns(UnbalancedPop));

        RemoveUnknown.RemoveNamespace('q', 'urn:q');
        Observer.Observe('removeUnknown', Xmlns(RemoveUnknown));

        RemoveXmlns.RemoveNamespace('xmlns', 'http://www.w3.org/2000/xmlns/');
        Observer.Observe('removeXmlns', Xmlns(RemoveXmlns));

        Declared.AddNamespace('p', 'urn:p');
        Observer.Observe('declared', Xmlns(Declared));

        DeclaredDefault.AddNamespace('', 'urn:d');
        Observer.Observe('declaredDefault', Xmlns(DeclaredDefault));

        Removed.AddNamespace('p', 'urn:p');
        Removed.RemoveNamespace('p', 'urn:p');
        Observer.Observe('removed', Xmlns(Removed));

        Pushed.PushScope();
        Observer.Observe('pushed', Xmlns(Pushed));

        PushedDeclared.AddNamespace('p', 'urn:p');
        PushedDeclared.PushScope();
        PushedDeclared.AddNamespace('r', 'urn:r');
        PushedDeclared.PushScope();
        PushedDeclared.RemoveNamespace('r', 'urn:r');
        Observer.Observe('pushedDeclared', Xmlns(PushedDeclared));

        Assigned := Pushed;
        Observer.Observe('assigned', Xmlns(Assigned));
        Observer.Observe('arrayElement', Xmlns(Elements[1]));

        Observer.Expect('neverGiven', Known());
        Observer.Expect('pushPop', Known());
        Observer.Expect('pushAddPop', Known());
        Observer.Expect('unbalancedPop', Known());
        Observer.Expect('removeUnknown', Known());
        Observer.Expect('removeXmlns', Known());
        Observer.Expect('declared', Known());
        Observer.Expect('declaredDefault', Known());
        Observer.Expect('removed', Known());
        Observer.Expect('pushed', Known());
        Observer.Expect('pushedDeclared', Known());
        Observer.Expect('assigned', Known());
        Observer.Expect('arrayElement', Known());
        Observer.Verify();
    end;

    [Test]
    procedure XmlnsPrefix_AfterNameTable_IsKnown()
    // CLAIM: whatever table a manager is given, and whatever it lost by taking it, it knows the xmlns prefix.
    var
        Observer: Codeunit "Probe Observer";
        NewDocument: XmlNamespaceManager;
        LostDeclaration: XmlNamespaceManager;
        LostScopes: XmlNamespaceManager;
        LoadedDocument: XmlNamespaceManager;
        UnusedTable: XmlNamespaceManager;
        FilledTable: XmlNamespaceManager;
        FirstManager: XmlNamespaceManager;
        OtherTable: XmlNamespaceManager;
        OwnTable: XmlNamespaceManager;
        Doc: XmlDocument;
        Loaded: XmlDocument;
        Unused: XmlNameTable;
        Filled: XmlNameTable;
    begin
        Doc := XmlDocument.Create();
        NewDocument.NameTable(Doc.NameTable());
        Observer.Observe('newDocument', Xmlns(NewDocument));

        LostDeclaration.AddNamespace('p', 'urn:p');
        Doc := XmlDocument.Create();
        LostDeclaration.NameTable(Doc.NameTable());
        Observer.Observe('lostDeclaration', Xmlns(LostDeclaration));

        LostScopes.AddNamespace('', 'urn:d');
        LostScopes.AddNamespace('p', 'urn:p');
        LostScopes.PushScope();
        LostScopes.AddNamespace('r', 'urn:r');
        Doc := XmlDocument.Create();
        LostScopes.NameTable(Doc.NameTable());
        Observer.Observe('lostScopes', Xmlns(LostScopes));

        XmlDocument.ReadFrom('<a xmlns:x="urn:x" x:b="1"><x:c/></a>', Loaded);
        LoadedDocument.NameTable(Loaded.NameTable());
        Observer.Observe('loadedDocument', Xmlns(LoadedDocument));

        UnusedTable.NameTable(Unused);
        Observer.Observe('unusedTable', Xmlns(UnusedTable));

        Filled.Add('xmlns');
        Filled.Add('zzz');
        FilledTable.NameTable(Filled);
        Observer.Observe('filledTable', Xmlns(FilledTable));

        FirstManager.AddNamespace('p', 'urn:p');
        OtherTable.NameTable(FirstManager.NameTable());
        Observer.Observe('otherManagersTable', Xmlns(OtherTable));
        Observer.Observe('otherManagersTable.first', Xmlns(FirstManager));

        OwnTable.NameTable(OwnTable.NameTable());
        Observer.Observe('ownTable', Xmlns(OwnTable));

        Observer.Expect('newDocument', Known());
        Observer.Expect('lostDeclaration', Known());
        Observer.Expect('lostScopes', Known());
        Observer.Expect('loadedDocument', Known());
        Observer.Expect('unusedTable', Known());
        Observer.Expect('filledTable', Known());
        Observer.Expect('otherManagersTable', Known());
        Observer.Expect('otherManagersTable.first', Known());
        Observer.Expect('ownTable', Known());
        Observer.Verify();
    end;

    [Test]
    procedure XmlnsPrefix_OtherCase_IsUnknown()
    // CLAIM: the prefix is matched with case; a miss leaves the variable.
    var
        Observer: Codeunit "Probe Observer";
        Manager: XmlNamespaceManager;
        Uri: Text;
        Found: Boolean;
    begin
        Uri := 'kept';
        Found := Manager.LookupNamespace('XMLNS', Uri);
        Observer.Observe('upper', Format(Found, 0, 9) + ', uri=[' + Uri + ']');
        Observer.Expect('upper', 'false, uri=[kept]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlnsPrefix_ElementAfterAssignment_IsKnown()
    // CLAIM: after a manager is assigned to an array element, that manager, both elements and an earlier copy of the
    //   element know the xmlns prefix.
    var
        Observer: Codeunit "Probe Observer";
        Manager: XmlNamespaceManager;
        Earlier: XmlNamespaceManager;
        Elements: array[2] of XmlNamespaceManager;
    begin
        Earlier := Elements[1];
        Elements[1] := Manager;

        Observer.Observe('manager', Lookup(Manager, 'xmlns'));
        Observer.Observe('assigned', Lookup(Elements[1], 'xmlns'));
        Observer.Observe('other', Lookup(Elements[2], 'xmlns'));
        Observer.Observe('earlier', Lookup(Earlier, 'xmlns'));

        Observer.Expect('manager', 'true, uri=[http://www.w3.org/2000/xmlns/]');
        Observer.Expect('assigned', 'true, uri=[http://www.w3.org/2000/xmlns/]');
        Observer.Expect('other', 'true, uri=[http://www.w3.org/2000/xmlns/]');
        Observer.Expect('earlier', 'true, uri=[http://www.w3.org/2000/xmlns/]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_GlobalClearedByOneTest_Setup()
    // CLAIM: a cleared global manager has lost its prefix.
    var
        Observer: Codeunit "Probe Observer";
    begin
        GlobalMgr.AddNamespace('a', 'urn:a');
        Clear(GlobalMgr);
        Observer.Observe('a', Lookup(GlobalMgr, 'a'));
        Clear(GlobalMgr);
        Observer.Expect('a', 'false, uri=[]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearXmlNamespaceManager_GlobalClearedByOneTest_IsUsedByTheNext()
    // CLAIM: the next test, which clears nothing itself, reads the global manager as a never-used one and fills it again.
    var
        Observer: Codeunit "Probe Observer";
        Other: XmlNamespaceManager;
    begin
        Observer.Observe('before', Lookup(GlobalMgr, 'a'));
        Observer.Observe('xmlns', Xmlns(GlobalMgr));
        Other := GlobalMgr;
        GlobalMgr.AddNamespace('b', 'urn:b');
        Observer.Observe('b', Lookup(GlobalMgr, 'b'));
        Observer.Observe('b.other', Lookup(Other, 'b'));

        Observer.Expect('before', 'false, uri=[]');
        Observer.Expect('xmlns', Known());
        Observer.Expect('b', 'true, uri=[urn:b]');
        Observer.Expect('b.other', 'true, uri=[urn:b]');
        Observer.Verify();
    end;
}
